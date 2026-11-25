import { useEffect } from 'react';
import { Platform } from 'react-native';
import Constants, { ExecutionEnvironment } from 'expo-constants';
import { router } from 'expo-router';
import { record, request, str } from '../lib/api';
import { useRana } from '../lib/state';

export default function PushRegistration() {
  const { session, language } = useRana();
  const token = session?.token;
  useEffect(() => {
    if (!token || Platform.OS !== 'android' || Constants.executionEnvironment === ExecutionEnvironment.StoreClient ||
      !Constants.expoConfig?.extra?.androidPushConfigured) return;
    let active = true;
    let tokenListener: { remove: () => void } | undefined;
    let responseListener: { remove: () => void } | undefined;
    const send = (value: unknown) => {
      const deviceToken = str(value);
      if (active && deviceToken) void request('profile/update-device-token', language, token, { body: { device_token: deviceToken } }).catch(() => undefined);
    };
    const open = (data: unknown) => {
      if (!active) return;
      const entry = record(data);
      const id = str(entry.item_type_id ?? entry.id);
      const type = str(entry.item_type ?? entry.type);
      if (id && type === 'product') router.push({ pathname: '/product/[id]', params: { id } });
      else if (id && type === 'order') router.push({ pathname: '/order/[id]', params: { id } });
      else router.push('/notifications');
    };
    void import('expo-notifications').then(async notifications => {
      if (!active) return;
      await notifications.setNotificationChannelAsync('default', { name: 'Rana Secret', importance: notifications.AndroidImportance.DEFAULT });
      if (!active) return;
      notifications.setNotificationHandler({
        handleNotification: async () => ({ shouldShowBanner: true, shouldShowList: true, shouldPlaySound: false, shouldSetBadge: false }),
      });
      responseListener = notifications.addNotificationResponseReceivedListener(response => open(response.notification.request.content.data));
      const last = notifications.getLastNotificationResponse();
      if (last) {
        open(last.notification.request.content.data);
        notifications.clearLastNotificationResponse();
      }
      let permissions = await notifications.getPermissionsAsync();
      if (!permissions.granted && permissions.canAskAgain) permissions = await notifications.requestPermissionsAsync();
      if (!active || !permissions.granted) return;
      tokenListener = notifications.addPushTokenListener(result => send(result.data));
      send((await notifications.getDevicePushTokenAsync()).data);
    }).catch(() => undefined);
    return () => {
      active = false;
      tokenListener?.remove();
      responseListener?.remove();
    };
  }, [language, token]);
  return null;
}
