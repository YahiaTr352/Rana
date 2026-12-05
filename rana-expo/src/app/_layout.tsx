import { useEffect, useState } from 'react';
import { useFonts } from 'expo-font';
import { Stack } from 'expo-router';
import { LocaleDirContext } from 'expo-router/react-navigation';
import { StatusBar } from 'expo-status-bar';
import { Platform, StyleSheet, View } from 'react-native';
import { GestureHandlerRootView } from 'react-native-gesture-handler';
import { SafeAreaProvider, initialWindowMetrics, useSafeAreaInsets } from 'react-native-safe-area-context';
import { useReducedMotion } from 'react-native-reanimated';
import { RanaProvider, useRana } from '../lib/state';
import { colors, directionStyle } from '../components/ui';
import { AnimatedBrand } from '../components/editorial';
import PushRegistration from '../components/push';

export function Splash() {
  return <View style={styles.splash}><StatusBar style="light" />
    <AnimatedBrand />
  </View>;
}

function Root() {
  const { ready, rtl } = useRana();
  const { top } = useSafeAreaInsets();
  const reducedMotion = useReducedMotion();
  const [introDone, setIntroDone] = useState(false);
  const [loaded, fontError] = useFonts({
    CairoRegular: require('../../assets/fonts/Cairo-Regular.ttf'),
    CairoMedium: require('../../assets/fonts/Cairo-Medium.ttf'),
    CairoBold: require('../../assets/fonts/Cairo-Bold.ttf'),
    MontserratRegular: require('../../assets/fonts/Montserrat-Regular.otf'),
    MontserratMedium: require('../../assets/fonts/Montserrat-Medium.otf'),
    MontserratBold: require('../../assets/fonts/Montserrat-Bold.otf'),
  });
  useEffect(() => {
    const timer = setTimeout(() => setIntroDone(true), reducedMotion ? 0 : 920);
    return () => clearTimeout(timer);
  }, [reducedMotion]);
  if (!ready || !introDone || (!loaded && !fontError)) return <Splash />;
  const direction = rtl ? 'rtl' : 'ltr';
  const webDirection = Platform.OS === 'web' ? { dir: direction } : {};
  return <View style={styles.background}>
    <View {...webDirection} style={[styles.app, directionStyle(direction)]}>
      <StatusBar style={Platform.OS === 'android' ? 'light' : 'dark'} />
      <LocaleDirContext.Provider value={direction}>
        <Stack screenOptions={{
          headerShown: false,
          animation: reducedMotion ? 'none' : rtl ? 'slide_from_left' : 'slide_from_right',
          contentStyle: { backgroundColor: colors.background, ...directionStyle(direction) },
        }} />
      </LocaleDirContext.Provider>
      <PushRegistration />
      {Platform.OS === 'android' && <View pointerEvents="none" style={[styles.statusBar, { height: top }]} />}
    </View>
  </View>;
}

export default function RootLayout() {
  return <GestureHandlerRootView style={styles.fill}>
    <SafeAreaProvider initialMetrics={initialWindowMetrics}><RanaProvider><Root /></RanaProvider></SafeAreaProvider>
  </GestureHandlerRootView>;
}

const styles = StyleSheet.create({
  fill: { flex: 1 },
  background: { flex: 1, alignItems: 'center', backgroundColor: colors.paper },
  app: { flex: 1, width: '100%', maxWidth: Platform.OS === 'web' ? 600 : undefined, backgroundColor: colors.background },
  splash: { flex: 1, alignItems: 'center', justifyContent: 'center', backgroundColor: colors.espresso },
  statusBar: { position: 'absolute', top: 0, width: '100%', backgroundColor: colors.espresso },
});
