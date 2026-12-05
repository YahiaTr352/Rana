import { useRef } from 'react';
import { View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { WebView } from 'react-native-webview';
import { router } from 'expo-router';
import { Notice, styles, Top } from './ui';
import { apiUrl } from '../lib/api';
import { useRana } from '../lib/state';
import { currentPayment } from '../screens/checkout';

export default function Stripe() {
  const { t, changed } = useRana();
  const finished = useRef(false);
  const url = currentPayment();
  const complete = (target: string) => {
    if (finished.current) return;
    try {
      const destination = new URL(target);
      if (destination.origin !== new URL(apiUrl).origin) return;
      if (!['/api/stripe-payment-success', '/api/stripe-payment-fail', '/api/v2/stripe/cancel'].includes(destination.pathname)) return;
      finished.current = true;
      changed();
      router.replace({ pathname: '/payment-done', params: { result: destination.pathname.endsWith('success') ? 'success' : 'cancel' } });
    } catch {
      return;
    }
  };
  return <SafeAreaView style={styles.page}>
    <Top title="Stripe" />
    {url ? <WebView source={{ uri: url }} originWhitelist={['https://*', new URL(apiUrl).origin]}
      onNavigationStateChange={event => complete(event.url)} startInLoadingState /> :
      <View style={styles.body}><Notice message={t('payment_unavailable')} error /></View>}
  </SafeAreaView>;
}
