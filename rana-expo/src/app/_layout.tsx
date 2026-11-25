import { useFonts } from 'expo-font';
import { Image } from 'expo-image';
import { Stack } from 'expo-router';
import { StatusBar } from 'expo-status-bar';
import { Platform, StyleSheet, View } from 'react-native';
import { SafeAreaProvider, initialWindowMetrics } from 'react-native-safe-area-context';
import { RanaProvider, useRana } from '../lib/state';
import { art } from '../components/ui';
import PushRegistration from '../components/push';

export function Splash() {
  return <View style={styles.splash}><StatusBar style="light" />
    <Image source={art.splash} contentFit="contain" style={styles.splashLogo} />
  </View>;
}

function Root() {
  const { ready } = useRana();
  const [loaded, fontError] = useFonts({
    CairoRegular: require('../../assets/fonts/Cairo-Regular.ttf'),
    CairoMedium: require('../../assets/fonts/Cairo-Medium.ttf'),
    CairoBold: require('../../assets/fonts/Cairo-Bold.ttf'),
    MontserratRegular: require('../../assets/fonts/Montserrat-Regular.otf'),
    MontserratMedium: require('../../assets/fonts/Montserrat-Medium.otf'),
    MontserratBold: require('../../assets/fonts/Montserrat-Bold.otf'),
  });
  if (!ready || (!loaded && !fontError)) return <Splash />;
  return <View style={styles.background}>
    <View style={styles.app}>
      <StatusBar style="dark" />
      <Stack screenOptions={{ headerShown: false, contentStyle: { backgroundColor: '#FFFFFF' } }} />
      <PushRegistration />
    </View>
  </View>;
}

export default function RootLayout() {
  return <SafeAreaProvider initialMetrics={initialWindowMetrics}><RanaProvider><Root /></RanaProvider></SafeAreaProvider>;
}

const styles = StyleSheet.create({
  background: { flex: 1, alignItems: 'center', backgroundColor: '#F5F5F5' },
  app: { flex: 1, width: '100%', maxWidth: Platform.OS === 'web' ? 600 : undefined, backgroundColor: '#FFFFFF' },
  splash: { flex: 1, alignItems: 'center', justifyContent: 'center', backgroundColor: '#000000' },
  splashLogo: { width: 250, height: 300 },
});
