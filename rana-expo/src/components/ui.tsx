import { type ComponentRef, type ReactNode, type Ref, useState } from 'react';
import {
  ActivityIndicator, Platform, Pressable, RefreshControl, ScrollView, StyleSheet, Text, TextInput,
  View, type ScrollViewProps, type TextInputProps, type TextProps, type ViewStyle, type StyleProp, useWindowDimensions,
} from 'react-native';
import { Image, type ImageSource, type ImageStyle } from 'expo-image';
import { SafeAreaView } from 'react-native-safe-area-context';
import { router } from 'expo-router';
import { Ionicons } from '@expo/vector-icons';
import { imageUrl } from '../lib/api';
import { useRana } from '../lib/state';

export const colors = {
  gold: '#785447', champagne: '#E4C2AA', black: '#241D24', white: '#FFFCFA', background: '#F8F4F1',
  paper: '#F1E8E4', espresso: '#30212E', line: '#D8BBB2',
  border: '#EADFDA', muted: '#675B62', subtle: '#75656B', red: '#A83445', blueGray: '#AC9AA2',
  rose: '#EED9D7',
};

export const art = {
  splash: require('../../assets/logo.png'),
  logo: require('../../assets/logo_without_name.png'),
  banner: require('../../assets/images/backgroundSplash.png'),
  editorialIvory: require('../../assets/images/editorial-ivory.jpg'),
  editorialPlum: require('../../assets/images/rana-plum-campaign.jpg'),
  editorialNoir: require('../../assets/images/editorial-noir.jpg'),
  editorialDetail: require('../../assets/images/editorial-detail.jpg'),
  brand: require('../../assets/images/brand_image.png'),
  flash: require('../../assets/images/flash_image.png'),
  person: require('../../assets/images/person_image_png.png'),
  placeholder: require('../../assets/images/product_image.png'),
  couponCard: require('../../assets/images/coupon_card.svg'),
  stripe: require('../../assets/icons/strip icon.png'),
  account: require('../../assets/icons/account.svg'),
  address: require('../../assets/icons/address_icon.svg'),
  brands: require('../../assets/icons/brands.svg'),
  category: require('../../assets/icons/category.svg'),
  coupon: require('../../assets/icons/coupon_icon.png'),
  currency: require('../../assets/icons/currency.png'),
  delete: require('../../assets/icons/delete_icon.svg'),
  edit: require('../../assets/icons/edit_icon.svg'),
  faq: require('../../assets/icons/faq_icon.svg'),
  filter: require('../../assets/icons/filter_icon.svg'),
  flashIcon: require('../../assets/icons/flash.svg'),
  heart: require('../../assets/icons/love_outline_icon.svg'),
  heartOn: require('../../assets/icons/love_icon.svg'),
  home: require('../../assets/icons/homeDrawer.svg'),
  logout: require('../../assets/icons/logOut.svg'),
  newProducts: require('../../assets/icons/newProducts.svg'),
  notification: require('../../assets/icons/notification_icon.svg'),
  notificationDrawer: require('../../assets/icons/notificatiionDrawer.svg'),
  notificationHome: require('../../assets/icons/notifications.svg'),
  order: require('../../assets/icons/order_icon.svg'),
  returned: require('../../assets/icons/cancel_order_icon.svg'),
  profile: require('../../assets/icons/profile.svg'),
  search: require('../../assets/icons/search_icon.svg'),
  setting: require('../../assets/icons/setting_icon.svg'),
  shopping: require('../../assets/icons/shoppingBag.svg'),
  star: require('../../assets/icons/ourStars.svg'),
  support: require('../../assets/icons/support_icon.svg'),
};

export function Label({ style, weight = 'regular', ...props }: TextProps & { weight?: 'regular' | 'medium' | 'bold' }) {
  const { rtl, language } = useRana();
  const family = (language === 'ar' ? 'Cairo' : 'Montserrat') + { regular: 'Regular', medium: 'Medium', bold: 'Bold' }[weight];
  const textAlign = Platform.OS === 'android' ? 'auto' : rtl ? 'right' : 'left';
  return <Text {...props} style={[styles.label, { fontFamily: family, textAlign, writingDirection: rtl ? 'rtl' : 'ltr' }, style]} />;
}

export function Display({ style, ...props }: TextProps) {
  const { rtl } = useRana();
  const fontFamily = rtl ? 'CairoBold' : Platform.select({ ios: 'Georgia', android: 'serif', default: 'Georgia, serif' });
  return <Label {...props} accessibilityRole={props.accessibilityRole ?? 'header'} style={[styles.display, { fontFamily }, style]} />;
}

