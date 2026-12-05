import { useCallback, useState } from 'react';
import { Modal, Pressable, RefreshControl, ScrollView, StyleSheet, useWindowDimensions, View } from 'react-native';
import { Image } from 'expo-image';
import { router, useLocalSearchParams } from 'expo-router';
import { Reveal } from '../components/editorial';
import { art, Button, colors, directionStyle, Display, Field, Icon, IconButton, Label, Notice, Page, Photo, Result, RowView, Section, styles, TextButton } from '../components/ui';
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

function cartItems(cart: Row) {
  const groups = Array.isArray(cart.data) ? cart.data.flat(1).map(record) : [];
  return groups.flatMap(entry => Array.isArray(entry.cart_items) ? rows(entry.cart_items) : entry.id ? [entry] : []);
}

const stages = [
  { label: 'checkout_address_step', icon: 'location-outline' },
  { label: 'checkout_delivery_step', icon: 'cube-outline' },
  { label: 'checkout_payment_step', icon: 'card-outline' },
] as const;

function CheckoutProgress({ step }: { step: 0 | 1 | 2 }) {
  const { t } = useRana();
  return <View accessible accessibilityRole="progressbar"
    accessibilityLabel={t('checkout_steps') + ', ' + t(stages[step].label)}
    accessibilityValue={{ min: 1, max: 3, now: step + 1 }} style={checkout.progress}>
    <RowView style={checkout.progressRow}>
      {stages.map((stage, index) => <View key={stage.label} style={[checkout.stage, index === step && checkout.activeStage]}>
        <Icon name={index < step ? 'checkmark' : stage.icon} color={index === step ? colors.white : colors.gold} size={19} />
        <Label style={[checkout.stageLabel, index === step && checkout.activeStageLabel]} numberOfLines={1}>{t(stage.label)}</Label>
      </View>)}
    </RowView>
  </View>;
}

