import { useCallback } from 'react';
import { Image } from 'expo-image';
import { router, Tabs } from 'expo-router';
import { Pressable, StyleSheet, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { art, colors, Label, RowView } from '../../components/ui';
import { useQuery } from '../../lib/query';
import { useRana } from '../../lib/state';

const tabs = [
  { name: 'home', label: 'Home', icon: art.logo },
  { name: 'favorites', label: 'favorite', icon: art.heart },
  { name: 'cart', label: 'cart', icon: art.shopping },
  { name: 'flash', label: 'Flash Deal', icon: art.flashIcon },
  { name: 'profile', label: 'Profile', icon: art.profile },
] as const;

export default function ShopLayout() {
  const { call, session, revision, t } = useRana();
  const load = useCallback(async (signal: AbortSignal) => session ? Number((await call('cart-count', { signal })).count) || 0 : 0, [call, session]);
  const count = useQuery(load, 0, revision);
  return <SafeAreaView edges={['top', 'left', 'right']} style={styles.background}>
    <Tabs screenOptions={{ headerShown: false, sceneStyle: { backgroundColor: colors.white } }} tabBar={({ state }) =>
      <SafeAreaView edges={['bottom']} style={styles.bar}>
        <RowView style={styles.tabs}>{tabs.map(tab => {
          const index = state.routes.findIndex(route => route.name === tab.name);
          const active = state.index === index;
          return <Pressable key={tab.name} accessibilityRole="tab" accessibilityLabel={t(tab.label)} accessibilityState={{ selected: active }}
            style={styles.tab} onPress={() => { if (!active) router.navigate('/' + tab.name); }}>
            <View>
              <Image source={tab.icon} contentFit="contain" tintColor={active && tab.name !== 'home' ? colors.gold : undefined}
                style={tab.name === 'home' ? styles.logo : styles.icon} />
              {tab.name === 'cart' && !!count.data && <View style={styles.badge}><Label style={styles.badgeText}>{count.data}</Label></View>}
            </View>
            {tab.name !== 'home' && <Label numberOfLines={1} style={[styles.label, active && { color: colors.gold }]}>{t(tab.label)}</Label>}
          </Pressable>;
        })}</RowView>
      </SafeAreaView>}>
      {tabs.map(tab => <Tabs.Screen key={tab.name} name={tab.name} options={{ title: t(tab.label) }} />)}
    </Tabs>
  </SafeAreaView>;
}

const styles = StyleSheet.create({
  background: { flex: 1, backgroundColor: colors.white },
  bar: { borderTopColor: colors.border, borderTopWidth: 1, backgroundColor: colors.white },
  tabs: { justifyContent: 'space-evenly', gap: 1, minHeight: 63, paddingHorizontal: 4 },
  tab: { flex: 1, alignItems: 'center', justifyContent: 'center', gap: 2, minHeight: 62 },
  logo: { width: 47, height: 47 },
  icon: { width: 23, height: 23 },
  label: { textAlign: 'center', fontSize: 10 },
  badge: { position: 'absolute', right: -11, top: -5, minWidth: 15, height: 15, borderRadius: 8, backgroundColor: colors.gold },
  badgeText: { color: colors.white, lineHeight: 15, fontSize: 9, textAlign: 'center' },
});