export function directionStyle(direction: 'rtl' | 'ltr'): ViewStyle & { writingDirection?: 'rtl' | 'ltr' } {
  return Platform.OS === 'web' ? { writingDirection: direction } : { direction };
}

export function RowView({ children, style }: { children: ReactNode; style?: StyleProp<ViewStyle> }) {
  const { rtl } = useRana();
  return <View style={[styles.row, directionStyle(rtl ? 'rtl' : 'ltr'), style]}>{children}</View>;
}

export function Icon({ name, size = 22, color = colors.black }: {
  name: keyof typeof Ionicons.glyphMap; size?: number; color?: string;
}) {
  return <Ionicons name={name} size={size} color={color} />;
}

export function IconButton({ name, label, onPress, color }: {
  name: keyof typeof Ionicons.glyphMap; label: string; onPress: () => void; color?: string;
}) {
  return <Pressable accessibilityRole="button" accessibilityLabel={label} onPress={onPress}
    style={({ pressed }) => [styles.iconButton, pressed && styles.iconPressed]}>
    <Icon name={name} color={color} />
  </Pressable>;
}

export function Photo({ value, fallback = art.placeholder, style, fit = 'cover', catalogMedia = false }: {
  value?: unknown; fallback?: ImageSource | number; style?: StyleProp<ImageStyle>; fit?: 'cover' | 'contain' | 'fill'; catalogMedia?: boolean;
}) {
  const source = imageUrl(value, catalogMedia);
  const [failed, setFailed] = useState<string>();
  return <Image source={source && source !== failed ? { uri: source } : fallback} style={style}
    contentFit={fit} loading={catalogMedia ? 'lazy' : undefined} onError={() => setFailed(source)} accessibilityIgnoresInvertColors />;
}

export function Button({ title, onPress, outline, loading, disabled, style }: {
  title: string; onPress: () => void; outline?: boolean; loading?: boolean; disabled?: boolean; style?: StyleProp<ViewStyle>;
}) {
  return <Pressable accessibilityRole="button" accessibilityLabel={title}
    accessibilityState={{ disabled: !!disabled || !!loading, busy: !!loading }}
    disabled={loading || disabled} onPress={onPress}
    style={({ pressed }) => [styles.button, outline && styles.outline, (pressed || disabled) && styles.faded, style]}>
    {loading ? <ActivityIndicator color={outline ? colors.gold : colors.white} /> :
      <Label weight="bold" style={[styles.buttonText, outline && styles.outlineText]}>{title}</Label>}
  </Pressable>;
}

export function TextButton({ title, onPress, disabled }: { title: string; onPress: () => void; disabled?: boolean }) {
  return <Pressable accessibilityRole="button" accessibilityState={{ disabled: !!disabled }} disabled={disabled} onPress={onPress} style={styles.link}>
    <Label weight="medium" style={{ color: disabled ? colors.subtle : colors.gold, textAlign: 'center' }}>{title}</Label>
  </Pressable>;
}

export function Field({ label, secret, hideLabel, borderless, style, ...props }: TextInputProps & {
  label: string; secret?: boolean; hideLabel?: boolean; borderless?: boolean;
}) {
  const { t, rtl, language } = useRana();
  const [visible, show] = useState(false);
  const keyboard = props.keyboardType ?? 'default';
  const leftToRight = secret || ['email-address', 'phone-pad', 'number-pad', 'decimal-pad', 'url'].includes(keyboard);
  const direction = rtl && !leftToRight ? 'rtl' : 'ltr';
  return <View style={styles.field}>
    {!hideLabel && <Label weight="medium">{label}</Label>}
    <RowView style={borderless ? undefined : styles.inputBox}>
      <TextInput {...props} accessibilityLabel={label} placeholderTextColor={colors.subtle}
        secureTextEntry={secret && !visible} autoCapitalize={props.autoCapitalize ?? 'none'}
        style={[styles.input, {
          fontFamily: language === 'ar' ? 'CairoRegular' : 'MontserratRegular',
          ...directionStyle(direction), writingDirection: direction, textAlign: rtl ? 'right' : 'left',
        }, props.multiline && styles.multiline, style]} />
      {secret && <IconButton name={visible ? 'eye-outline' : 'eye-off-outline'} label={t(visible ? 'hide_password' : 'show_password')} onPress={() => show(!visible)} />}
    </RowView>
  </View>;
}

