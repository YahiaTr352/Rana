import { router } from 'expo-router';
import Drawer from 'expo-router/drawer';
import { StyleSheet, useWindowDimensions } from 'react-native';
import { ShopFeedback } from '../../components/shop-feedback';
import { directionStyle } from '../../components/ui';
import { ShopMenu } from '../../screens/account';
import { useRana } from '../../lib/state';

export const unstable_settings = { initialRouteName: '(tabs)' };

export default function ShopLayout() {
  const { rtl } = useRana();
  const { width } = useWindowDimensions();
  const direction = rtl ? 'rtl' : 'ltr';
  return <ShopFeedback>
    <Drawer
      drawerContent={({ navigation }) => <ShopMenu close={() => navigation.closeDrawer()} home={() => {
        navigation.closeDrawer();
        router.navigate('/home');
      }} />}
      screenOptions={{
        headerShown: false,
        drawerPosition: rtl ? 'right' : 'left',
        drawerStyle: [styles.drawer, directionStyle(direction), { width: Math.min(304, width - 56) }],
        drawerType: 'front',
        overlayColor: 'rgba(0, 0, 0, 0.54)',
      }}>
      <Drawer.Screen name="(tabs)" />
    </Drawer>
  </ShopFeedback>;
}

const styles = StyleSheet.create({
  drawer: { backgroundColor: '#FFFFFF', borderRadius: 0 },
});
