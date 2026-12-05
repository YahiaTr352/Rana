import { type ComponentProps, type ReactNode, useCallback, useEffect, useRef, useState } from 'react';
import { router, Tabs, useFocusEffect, useIsFocused } from 'expo-router';
import { useDrawerStatus } from 'expo-router/drawer';
import { Animated, BackHandler, Platform, Pressable, StyleSheet, View } from 'react-native';
import { useReducedMotion } from 'react-native-reanimated';
import { SafeAreaView } from 'react-native-safe-area-context';
import { colors, directionStyle, Icon, Label, RowView } from '../../../components/ui';
import { useShopFeedback } from '../../../components/shop-feedback';
import { item } from '../../../lib/api';
import { useQuery } from '../../../lib/query';
import { useRana } from '../../../lib/state';

const tabs = [
  { name: 'home', label: 'Home', icon: 'home-outline', selected: 'home' },
  { name: 'discover', label: 'discover_tab', icon: 'compass-outline', selected: 'compass' },
  { name: 'favorites', label: 'favorite', icon: 'heart-outline', selected: 'heart' },
  { name: 'cart', label: 'cart', icon: 'bag-outline', selected: 'bag' },
  { name: 'profile', label: 'profile_tab', icon: 'person-outline', selected: 'person' },
] as const;

export const unstable_settings = { initialRouteName: 'home' };

function WebTabScene({ children }: { children: ReactNode }) {
  const focused = useIsFocused();
  return <View style={focused ? styles.scene : styles.hiddenScene}>{children}</View>;
}

function TabLabel({ label, icon, active }: { label: string; icon: ComponentProps<typeof Icon>['name']; active: boolean }) {
  const [scale] = useState(() => new Animated.Value(1));
  const previous = useRef(active);
  const reducedMotion = useReducedMotion();
  useEffect(() => {
    if (previous.current === active || reducedMotion) return;
    previous.current = active;
    scale.setValue(0.8);
    const animation = Animated.timing(scale, { toValue: 1, duration: 200, useNativeDriver: Platform.OS !== 'web' });
    animation.start();
    return () => animation.stop();
  }, [active, reducedMotion, scale]);
  const color = active ? colors.gold : colors.muted;
  return <Animated.View style={[styles.tabLabel, { transform: [{ scale }] }]}>
    <View style={[styles.iconWrap, active && styles.active]}>
      <Icon name={icon} size={19} color={color} />
    </View>
    <Label numberOfLines={1} weight={active ? 'bold' : 'medium'} style={[styles.label, { color }]}>{label}</Label>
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
    <Tabs backBehavior="none" screenOptions={{ headerShown: false, sceneStyle: { backgroundColor: colors.background, ...directionStyle(direction) } }}
      screenLayout={Platform.OS === 'web' ? ({ children }) => <WebTabScene>{children}</WebTabScene> : undefined} tabBar={({ emitter, navigateToTab, state }) =>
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
            const event = emitter.emit({ type: 'tabPress', target: route.key, canPreventDefault: true });
            if (!active && !event.defaultPrevented) navigateToTab(route.key);
          };
          return <Pressable key={tab.name} accessibilityRole="tab" accessibilityLabel={t(tab.label)} accessibilityState={{ selected: active }}
            style={styles.tab} onPress={press}
            onLongPress={() => emitter.emit({ type: 'tabLongPress', target: route.key })}>
            <TabLabel icon={active ? tab.selected : tab.icon} label={t(tab.label)} active={active} />
            {tab.name === 'cart' && session && !count.busy && count.data > 0 && <View style={styles.badge}>
              <Label style={styles.badgeText}>{count.data}</Label>
            </View>}
          </Pressable>;
        })}</RowView>
      </SafeAreaView>}>
      {tabs.map(tab => <Tabs.Screen key={tab.name} name={tab.name} options={{ title: t(tab.label) }} />)}
      <Tabs.Screen name="flash" options={{ href: null }} />
    </Tabs>
  </SafeAreaView>;
}

const styles = StyleSheet.create({
  background: { flex: 1, backgroundColor: colors.white },
  scene: { flex: 1 },
  hiddenScene: { display: 'none' },
  bar: { backgroundColor: colors.white, borderTopWidth: 1, borderColor: colors.border, boxShadow: '0px -4px 22px #2F201A0E' },
  tabs: { gap: 0, minHeight: 63, paddingHorizontal: 7, paddingVertical: 4 },
  tab: { flex: 1, alignItems: 'center', justifyContent: 'center', alignSelf: 'stretch' },
  tabLabel: { paddingTop: 3, paddingBottom: 3, gap: 1, alignItems: 'center', width: '100%' },
  iconWrap: { width: 43, height: 28, borderRadius: 14, alignItems: 'center', justifyContent: 'center' },
  active: { backgroundColor: colors.paper },
  label: { textAlign: 'center', fontSize: 10, lineHeight: 17, paddingHorizontal: 2 },
  badge: { position: 'absolute', start: '60%', top: 3, minWidth: 16, height: 16, borderRadius: 8, backgroundColor: colors.gold, paddingHorizontal: 3 },
  badgeText: { color: colors.white, lineHeight: 16, fontSize: 9, textAlign: 'center' },
});