export function Heading({ title, subtitle, logo = false }: { title: string; subtitle?: string; logo?: boolean }) {
  return <View style={styles.heading}>
    {logo && <Image source={art.logo} contentFit="contain" style={styles.headingLogo} />}
    <Display style={styles.title}>{title}</Display>
    {!!subtitle && <Label style={styles.subtitle}>{subtitle}</Label>}
  </View>;
}

export function Top({ title, right, onBack }: { title?: string; right?: ReactNode; onBack?: () => void }) {
  const { rtl, t } = useRana();
  return <RowView style={styles.top}>
    <IconButton name={rtl ? 'chevron-forward' : 'chevron-back'} label={t('back')} onPress={onBack ?? (() => {
      if (router.canGoBack()) router.back();
      else router.replace('/home');
    })} />
    <Display numberOfLines={1} style={styles.topTitle}>{title}</Display>
    <View style={styles.topSide}>{right}</View>
  </RowView>;
}

export function Page({ children, title, right, onBack, padded = true, refreshing, reload, scrollRef, onScroll, onLayout, onContentSizeChange }: {
  children: ReactNode; title?: string; right?: ReactNode; onBack?: () => void; padded?: boolean; refreshing?: boolean; reload?: () => void;
  scrollRef?: Ref<ComponentRef<typeof ScrollView>>;
} & Pick<ScrollViewProps, 'onScroll' | 'onLayout' | 'onContentSizeChange'>) {
  return <SafeAreaView edges={['top', 'left', 'right', 'bottom']} style={styles.page}>
    {title !== undefined && <Top title={title} right={right} onBack={onBack} />}
    <ScrollView ref={scrollRef} onScroll={onScroll} scrollEventThrottle={onScroll ? 16 : undefined}
      onLayout={onLayout} onContentSizeChange={onContentSizeChange}
      keyboardShouldPersistTaps="handled" contentContainerStyle={[styles.grow, padded && styles.body]}
      refreshControl={reload && <RefreshControl refreshing={!!refreshing} onRefresh={reload} tintColor={colors.gold} />}>
      {children}
    </ScrollView>
  </SafeAreaView>;
}

export function PaginationStatus({ busy, error, retry }: { busy: boolean; error: string; retry: () => void }) {
  const { t } = useRana();
  if (error) return <Notice message={error} error retry={retry} />;
  return busy ? <ActivityIndicator color={colors.gold} size="small"
    style={{ paddingVertical: 14 }} aria-label={t('loading')} aria-busy /> : null;
}

export function Notice({ message, error = false, retry }: { message: string; error?: boolean; retry?: () => void }) {
  const { t } = useRana();
  return <View accessibilityRole={error ? 'alert' : undefined} style={[styles.notice, error && styles.errorNotice]}>
    <Label style={[styles.noticeText, error && { color: colors.red }]}>{message}</Label>
    {!!retry && <TextButton title={t('retry')} onPress={retry} />}
  </View>;
}

export function Result({ busy, error, reload, empty, children }: {
  busy: boolean; error: string; reload: () => void; empty?: string; children?: ReactNode;
}) {
  if (busy) return <ActivityIndicator size="large" color={colors.gold} style={styles.spinner} />;
  if (error) return <Notice message={error} error retry={reload} />;
  if (empty) return <Notice message={empty} />;
  return <>{children}</>;
}

export function Section({ title, action, children }: { title: string; action?: () => void; children: ReactNode }) {
  const { t } = useRana();
  return <View style={styles.section}>
    <RowView style={styles.sectionTitle}>
      <Display style={styles.sectionLabel}>{title}</Display>
      {!!action && <TextButton title={t('see more')} onPress={action} />}
    </RowView>
    {children}
  </View>;
}

export function MenuItem({ title, detail, icon, glyph, onPress }: {
  title: string; detail?: string; icon?: ImageSource | number; glyph?: Parameters<typeof Icon>[0]['name']; onPress: () => void;
}) {
  const { rtl } = useRana();
  return <Pressable accessibilityRole="button" accessibilityLabel={title} onPress={onPress}>
    <RowView style={styles.menuItem}>
      {glyph ? <View style={styles.menuGlyph}><Icon name={glyph} size={17} color={colors.gold} /></View> :
        !!icon && <Image source={icon} contentFit="contain" style={styles.menuIcon} />}
      <View style={styles.flex}><Label weight="medium">{title}</Label>{!!detail && <Label style={styles.muted}>{detail}</Label>}</View>
      <Icon name={rtl ? 'chevron-back' : 'chevron-forward'} size={18} color={colors.subtle} />
    </RowView>
  </Pressable>;
}

