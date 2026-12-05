import { useFonts } from 'expo-font';
import { Image } from 'expo-image';
import { Stack } from 'expo-router';
import { LocaleDirContext } from 'expo-router/react-navigation';
import { StatusBar } from 'expo-status-bar';
import { Platform, StyleSheet, View } from 'react-native';
import { GestureHandlerRootView } from 'react-native-gesture-handler';
import { SafeAreaProvider, initialWindowMetrics, useSafeAreaInsets } from 'react-native-safe-area-context';
import { RanaProvider, useRana } from '../lib/state';
import { art, directionStyle } from '../components/ui';
import PushRegistration from '../components/push';

export function Splash() {
  return <View style={styles.splash}><StatusBar style="light" />
    <Image source={art.splash} contentFit="contain" style={styles.splashLogo} />
  </View>;
}

function Root() {
  const { ready, rtl } = useRana();
  const { top } = useSafeAreaInsets();
  const [loaded, fontError] = useFonts({
    CairoRegular: require('../../assets/fonts/Cairo-Regular.ttf'),
    CairoMedium: require('../../assets/fonts/Cairo-Medium.ttf'),
    CairoBold: require('../../assets/fonts/Cairo-Bold.ttf'),
    RobotoRegular: require('../../assets/fonts/Roboto-Regular.ttf'),
    RobotoMedium: require('../../assets/fonts/Roboto-Medium.ttf'),
    RobotoBold: require('../../assets/fonts/Roboto-Bold.ttf'),
  });
  if (!ready || (!loaded && !fontError)) return <Splash />;
  const direction = rtl ? 'rtl' : 'ltr';
  const webDirection = Platform.OS === 'web' ? { dir: direction } : {};
  return <View style={styles.background}>
    <View {...webDirection} style={[styles.app, directionStyle(direction)]}>
      <StatusBar style={Platform.OS === 'android' ? 'light' : 'dark'} />
      <LocaleDirContext.Provider value={direction}>
        <Stack screenOptions={{
          headerShown: false,
          animation: rtl ? 'slide_from_left' : 'slide_from_right',
          contentStyle: { backgroundColor: '#FFFFFF', ...directionStyle(direction) },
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
  background: { flex: 1, alignItems: 'center', backgroundColor: '#F5F5F5' },
  app: { flex: 1, width: '100%', maxWidth: Platform.OS === 'web' ? 600 : undefined, backgroundColor: '#FFFFFF' },
  splash: { flex: 1, alignItems: 'center', justifyContent: 'center', backgroundColor: '#000000' },
  splashLogo: { width: 250, height: 300 },
  statusBar: { position: 'absolute', top: 0, width: '100%', backgroundColor: '#333333' },
});
