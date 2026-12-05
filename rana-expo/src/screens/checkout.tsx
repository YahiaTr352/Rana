import { useCallback, useState } from 'react';
import { Pressable, RefreshControl, ScrollView, StyleSheet, View } from 'react-native';
import { Image } from 'expo-image';
import { router, useLocalSearchParams } from 'expo-router';
import { art, Button, Choice, colors, Field, IconButton, Label, Notice, Page, Photo, Result, RowView, Section, styles, TextButton } from '../components/ui';
import { item, key, record, type Row, rows, str } from '../lib/api';
import { useAction, useQuery } from '../lib/query';
import { useRana } from '../lib/state';
import { RequireAccount } from './auth';

let paymentUrl = '';
export const currentPayment = () => paymentUrl;
export function openCheckout(value: unknown) {
  const raw = str(value);
  let destination: URL;
  try { destination = new URL(raw); } catch { throw Error('payment_unavailable'); }
  if (destination.protocol !== 'https:' || destination.hostname !== 'checkout.stripe.com') throw Error('payment_unavailable');
  paymentUrl = destination.href;
  router.push('/payment');
}

function Total({ cart }: { cart: Row }) {
  const { t, currencyText } = useRana();
  return <View style={styles.panel}>
    {[
      ['sub_total', 'subtotal'], ['tax', 'tax'], ['shipping_cost', 'shipping'], ['discount', 'discount'], ['grand_total', 'total'],
    ].map(([name, label]) => <RowView key={name} style={checkout.between}>
      <Label weight={name === 'grand_total' ? 'bold' : 'regular'}>{t(label)}</Label>
      <Label weight={name === 'grand_total' ? 'bold' : 'regular'}>{currencyText(cart[name])}</Label>
    </RowView>)}
  </View>;
}

export function OrderLine({ title, image, detail, children, onPress }: {
  title: string; image?: unknown; detail?: string; children?: React.ReactNode; onPress?: () => void;
}) {
  return <RowView style={styles.panel}>
    <Pressable accessibilityRole={onPress ? 'button' : undefined} onPress={onPress} disabled={!onPress}>
      <Photo value={image} style={checkout.thumbnail} catalogMedia />
    </Pressable>
    <View style={styles.flex}>
      <Pressable accessibilityRole={onPress ? 'button' : undefined} onPress={onPress} disabled={!onPress}>
        <Label numberOfLines={2} weight="medium">{title}</Label>
      </Pressable>
      {!!detail && <Label style={styles.muted}>{detail}</Label>}
      {children}
    </View>
  </RowView>;
}