export function Choice({ label, active, onPress }: { label: string; active: boolean; onPress: () => void }) {
  return <Pressable accessibilityRole="radio" accessibilityLabel={label} aria-checked={active} onPress={onPress}>
    <RowView style={[styles.choice, active && styles.choiceActive]}>
      <Icon color={active ? colors.gold : colors.subtle} name={active ? 'radio-button-on' : 'radio-button-off'} size={20} />
      <Label style={styles.flex}>{label}</Label>
    </RowView>
  </Pressable>;
}

export function ResponsiveWidth() {
  const { width } = useWindowDimensions();
  return Math.min(width, 600);
}

export const styles = StyleSheet.create({
  page: { flex: 1, backgroundColor: colors.background },
  grow: { flexGrow: 1 },
  body: { paddingHorizontal: 20, paddingTop: 14, paddingBottom: 28, gap: 14 },
  flex: { flex: 1 },
  label: { fontSize: 14, color: colors.black, lineHeight: 22 },
  display: { fontSize: 27, lineHeight: 37 },
  muted: { color: colors.muted, fontSize: 12 },
  row: { flexDirection: 'row', alignItems: 'center', gap: 10 },
  iconButton: { width: 46, height: 46, alignItems: 'center', justifyContent: 'center', borderRadius: 24 },
  iconPressed: { backgroundColor: colors.paper },
  button: { minHeight: 53, backgroundColor: colors.espresso, borderRadius: 14, borderWidth: 1, borderColor: colors.espresso, alignItems: 'center', justifyContent: 'center', padding: 10 },
  outline: { backgroundColor: colors.white, borderColor: colors.line },
  faded: { opacity: 0.58 },
  buttonText: { color: colors.white, textAlign: 'center', fontSize: 14 },
  outlineText: { color: colors.black },
  link: { minHeight: 36, paddingHorizontal: 6, justifyContent: 'center' },
  field: { gap: 5 },
  inputBox: { borderWidth: 1, borderColor: colors.border, backgroundColor: colors.white, borderRadius: 13, minHeight: 50 },
  input: { color: colors.black, flex: 1, minHeight: 46, paddingHorizontal: 12, paddingVertical: 9, fontSize: 14 },
  multiline: { minHeight: 105, textAlignVertical: 'top' },
  heading: { alignItems: 'center', gap: 7, paddingVertical: 7 },
  headingLogo: { width: 70, height: 70 },
  title: { fontSize: 28, lineHeight: 38, textAlign: 'center' },
  subtitle: { color: colors.muted, fontSize: 13, lineHeight: 22, textAlign: 'center' },
  top: { minHeight: 60, paddingHorizontal: 10, borderBottomColor: colors.border, borderBottomWidth: StyleSheet.hairlineWidth, backgroundColor: colors.white },
  topTitle: { flex: 1, textAlign: 'center', fontSize: 23, lineHeight: 34 },
  topSide: { minWidth: 46, alignItems: 'center' },
  notice: { padding: 18, marginVertical: 10, borderRadius: 8, alignItems: 'center', backgroundColor: colors.background },
  errorNotice: { backgroundColor: '#FFF5F3' },
  noticeText: { textAlign: 'center', color: colors.muted },
  spinner: { margin: 24 },
  section: { gap: 7 },
  sectionTitle: { justifyContent: 'space-between' },
  sectionLabel: { fontSize: 22, lineHeight: 34, flexShrink: 1 },
  menuItem: { borderBottomWidth: StyleSheet.hairlineWidth, borderBottomColor: colors.border, minHeight: 56, paddingHorizontal: 6 },
  menuIcon: { width: 24, height: 24 },
  menuGlyph: { width: 34, height: 34, borderRadius: 11, backgroundColor: colors.paper, alignItems: 'center', justifyContent: 'center' },
  choice: { padding: 13, borderWidth: 1, borderColor: colors.border, borderRadius: 13, backgroundColor: colors.white },
  choiceActive: { borderColor: colors.gold, backgroundColor: colors.paper },
  panel: { padding: 15, borderWidth: 1, borderColor: colors.border, borderRadius: 16, gap: 8, backgroundColor: colors.white },
  strong: { fontSize: 16 },
  divider: { flex: 1, height: 1, backgroundColor: colors.border },
});
