import { Linking } from 'react-native';
import { router } from 'expo-router';
import { Button, Notice, Page } from './ui';
import { useRana } from '../lib/state';
import { currentPayment } from '../screens/checkout';

export default function Stripe() {
  const { t } = useRana();
  const url = currentPayment();
  return <Page title="Stripe">
    {url && <Button title={t('open_payment')} onPress={() => { void Linking.openURL(url); }} />}
    <Notice message={t(url ? 'web_payment_status' : 'payment_unavailable')} />
    <Button title={t('orders')} outline onPress={() => router.replace('/orders')} />
  </Page>;
}