function CartContent() {
  const { call, t, revision, changed, currencyText } = useRana();
  const [coupon, setCoupon] = useState('');
  const [notice, setNotice] = useState('');
  const action = useAction();
  const load = useCallback(async (signal: AbortSignal) => {
    const [cart, summary] = await Promise.all([call('carts', { body: {}, signal }), call('cart-summary', { signal })]);
    const groups = Array.isArray(cart.data) ? cart.data.flat(1).map(record) : [];
    return {
      items: groups.flatMap(entry => Array.isArray(entry.cart_items) ? rows(entry.cart_items) : entry.id ? [entry] : []),
      summary: item(summary),
    };
  }, [call]);
  const query = useQuery(load, { items: [], summary: {} } as { items: Row[]; summary: Row }, revision);
  const change = (entry: Row, next: number) => void action.run(async () => {
    setNotice('');
    if (next < (Number(entry.lower_limit) || 1)) throw Error('minimum_quantity');
    if (Number(entry.upper_limit) > 0 && next > Number(entry.upper_limit)) throw Error('stock_limit');
    await call('carts/change-quantity', { body: { id: entry.id, quantity: next, variate: entry.variation } });
    changed();
  });
  const remove = (entry: Row) => void action.run(async () => {
    setNotice('');
    await call('carts/' + key(entry.id), { method: 'DELETE' });
    changed();
  });
  const applyCoupon = (removeCoupon = false) => void action.run(async () => {
    if (!removeCoupon && !coupon.trim()) throw Error('enter_coupon');
    await call(removeCoupon ? 'coupon-remove' : 'coupon-apply', { body: removeCoupon ? {} : { coupon_code: coupon.trim() } });
    setNotice(t(removeCoupon ? 'coupon_removed' : 'coupon_applied'));
    setCoupon('');
    query.reload();
  });
  const items = query.data.items;
  return <ScrollView contentContainerStyle={styles.body} refreshControl={<RefreshControl refreshing={query.busy} onRefresh={query.reload} />}>
    <Label weight="bold" style={checkout.title}>{t('cart')}</Label>
    {!!action.error && <Notice message={action.error} error />}
    {!!notice && <Notice message={notice} />}
    <Result {...query} empty={!items.length ? t('empty_cart') : undefined}>
      {items.map(entry => {
        const quantity = Number(entry.quantity) || 1;
        const details = [str(entry.variation), currencyText(entry.price)].filter(Boolean).join(' • ');
        return <OrderLine key={str(entry.id)} title={str(entry.product_name ?? record(entry.product).name)}
          image={entry.product_thumbnail_image ?? record(entry.product).image} detail={details}
          onPress={() => router.push({ pathname: '/product/[id]', params: { id: str(entry.product_id) } })}>
          <RowView>
            <IconButton name="remove-circle-outline" label={t('less')} onPress={() => change(entry, quantity - 1)} />
            <Label>{quantity}</Label>
            <IconButton name="add-circle-outline" label={t('more')} onPress={() => change(entry, quantity + 1)} />
            <IconButton name="trash-outline" color={colors.red} label={t('remove')} onPress={() => remove(entry)} />
          </RowView>
        </OrderLine>;
      })}
      <Section title={t('coupon')}>
        {query.data.summary.coupon_applied ? <>
          <Label>{str(query.data.summary.coupon_code)}</Label>
          <Button title={t('remove_coupon')} outline loading={action.busy} onPress={() => applyCoupon(true)} />
        </> : <>
          <Field label={t('coupon_code')} value={coupon} onChangeText={setCoupon} onSubmitEditing={() => applyCoupon()} />
          <Button title={t('apply')} outline loading={action.busy} onPress={() => applyCoupon()} />
        </>}
      </Section>
      <Total cart={query.data.summary} />
      <Button title={t('checkout')} disabled={action.busy} onPress={() => router.push('/shipment')} />
    </Result>
  </ScrollView>;
}

export function Cart() {
  return <View style={styles.page}><RequireAccount><CartContent /></RequireAccount></View>;
}

export function AddressInfo({ address }: { address: Row }) {
  const parts = [
    [str(address.street), str(address.building)].filter(Boolean).join(' '),
    [str(address.postal_code), str(address.city_name)].filter(Boolean).join(' '),
    str(address.country_name),
  ];
  return <>
    <Label weight="medium">{parts.filter(Boolean).join(', ') || str(address.address)}</Label>
    {!!str(address.address) && <Label style={styles.muted}>{str(address.address)}</Label>}
    {!!str(address.phone) && <Label style={styles.muted}>{[str(address.country_code), str(address.phone)].filter(Boolean).join(' ')}</Label>}
  </>;
}

function ShipmentContent() {
  const { t, call, revision } = useRana();
  const [selected, select] = useState('');
  const action = useAction();
  const load = useCallback(async (signal: AbortSignal) => rows(await call('user/shipping/address', { signal })), [call]);
  const query = useQuery(load, [], revision);
  const active = query.data.some(address => str(address.id) === selected)
    ? selected
    : str(query.data.find(address => Number(address.set_default) === 1)?.id);
  const submit = () => void action.run(async () => {
    if (!active) throw Error('choose_address');
    const response = await call('store-shipping-info', { body: { address_id: Number(active) } });
    const prices = record(response.shipping_cost);
    router.push({ pathname: '/shipping-method', params: { dhl: str(prices.dhl), express: str(prices.dhl_express) } });
  });
  return <Page title={t('shipping_address')} refreshing={query.busy} reload={query.reload}>
    <Result {...query} empty={!query.data.length ? t('no_addresses') : undefined}>
      {query.data.map(address => <Pressable accessibilityRole="radio" accessibilityState={{ checked: str(address.id) === active }}
        key={str(address.id)} style={[styles.panel, str(address.id) === active && styles.choiceActive]} onPress={() => select(str(address.id))}>
        <AddressInfo address={address} />
      </Pressable>)}
    </Result>
    <Button title={t('add_address')} outline onPress={() => router.push('/address/new')} />
    {!!action.error && <Notice message={action.error} error />}
    <Button title={t('next')} disabled={!active} loading={action.busy} onPress={submit} />
  </Page>;
}

