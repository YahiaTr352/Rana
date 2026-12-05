import { useCallback, useEffect, useRef, useState } from 'react';
import { Image } from 'expo-image';
import { router, Tabs, useFocusEffect } from 'expo-router';
import { useDrawerStatus } from 'expo-router/drawer';
import { Animated, BackHandler, Platform, Pressable, StyleSheet, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { art, colors, directionStyle, Label, RowView } from '../../../components/ui';
import { useShopFeedback } from '../../../components/shop-feedback';
import { item } from '../../../lib/api';
import { useQuery } from '../../../lib/query';
import { useRana } from '../../../lib/state';

const tabs = [
  { name: 'home', label: 'Home', icon: art.logo },
  { name: 'favorites', label: 'favorite', icon: art.heart },
  { name: 'cart', label: 'cart', icon: art.shopping },
  { name: 'flash', label: 'Flash Deal', icon: art.flashIcon },
  { name: 'profile', label: 'Profile', icon: art.profile },
] as const;

export const unstable_settings = { initialRouteName: 'home' };

function TabLabel({ label, icon, active }: { label: string; icon: number; active: boolean }) {
  const [scale] = useState(() => new Animated.Value(1));
  const previous = useRef(active);
  useEffect(() => {
    if (previous.current === active) return;
    previous.current = active;
    scale.setValue(0.8);
    const animation = Animated.timing(scale, { toValue: 1, duration: 200, useNativeDriver: Platform.OS !== 'web' });
    animation.start();
    return () => animation.stop();
  }, [active, scale]);
  const color = active ? colors.gold : colors.blueGray;
  return <Animated.View style={[styles.tabLabel, { transform: [{ scale }] }]}>
    <Image source={icon} contentFit="contain" tintColor={color} style={styles.icon} />
    <Label numberOfLines={1} style={[styles.label, { color }]}>{label}</Label>
  </Animated.View>;
}

export default function ShopTabs() {
  const { call, session, revision, rtl, t } = useRana();
  const show = useShopFeedback();
  const drawerStatus = useDrawerStatus();
  const lastBack = useRef(0);
  const load = useCallback(async (signal: AbortSignal) => {
    if (!session) return 0;
    return Number(item(await call('profile/counters', { signal })).cart_item_count) || 0;
  }, [call, session]);
  const count = useQuery(load, 0, revision);
  const direction = rtl ? 'rtl' : 'ltr';

  useFocusEffect(useCallback(() => {
    if (Platform.OS !== 'android' || drawerStatus === 'open') return;
    lastBack.current = 0;
    const listener = BackHandler.addEventListener('hardwareBackPress', () => {
      const now = Date.now();
      if (now - lastBack.current < 500) {
        BackHandler.exitApp();
      } else {
        lastBack.current = now;
        router.navigate('/home');
        show(t('exit_hint'));
      }
      return true;
    });
    return () => listener.remove();
  }, [drawerStatus, show, t]));

  return <SafeAreaView edges={['top', 'left', 'right']} style={[styles.background, directionStyle(direction)]}>
    <Tabs backBehavior="none" screenOptions={{ headerShown: false, sceneStyle: { backgroundColor: colors.white, ...directionStyle(direction) } }} tabBar={({ navigation, state }) =>
      <SafeAreaView edges={['bottom']} style={styles.bar}>
        <RowView style={styles.tabs}>{tabs.map(tab => {
          const route = state.routes.find(entry => entry.name === tab.name);
          if (!route) return null;
          const active = state.routes[state.index]?.key === route.key;
          const press = () => {
            if (!session && (tab.name === 'cart' || tab.name === 'favorites')) {
              show(t('login_required'));
              return;
            }
            if (!session && tab.name === 'profile') {
              router.replace('/login');
              return;
            }
            const event = navigation.emit({ type: 'tabPress', target: route.key, canPreventDefault: true });
            if (!active && !event.defaultPrevented) navigation.navigate(route.name);
          };
          return <Pressable key={tab.name} accessibilityRole="tab" accessibilityLabel={t(tab.label)} accessibilityState={{ selected: active }}
            style={styles.tab} onPress={press}
            onLongPress={() => navigation.emit({ type: 'tabLongPress', target: route.key })}>
            {tab.name === 'home'
              ? <Image source={tab.icon} contentFit="contain" style={styles.logo} />
              : <TabLabel icon={tab.icon} label={t(tab.label)} active={active} />}
            {tab.name === 'cart' && session && !count.busy && <View style={styles.badge}>
              <Label style={styles.badgeText}>{count.data}</Label>
            </View>}
          </Pressable>;
        })}</RowView>
      </SafeAreaView>}>
      {tabs.map(tab => <Tabs.Screen key={tab.name} name={tab.name} options={{ title: t(tab.label) }} />)}
    </Tabs>
  </SafeAreaView>;
}

const styles = StyleSheet.create({
  background: { flex: 1, backgroundColor: colors.white },
  bar: { backgroundColor: colors.white, boxShadow: '0px -2px 6px #00000029' },
  tabs: { gap: 0, height: 65, paddingHorizontal: 10, paddingVertical: 3 },
  tab: { flex: 1, alignItems: 'center', justifyContent: 'center', alignSelf: 'stretch' },
  tabLabel: { flex: 1, paddingTop: 10, gap: 4, alignItems: 'center' },
  logo: { width: 45, height: 45 },
  icon: { width: 18, height: 18 },
  label: { textAlign: 'center', fontSize: 11, lineHeight: 17 },
  badge: { position: 'absolute', start: '57%', top: 5, minWidth: 16, height: 16, borderRadius: 8, backgroundColor: colors.gold, paddingHorizontal: 2 },
  badgeText: { color: colors.white, lineHeight: 16, fontSize: 9, textAlign: 'center' },
});
