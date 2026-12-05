import { useCallback, useState } from 'react';
import { KeyboardAvoidingView, Linking, Modal, Platform, Pressable, ScrollView, StyleSheet, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { router, useLocalSearchParams } from 'expo-router';
import { Button, colors, directionStyle, Field, Icon, IconButton, Label, MenuItem, Notice, Page, Photo, Result, RowView, Section, styles, TextButton } from '../components/ui';
import { imageUrl, item, key, record, type Row, rows, str } from '../lib/api';
import { useAction, useQuery } from '../lib/query';
import { useRana } from '../lib/state';
import { RequireAccount } from './auth';
import { openCheckout, OrderLine } from './checkout';

function Pager({ page, total, onChange }: { page: number; total: number; onChange: (page: number) => void }) {
  const { t } = useRana();
  if (total <= 1) return null;
  return <RowView style={{ justifyContent: 'space-between' }}>
    <TextButton title={t('previous')} disabled={page <= 1} onPress={() => onChange(page - 1)} />
    <Label>{page} / {total}</Label>
    <TextButton title={t('next')} disabled={page >= total} onPress={() => onChange(page + 1)} />
  </RowView>;
}

function OrdersContent({ returns }: { returns: boolean }) {
  const { t, call, currencyText, revision } = useRana();
  const [page, nextPage] = useState(1);
  const path = returns ? 'order_return' : 'purchase-history';
  const load = useCallback((signal: AbortSignal) => call(path, { signal, query: { page } }), [call, page, path]);
  const query = useQuery(load, {}, revision);
  const entries = rows(query.data);
  return <Page title={t(returns ? 'returned_orders' : 'orders')} refreshing={query.busy} reload={query.reload}>
    <Result {...query} empty={!entries.length ? t('no_orders') : undefined}>
      {entries.map(order => <View key={str(order.id)} style={styles.panel}>
        <MenuItem title={'#' + str(order.code ?? order.id)} detail={str(order.date)}
          onPress={() => router.push({ pathname: returns ? '/return/[id]' : '/order/[id]', params: { id: str(order.id) } })} />
        <OrderStatus order={order} />
        <Label weight="bold">{currencyText(order.grand_total ?? order.total)}</Label>
      </View>)}
      <Pager page={page} total={Number(record(query.data.meta).last_page) || 1} onChange={nextPage} />
    </Result>
  </Page>;
}

export function Orders({ returns = false }: { returns?: boolean }) {
  return <RequireAccount><OrdersContent returns={returns} /></RequireAccount>;
}

function OrderStatus({ order }: { order: Row }) {
  const { t } = useRana();
  const shipping = str(order.delivery_status_string ?? order.delivery_status ?? order.status);
  const payment = str(order.payment_status_string ?? order.payment_status);
  return <>
    {!!shipping && <Label>{t('shipping_status') + ' · ' + shipping}</Label>}
    {!!payment && <Label>{t('payment_status') + ' · ' + payment}</Label>}
  </>;
}

function OrderContent({ returning }: { returning: boolean }) {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { call, t, changed, currencyText, rtl } = useRana();
  const [showReturn, setShowReturn] = useState(false);
  const [ids, setIds] = useState<number[]>([]);
  const [reason, setReason] = useState('');
  const [submitted, setSubmitted] = useState(false);
  const [notice, setNotice] = useState('');
  const action = useAction();
  const load = useCallback(async (signal: AbortSignal) => {
    if (returning) {
      const order = item(await call('order_return/' + key(id), { signal }));
      return { order, products: rows(order.order_items) };
    }
    const [detail, listing] = await Promise.all([
      call('purchase-history-details/' + key(id), { signal }),
      call('purchase-history-items/' + key(id), { signal }),
    ]);
    return { order: item(detail), products: rows(listing) };
  }, [call, id, returning]);
  const query = useQuery(load, { order: {}, products: [] } as { order: Row; products: Row[] });
  const { order, products } = query.data;
  const payment = str(order.payment_status);
  const canRepay = !returning && ['unpaid', 'failed'].includes(payment) && str(order.payment_type).toLowerCase() === 'stripe';
  const deliveredAndPaid = order.delivery_status === 'delivered' && order.payment_status === 'paid';
  const canReturn = !returning && !submitted && (order.can_return ?? order.return_order ?? deliveredAndPaid) === true;
  const reorder = () => void action.run(async () => {
    const response = await call('re-order', { body: { order_id: Number(id) } });
    changed();
    setNotice(str(response.message, t('added_to_cart')));
  });
  const repay = () => void action.run(async () => {
    const result = item(await call('re-pay-order', { body: { order_id: Number(id) } }));
    openCheckout(result.payment_url);
  });
  const submitReturn = () => void action.run(async () => {
    if (!ids.length) throw Error('choose_products');
    const result = await call('order_return', { body: { order_id: Number(id), products: ids, reason: reason.trim() } });
    setSubmitted(true);
    setShowReturn(false);
    setIds([]);
    setReason('');
    setNotice(str(result.message, t('return_sent')));
    changed();
    query.reload();
  });
  const tracking = imageUrl(order.shipment_url ?? order.tracking_url ?? order.tracking_link);
  const address = record(order.shipping_address);
  const addressText = [str(address.address), str(address.city), str(address.postal_code), str(address.country)].filter(Boolean).join(', ');
  return <Page title={t(returning ? 'return_details' : 'order_details')} refreshing={query.busy} reload={query.reload}>
    <Result {...query}>
      <View style={styles.panel}>
        <Label weight="bold">#{str(order.code, id)}</Label>
        <Label style={styles.muted}>{str(order.date)}</Label>
        <OrderStatus order={order} />
        {!!addressText && <Label>{addressText}</Label>}
        {!!tracking && <TextButton title={t('track_shipment')} onPress={() => void action.run(async () => {
          await Linking.openURL(tracking);
        })} />}
      </View>
      <Section title={t('products')}>{products.map((entry, index) => <OrderLine
        key={str(entry.id, String(index))} title={str(entry.product_name ?? entry.name)}
        image={entry.thumbnail_image ?? item(entry.thumbnail_img).url}
        detail={[str(entry.variation), currencyText(entry.price), '× ' + str(entry.quantity)].filter(Boolean).join(' • ')}
        onPress={entry.product_id ? () => router.push({ pathname: '/product/[id]', params: { id: str(entry.product_id) } }) : undefined} />)}</Section>
      <View style={styles.panel}>
        {[
          ['subtotal', order.subtotal ?? order.sub_total], ['tax', order.tax],
          ['shipping', order.shipping_cost], ['discount', order.coupon_discount ?? order.discount], ['total', order.grand_total ?? order.total],
        ].filter(([, value]) => value !== undefined).map(([label, value]) => <RowView key={str(label)} style={{ justifyContent: 'space-between' }}>
          <Label weight={label === 'total' ? 'bold' : 'regular'}>{t(str(label))}</Label>
          <Label weight={label === 'total' ? 'bold' : 'regular'}>{currencyText(value)}</Label>
        </RowView>)}
      </View>
      {!!notice && <Notice message={notice} />}
      {!!action.error && !showReturn && <Notice message={action.error} error />}
      {!returning && deliveredAndPaid && !!products.length && <Button title={t('reorder')} outline disabled={action.busy} onPress={reorder} />}
      {canRepay && <Button title={t('pay')} loading={action.busy} onPress={repay} />}
      {canReturn && !!products.length && <>
        <Button title={t('request_return')} style={orderStyles.returnButton} onPress={() => {
          action.setError('');
          setShowReturn(true);
        }} />
        <Modal transparent visible={showReturn} animationType="slide" onRequestClose={() => setShowReturn(false)}>
          <KeyboardAvoidingView behavior={Platform.OS === 'ios' ? 'padding' : undefined}
            style={[orderStyles.overlay, directionStyle(rtl ? 'rtl' : 'ltr')]}>
            <Pressable style={StyleSheet.absoluteFill} onPress={() => setShowReturn(false)} accessible={false} />
            <SafeAreaView edges={['bottom']} accessibilityViewIsModal style={orderStyles.sheet}>
              <ScrollView keyboardShouldPersistTaps="handled" contentContainerStyle={orderStyles.sheetContent}>
                <RowView style={orderStyles.heading}>
                  <Label weight="bold" style={orderStyles.sheetTitle}>{t('returned_orders')}</Label>
                  <IconButton name="close" label={t('close')} onPress={() => setShowReturn(false)} />
                </RowView>
                <Label style={styles.muted}>{t('choose_products')}</Label>
                {products.map(entry => {
                  const entryId = Number(entry.id);
                  const title = str(entry.product_name ?? entry.name);
                  const selected = ids.includes(entryId);
                  return <Pressable key={entryId} accessibilityRole="checkbox" accessibilityLabel={title} aria-checked={selected}
                    onPress={() => setIds(current => current.includes(entryId)
                      ? current.filter(value => value !== entryId)
                      : [...current, entryId])}>
                    <RowView style={orderStyles.item}>
                      <Icon name={selected ? 'checkbox' : 'square-outline'} size={19} color={colors.gold} />
                      <Photo value={entry.thumbnail_image ?? item(entry.thumbnail_img).url} style={orderStyles.image} catalogMedia />
                      <View style={styles.flex}>
                        {!!str(entry.category) && <Label style={styles.muted}>{str(entry.category)}</Label>}
                        <Label numberOfLines={2}>{title}</Label>
                        <Label style={orderStyles.sheetTitle}>{str(entry.quantity)}</Label>
                      </View>
                    </RowView>
                  </Pressable>;
                })}
                <Field label={t('return_reason')} value={reason} onChangeText={setReason} multiline maxLength={1000} />
                {!!action.error && <Notice message={action.error} error />}
                <Button title={t('send')} disabled={!ids.length} loading={action.busy} onPress={submitReturn} />
              </ScrollView>
            </SafeAreaView>
          </KeyboardAvoidingView>
        </Modal>
      </>}
    </Result>
  </Page>;
}

export function Order({ returning = false }: { returning?: boolean }) {
  return <RequireAccount><OrderContent returning={returning} /></RequireAccount>;
}

const orderStyles = StyleSheet.create({
  returnButton: { backgroundColor: colors.red, borderColor: colors.red },
  overlay: { flex: 1, backgroundColor: '#00000054', justifyContent: 'flex-end' },
  sheet: { backgroundColor: colors.white, maxHeight: '88%', borderTopStartRadius: 25, borderTopEndRadius: 25 },
  sheetContent: { gap: 12, paddingHorizontal: 25, paddingVertical: 16 },
  heading: { justifyContent: 'space-between' },
  sheetTitle: { color: colors.gold, fontSize: 20, lineHeight: 28 },
  item: { paddingVertical: 8 },
  image: { width: 65, height: 100 },
});
