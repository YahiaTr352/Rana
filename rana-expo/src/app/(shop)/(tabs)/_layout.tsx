import { type ComponentProps, type ReactNode, useCallback, useEffect, useRef, useState } from 'react';
import { router, Tabs, useFocusEffect, useIsFocused } from 'expo-router';
import { useDrawerStatus } from 'expo-router/drawer';
import { BackHandler, Platform, Pressable, StyleSheet, View } from 'react-native';
import Animated, { useAnimatedStyle, useReducedMotion, useSharedValue, withSpring, withTiming } from 'react-native-reanimated';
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
  const lift = useSharedValue(active ? 1 : 0);
  const reducedMotion = useReducedMotion();
  useEffect(() => {
    const value = active ? 1 : 0;
    lift.value = reducedMotion ? value : withSpring(value, { damping: 17, stiffness: 235 });
  }, [active, lift, reducedMotion]);
  const motion = useAnimatedStyle(() => ({ transform: [{ translateY: -lift.value * 2 }, { scale: 1 + lift.value * 0.08 }] }));
  return <View style={styles.tabLabel}>
    <Animated.View style={[styles.iconWrap, motion]}>
      <Icon name={icon} size={20} color={active ? colors.espresso : '#E5D3DC'} />
    </Animated.View>
    <Label numberOfLines={1} weight={active ? 'bold' : 'medium'} style={[styles.label, active && styles.selectedLabel]}>{label}</Label>
  </View>;
}

function TabTrack({ active, rtl, children }: { active: number; rtl: boolean; children: ReactNode }) {
  const [width, setWidth] = useState(0);
  const reducedMotion = useReducedMotion();
  const position = useSharedValue(active < 0 ? 0 : rtl ? tabs.length - 1 - active : active);
  const visible = useSharedValue(active < 0 ? 0 : 1);
  useEffect(() => {
    if (active >= 0) {
      const index = rtl ? tabs.length - 1 - active : active;
      position.value = reducedMotion ? index : withSpring(index, { damping: 21, stiffness: 215 });
    }
    visible.value = reducedMotion ? Number(active >= 0) : withTiming(Number(active >= 0), { duration: 140 });
  }, [active, position, reducedMotion, rtl, visible]);
  const slot = width / tabs.length;
  const motion = useAnimatedStyle(() => ({ opacity: visible.value, transform: [{ translateX: (position.value + 0.5) * slot - 24 }] }));
  return <View style={styles.track} onLayout={({ nativeEvent }) => setWidth(nativeEvent.layout.width)}>
    {width > 0 && <Animated.View pointerEvents="none" style={[styles.indicator, motion]} />}
    <RowView style={styles.tabs}>{children}</RowView>
  </View>;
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
        <TabTrack rtl={rtl} active={tabs.findIndex(tab => tab.name === state.routes[state.index]?.name)}>{tabs.map(tab => {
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
          return <Pressable key={tab.name} accessibilityRole="tab" accessibilityLabel={t(tab.label)} aria-selected={active}
            style={({ pressed }) => [styles.tab, pressed && styles.pressed]} onPress={press}
            onLongPress={() => emitter.emit({ type: 'tabLongPress', target: route.key })}>
            <TabLabel icon={active ? tab.selected : tab.icon} label={t(tab.label)} active={active} />
            {tab.name === 'cart' && session && !count.busy && count.data > 0 && <View style={styles.badge}>
              <Label style={styles.badgeText}>{count.data}</Label>
            </View>}
          </Pressable>;
        })}</TabTrack>
      </SafeAreaView>}>
      {tabs.map(tab => <Tabs.Screen key={tab.name} name={tab.name} options={{ title: t(tab.label) }} />)}
      <Tabs.Screen name="flash" options={{ href: null }} />
    </Tabs>
  </SafeAreaView>;
}

const styles = StyleSheet.create({
  background: { flex: 1, backgroundColor: colors.background },
  scene: { flex: 1 },
  hiddenScene: { display: 'none' },
  bar: { backgroundColor: colors.background, paddingHorizontal: 13, paddingTop: 5, paddingBottom: 5 },
  track: { ...directionStyle('ltr'), backgroundColor: colors.espresso, borderRadius: 26, boxShadow: '0px 4px 18px #30212E30' },
  tabs: { gap: 0, minHeight: 60, paddingVertical: 4 },
  tab: { flex: 1, alignItems: 'center', justifyContent: 'center', alignSelf: 'stretch' },
  pressed: { opacity: 0.72 },
  indicator: { position: 'absolute', left: 0, top: 7, width: 48, height: 29, borderRadius: 16, backgroundColor: colors.rose },
  tabLabel: { paddingVertical: 2, gap: 2, alignItems: 'center', width: '100%' },
  iconWrap: { height: 30, alignItems: 'center', justifyContent: 'center' },
  label: { color: '#E5D3DC', textAlign: 'center', fontSize: 10, lineHeight: 16, paddingHorizontal: 2 },
  selectedLabel: { color: colors.white },
  badge: { position: 'absolute', start: '62%', top: 3, minWidth: 16, height: 16, borderRadius: 8, backgroundColor: colors.champagne, paddingHorizontal: 3 },
  badgeText: { color: colors.espresso, lineHeight: 16, fontSize: 9, textAlign: 'center' },
});
