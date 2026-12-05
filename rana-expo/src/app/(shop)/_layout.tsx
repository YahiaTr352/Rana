import { router } from 'expo-router';
import { Drawer, type DrawerContentComponentProps, useDrawerStatus } from 'expo-router/drawer';
import { StyleSheet, useWindowDimensions } from 'react-native';
import { ShopFeedback } from '../../components/shop-feedback';
import { colors, directionStyle } from '../../components/ui';
import { ShopMenu } from '../../screens/account';
import { useRana } from '../../lib/state';

export const unstable_settings = { initialRouteName: '(tabs)' };

function DrawerMenu({ navigation }: DrawerContentComponentProps) {
  const open = useDrawerStatus() === 'open';
  return <ShopMenu hidden={!open} close={() => navigation.closeDrawer()} home={() => {
    navigation.closeDrawer();
    router.navigate('/home');
  }} />;
}

export default function ShopLayout() {
  const { rtl } = useRana();
  const { width } = useWindowDimensions();
  const direction = rtl ? 'rtl' : 'ltr';
  return <ShopFeedback>
    <Drawer
      drawerContent={props => <DrawerMenu {...props} />}
      screenOptions={{
        headerShown: false,
        drawerPosition: rtl ? 'right' : 'left',
        drawerStyle: [styles.drawer, directionStyle(direction), { width: Math.min(326, width - 34) }],
        drawerType: 'front',
        overlayColor: 'rgba(36, 29, 36, 0.48)',
      }}>
      <Drawer.Screen name="(tabs)" />
    </Drawer>
  </ShopFeedback>;
}

const styles = StyleSheet.create({
  drawer: { backgroundColor: colors.background },
});