function Total({ cart }: { cart: Row }) {
  const { t, currencyText } = useRana();
  return <View style={styles.panel}>
    {[
      ['sub_total', 'subtotal'], ['tax', 'tax'], ['shipping_cost', 'shipping'], ['discount', 'discount'],
    ].map(([name, label]) => <RowView key={name} style={checkout.between}>
      <Label>{t(label)}</Label>
      <Label>{currencyText(cart[name])}</Label>
    </RowView>)}
    <RowView style={checkout.summaryTotal}>
      <Label weight="bold">{t('total')}</Label>
      <Label weight="bold" style={checkout.summaryTotalPrice}>{currencyText(cart.grand_total)}</Label>
    </RowView>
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
  const { call, t, revision, changed, currencyText, rtl } = useRana();
  const { height } = useWindowDimensions();
  const [coupon, setCoupon] = useState('');
  const [notice, setNotice] = useState('');
  const [deleting, setDeleting] = useState<Row>();
  const action = useAction();
  const load = useCallback(async (signal: AbortSignal) => {
    const [cart, summary] = await Promise.all([call('carts', { body: {}, signal }), call('cart-summary', { signal })]);
    return {
      items: cartItems(cart),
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
    setDeleting(undefined);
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
  const empty = !query.busy && !query.error && !items.length;
  return <View style={styles.page}>
    <Display style={checkout.title}>{t('shopping_cart')}</Display>
    <ScrollView style={styles.flex} contentContainerStyle={checkout.cartList} keyboardShouldPersistTaps="handled"
      refreshControl={<RefreshControl refreshing={query.busy} onRefresh={query.reload} />}>
    {!!action.error && !deleting && <Notice message={action.error} error />}
    {!!notice && <Notice message={notice} />}
    <Result {...query}>
      {empty && <Reveal>
        <View style={checkout.emptyCart}>
          <View style={checkout.emptyPhotoFrame}>
            <Image source={art.editorialDetail} contentFit="cover" style={StyleSheet.absoluteFill} />
            <View style={checkout.emptyBadge}><Icon name="bag-handle-outline" size={23} color={colors.champagne} /></View>
          </View>
          <View style={checkout.emptyBody}>
            <Display style={checkout.emptyTitle}>{t('empty_cart')}</Display>
            <Button title={t('shop_collections')} onPress={() => router.navigate('/discover')} />
          </View>
        </View>
      </Reveal>}
      {items.map((entry, index) => {
        const quantity = Number(entry.quantity) || 1;
        const title = str(entry.product_name ?? record(entry.product).name);
        return <View key={str(entry.id)}>
          {index > 0 && <View style={checkout.separator} />}
          <RowView style={checkout.cartItem}>
            <Pressable accessibilityRole="button" accessibilityLabel={title} style={checkout.cartProduct}
              onPress={() => router.push({ pathname: '/product/[id]', params: { id: str(entry.product_id) } })}>
              <RowView>
                <Photo value={entry.product_thumbnail_image ?? record(entry.product).image}
                  style={[checkout.cartPhoto, { height: Math.min(140, height * 0.15) }]} catalogMedia />
                <View style={[styles.flex, checkout.cartText]}>
                  {!!str(entry.category) && <Label style={styles.muted}>{str(entry.category)}</Label>}
                  <Label weight="medium" numberOfLines={2}>{title}</Label>
                  {!!str(entry.variation) && <Label style={styles.muted} numberOfLines={1}>{str(entry.variation)}</Label>}
                  <Label weight="bold" style={checkout.gold}>{currencyText(entry.price)}</Label>
                </View>
              </RowView>
            </Pressable>
            <View style={checkout.quantity}>
              <IconButton name="add-outline" label={t('more')} onPress={() => change(entry, quantity + 1)} />
              <Label style={checkout.quantityText}>{quantity}</Label>
              <IconButton name="remove-outline" label={t('less')} onPress={() => {
                if (quantity === 1) {
                  action.setError('');
                  setDeleting(entry);
                } else change(entry, quantity - 1);
              }} />
            </View>
          </RowView>
        </View>;
      })}
    </Result>
    </ScrollView>
    {!empty && <View style={checkout.cartFooter}>
      {!query.busy && !query.error && items.length > 0 && <RowView style={checkout.coupon}>
        {query.data.summary.coupon_applied ? <>
          <Label style={styles.flex}>{str(query.data.summary.coupon_code)}</Label>
          <Button title={t('remove_coupon')} outline loading={action.busy} onPress={() => applyCoupon(true)} />
        </> : <>
          <View style={styles.flex}>
            <Field label={t('coupon_code')} hideLabel borderless placeholder={t('coupon_code')} value={coupon}
              onChangeText={setCoupon} onSubmitEditing={() => applyCoupon()} />
          </View>
          <Button title={t('apply')} style={checkout.applyCoupon} loading={action.busy} onPress={() => applyCoupon()} />
        </>}
      </RowView>}
      <RowView style={checkout.cartTotal}>
        <Label style={styles.muted}>{t('total')}</Label>
        {query.busy
          ? <View style={checkout.pricePlaceholder} />
          : <Label weight="medium" style={checkout.cartPrice}>{currencyText(query.data.summary.sub_total ?? 0)}</Label>}
      </RowView>
      <Button title={t('proceed_to_shipping')} disabled={query.busy || !!query.error || !items.length || action.busy}
        onPress={() => router.push('/shipment')} />
    </View>}
    <Modal visible={!!deleting} transparent animationType="fade" onRequestClose={() => setDeleting(undefined)}>
      <View style={[checkout.overlay, directionStyle(rtl ? 'rtl' : 'ltr')]}>
        <View accessibilityViewIsModal style={checkout.dialog}>
          <Label weight="medium" style={checkout.dialogTitle}>{t('remove_cart_item')}</Label>
          <Label style={checkout.center}>{t('remove_cart_item_description')}</Label>
          {!!action.error && <Notice message={action.error} error />}
          <RowView>
            <Button title={t('cancel')} outline style={styles.flex} onPress={() => setDeleting(undefined)} />
            <Button title={t('confirm')} style={styles.flex} loading={action.busy} onPress={() => { if (deleting) remove(deleting); }} />
          </RowView>
        </View>
      </View>
    </Modal>
  </View>;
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
    <CheckoutProgress step={0} />
    <Result {...query} empty={!query.data.length ? t('no_addresses') : undefined}>
      {query.data.map(address => <Pressable accessibilityRole="radio" aria-checked={str(address.id) === active}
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
    <CheckoutProgress step={1} />
    <Result {...query} empty={!query.data.length ? t('no_shipping') : undefined}>
      <Label weight="bold">{t('choose_delivery_type')}</Label>
      {query.data.map(method => {
        const value = str(method.value);
        const price = currencyText(prices[value]);
        const label = [str(method.name), price].filter(Boolean).join('  ');
        const checked = active === value;
        return <Pressable key={value} accessibilityRole="radio" accessibilityLabel={label}
          aria-checked={checked} onPress={() => select(value)}>
          <RowView style={[checkout.shippingOption, checked && checkout.shippingSelected]}>
            <Icon name={checked ? 'radio-button-on' : 'radio-button-off'} color={checked ? colors.gold : colors.blueGray} size={18} />
            {!!str(method.logo) && <Photo value={method.logo} style={checkout.carrierLogo} fit="contain" catalogMedia />}
            <Label weight="bold" style={styles.flex}>{str(method.name)}</Label>
            {!!price && <Label weight="bold">{price}</Label>}
          </RowView>
        </Pressable>;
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
  const { call, t, changed, currencyText } = useRana();
  const load = useCallback(async (signal: AbortSignal) => {
    const [cart, summary] = await Promise.all([call('carts', { body: {}, signal }), call('cart-summary', { signal })]);
    return { items: cartItems(cart), totals: item(summary) };
  }, [call]);
  const query = useQuery(load, { items: [] as Row[], totals: {} as Row });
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
    <CheckoutProgress step={2} />
    <Result {...query}>
      {!!query.data.items.length && <Section title={t('products')}>
        {query.data.items.map(entry => <RowView key={str(entry.id)} style={checkout.summaryItem}>
          <Photo value={entry.product_thumbnail_image ?? record(entry.product).image} style={checkout.summaryPhoto} catalogMedia />
          <View style={styles.flex}>
            <Label weight="medium" numberOfLines={2}>{str(entry.product_name ?? record(entry.product).name)}</Label>
            {!!str(entry.variation) && <Label style={styles.muted}>{str(entry.variation)}</Label>}
            <Label style={styles.muted}>{t('quantity')} · {str(entry.quantity)}</Label>
          </View>
          <Label style={checkout.gold}>{currencyText(Number(entry.price) * Number(entry.quantity))}</Label>
        </RowView>)}
      </Section>}
      <Total cart={query.data.totals} />
      <Section title={t('payment_method')}><RowView style={styles.panel}>
        <Image source={art.stripe} contentFit="contain" style={{ width: 52, height: 26 }} />
        <Label weight="medium">Stripe</Label>
      </RowView></Section>
      {!!action.error && <Notice message={action.error} error />}
      <Button title={t('pay')} loading={action.busy} disabled={!(Number(query.data.totals.grand_total) > 0)} onPress={submit} />
    </Result>
  </Page>;
}

export function Summary() {
  return <RequireAccount><SummaryContent /></RequireAccount>;
}

export function PaymentDone() {
  const { result } = useLocalSearchParams<{ result?: string }>();
  const { t } = useRana();
  const success = result === 'success';
  return <Page title={t('payment_method')}>
    <Reveal><View style={checkout.paymentResult}>
      <View style={checkout.statusIcon}>
        <Icon name={success ? 'checkmark' : 'arrow-undo-outline'} color={colors.champagne} size={34} />
      </View>
      <Display style={checkout.resultText}>{t(success ? 'payment_done' : 'payment_canceled')}</Display>
      {!success && <Label style={checkout.center}>{t('web_payment_status')}</Label>}
    </View></Reveal>
    <Button title={t('orders')} onPress={() => router.replace('/orders')} />
    <TextButton title={t('Home')} onPress={() => router.replace('/home')} />
  </Page>;
}

const checkout = StyleSheet.create({
  between: { justifyContent: 'space-between' },
  summaryTotal: { justifyContent: 'space-between', marginTop: 5, paddingTop: 10, borderTopWidth: 1, borderTopColor: colors.border },
  summaryTotalPrice: { color: colors.gold, fontSize: 19, lineHeight: 28 },
  thumbnail: { width: 82, height: 88, borderRadius: 8, backgroundColor: colors.background },
  title: { fontSize: 27, lineHeight: 38, textAlign: 'center', paddingVertical: 11, borderBottomWidth: 1,
    borderColor: colors.border, backgroundColor: colors.white },
  cartList: { flexGrow: 1, paddingBottom: 10 },
  emptyCart: { margin: 18, marginTop: 5, borderRadius: 24, overflow: 'hidden', backgroundColor: colors.white, borderWidth: 1, borderColor: colors.border },
  emptyPhotoFrame: { width: '100%', aspectRatio: 1.95, alignItems: 'center', justifyContent: 'center', backgroundColor: colors.paper },
  emptyBadge: { width: 54, height: 54, borderRadius: 27, backgroundColor: colors.espresso, alignItems: 'center', justifyContent: 'center' },
  emptyBody: { padding: 16, gap: 14 },
  emptyTitle: { textAlign: 'center', fontSize: 27, lineHeight: 37 },
  cartItem: { minHeight: 110, paddingHorizontal: 10, paddingVertical: 10, marginHorizontal: 18, marginTop: 10,
    borderRadius: 17, borderWidth: 1, borderColor: colors.border, backgroundColor: colors.white },
  cartProduct: { flex: 1 },
  cartPhoto: { width: 91, borderRadius: 12, backgroundColor: colors.paper },
  cartText: { gap: 4 },
  quantity: { alignItems: 'center' },
  quantityText: { textAlign: 'center' },
  separator: { height: 2 },
  cartFooter: { paddingHorizontal: 18, paddingTop: 14, paddingBottom: 14, gap: 10, backgroundColor: colors.white,
    borderTopWidth: 1, borderColor: colors.border },
  coupon: { borderColor: colors.border, borderWidth: 1, borderRadius: 14, padding: 3, gap: 0 },
  applyCoupon: { borderRadius: 11, minHeight: 44, paddingHorizontal: 12 },
  cartTotal: { minHeight: 50, paddingHorizontal: 15, justifyContent: 'space-between', backgroundColor: colors.paper, borderRadius: 13 },
  gold: { color: colors.gold },
  cartPrice: { color: colors.gold, fontSize: 20 },
  pricePlaceholder: { width: 70, height: 25, backgroundColor: colors.border },
  overlay: { flex: 1, backgroundColor: '#00000045', justifyContent: 'center', paddingHorizontal: 40 },
  dialog: { backgroundColor: colors.white, padding: 16, gap: 16, borderRadius: 10, width: '100%', maxWidth: 350, alignSelf: 'center' },
  dialogTitle: { fontSize: 18, textAlign: 'center' },
  center: { textAlign: 'center' },
  shippingOption: { borderWidth: 1, borderColor: colors.border, borderRadius: 14, padding: 12, minHeight: 65, backgroundColor: colors.white },
  shippingSelected: { borderColor: colors.gold, backgroundColor: colors.paper },
  carrierLogo: { width: 35, height: 35 },
  summaryItem: { marginBottom: 10 },
  summaryPhoto: { width: 50, height: 56 },
  progress: { backgroundColor: colors.paper, padding: 5, borderRadius: 16, borderColor: colors.border, borderWidth: 1 },
  progressRow: { gap: 4 },
  stage: { flex: 1, minHeight: 51, alignItems: 'center', justifyContent: 'center', gap: 2 },
  activeStage: { backgroundColor: colors.espresso, borderRadius: 12 },
  stageLabel: { textAlign: 'center', fontSize: 11, lineHeight: 20, color: colors.muted },
  activeStageLabel: { color: colors.white },
  paymentResult: { padding: 22, borderRadius: 22, alignItems: 'center', gap: 15, backgroundColor: colors.espresso },
  statusIcon: { width: 66, height: 66, borderRadius: 33, borderWidth: 1, borderColor: colors.champagne, alignItems: 'center', justifyContent: 'center' },
  resultText: { color: colors.white, textAlign: 'center', fontSize: 25, lineHeight: 37 },
});