export function Shipment() {
  return <RequireAccount><ShipmentContent /></RequireAccount>;
}

function ShippingMethodContent() {
  const { dhl, express } = useLocalSearchParams<{ dhl?: string; express?: string }>();
  const { call, t, currencyText } = useRana();
  const [selected, select] = useState('');
  const action = useAction();
  const load = useCallback(async (signal: AbortSignal) => rows(await call('get-shipping-types', { signal })), [call]);
  const query = useQuery(load, []);
  const active = query.data.some(method => str(method.value) === selected) ? selected : '';
  const prices: Record<string, string | undefined> = { dhl, dhl_express: express };
  const submit = () => void action.run(async () => {
    if (!active) return;
    await call('store-delivery-info', { body: { shipping_type: active } });
    router.push('/summary');
  });
  return <Page title={t('shipping_information')}>
    <Result {...query} empty={!query.data.length ? t('no_shipping') : undefined}>
      {query.data.map(method => {
        const value = str(method.value);
        const price = currencyText(prices[value]);
        return <Choice key={value} label={[str(method.name), price].filter(Boolean).join('  ')}
          active={active === value} onPress={() => select(value)} />;
      })}
      {!!action.error && <Notice message={action.error} error />}
      <Button title={t('next')} disabled={!active} loading={action.busy} onPress={submit} />
    </Result>
  </Page>;
}

export function ShippingMethod() {
  return <RequireAccount><ShippingMethodContent /></RequireAccount>;
}

function SummaryContent() {
  const { call, t, changed } = useRana();
  const load = useCallback(async (signal: AbortSignal) => item(await call('cart-summary', { signal })), [call]);
  const query = useQuery(load, {});
  const action = useAction();
  const submit = () => void action.run(async () => {
    try {
      const data = item(await call('payment', { body: { payment_option: 'Stripe' } }));
      openCheckout(data.payment_url);
    } catch (error) {
      query.reload();
      throw error;
    } finally {
      changed();
    }
  });
  return <Page title={t('order_summary')}>
    <Result {...query}>
      <Total cart={query.data} />
      <Section title={t('payment_method')}><RowView style={styles.panel}>
        <Image source={art.stripe} contentFit="contain" style={{ width: 52, height: 26 }} />
        <Label weight="medium">Stripe</Label>
      </RowView></Section>
      {!!action.error && <Notice message={action.error} error />}
      <Button title={t('pay')} loading={action.busy} disabled={!(Number(query.data.grand_total) > 0)} onPress={submit} />
    </Result>
  </Page>;
}

export function Summary() {
  return <RequireAccount><SummaryContent /></RequireAccount>;
}

export function PaymentDone() {
  const { result } = useLocalSearchParams<{ result?: string }>();
  const { t } = useRana();
  return <Page title={t('payment_method')}>
    <Notice message={t(result === 'success' ? 'payment_done' : 'payment_canceled')} />
    <Button title={t('orders')} onPress={() => router.replace('/orders')} />
    <TextButton title={t('Home')} onPress={() => router.replace('/home')} />
  </Page>;
}

const checkout = StyleSheet.create({
  between: { justifyContent: 'space-between' },
  thumbnail: { width: 82, height: 88, borderRadius: 8, backgroundColor: colors.background },
  title: { fontSize: 19, marginVertical: 6 },
});
