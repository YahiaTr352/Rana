import { useCallback, useState } from 'react';
import { Linking, Modal, Platform, Pressable, RefreshControl, ScrollView, StyleSheet, View, useWindowDimensions } from 'react-native';
import * as ImagePicker from 'expo-image-picker';
import { Image } from 'expo-image';
import { router, useLocalSearchParams } from 'expo-router';
import { SafeAreaView } from 'react-native-safe-area-context';
import Animated, { useAnimatedStyle, useReducedMotion, useSharedValue, withTiming } from 'react-native-reanimated';
import { BrandMark, Reveal } from '../components/editorial';
import { ShimmerBlock, ShimmerGroup } from '../components/shimmer';
import { art, Button, Choice, colors, directionStyle, Display, Field, Icon, IconButton, Label, MenuItem, Notice, Page, PaginationStatus, Photo, Result, RowView, styles, TextButton, Top } from '../components/ui';
import { ShopFeedback, useShopFeedback } from '../components/shop-feedback';
import { backendUrl, htmlText, item, key, type Language, record, type Row, rows, str } from '../lib/api';
import { useScrollPages } from '../lib/pagination';
import { useAction, useQuery } from '../lib/query';
import { useRana } from '../lib/state';
import { RequireAccount } from './auth';
import { AddressInfo } from './checkout';

const settings = [
  { label: 'language', icon: art.setting, route: '/language' },
  { label: 'currency', icon: art.currency, route: '/currency' },
  { label: 'notifications', icon: art.notification, route: '/notifications' },
  { label: 'faq', icon: art.faq, route: '/faq' },
  { label: 'support', icon: art.support, route: '/support' },
] as const;
const accountLinks = [
  { label: 'addresses', icon: 'location-outline', route: '/addresses' },
  { label: 'orders', icon: 'receipt-outline', route: '/orders' },
  { label: 'favorite', icon: 'heart-outline', route: '/favorites' },
  { label: 'notifications', icon: 'notifications-outline', route: '/notifications' },
  { label: 'cart', icon: 'bag-handle-outline', route: '/cart' },
  { label: 'returned_orders', icon: 'return-down-back-outline', route: '/returns' },
] as const;

const drawerLanguages: [Language, string][] = [['de', 'Deutsch'], ['ar', 'العربية'], ['en', 'English']];
type AccountDialogKind = 'language' | 'currency' | 'logout';

export function ShopMenu({ close, home, hidden = false, standalone = false }: {
  close: () => void; home: () => void; hidden?: boolean; standalone?: boolean;
}) {
  const { t, rtl, session } = useRana();
  const avatar = session?.user.avatar_original ?? session?.user.avatar;
  const show = useShopFeedback();
  const [dialog, setDialog] = useState<AccountDialogKind>();

  const open = (route: '/products' | '/brands' | '/notifications' | '/coupons' | '/support' | '/faq' | '/app-updates', accountOnly = false) => {
    if (accountOnly && !session) {
      show(t('login_required'));
      return;
    }
    close();
    router.push(route);
  };
  const preference = (kind: 'language' | 'currency') => {
    close();
    setDialog(kind);
  };
  const goToLogin = () => {
    close();
    router.replace('/login');
  };
  const menuRow = (label: string, icon: Parameters<typeof Icon>[0]['name'], onPress: () => void) =>
    <Pressable accessibilityRole="button" accessibilityLabel={label} onPress={onPress}
      style={({ pressed }) => pressed && drawer.pressed}>
      <RowView style={drawer.item}>
        <View style={drawer.icon}><Icon name={icon} size={17} color={colors.gold} /></View>
        <Label weight="medium" style={drawer.title}>{label}</Label>
        <Icon name={rtl ? 'chevron-back' : 'chevron-forward'} size={15} color={colors.subtle} />
      </RowView>
    </Pressable>;
  return <SafeAreaView style={[styles.page, directionStyle(rtl ? 'rtl' : 'ltr')]}>
    {standalone && <Top title={t('menu')} />}
    <ScrollView contentContainerStyle={drawer.body} keyboardShouldPersistTaps="handled" aria-hidden={hidden}
      importantForAccessibility={hidden ? 'no-hide-descendants' : 'auto'}>
      <View style={drawer.header}>
        <RowView style={drawer.top}>
          <BrandMark light />
          {!standalone && <IconButton name="close-outline" label={t('close')} color={colors.white} onPress={close} />}
        </RowView>
        <RowView>
          {avatar ? <Photo value={avatar} fallback={art.person} style={drawer.avatar} /> :
            <View style={drawer.avatar}><Icon name="person-outline" size={21} color={colors.espresso} /></View>}
          <View style={styles.flex}>
            <Label weight="bold" style={drawer.identity} numberOfLines={1}>{str(session?.user.name, t('guest_user'))}</Label>
            {!!session && <Label style={drawer.identityEmail} numberOfLines={1}>{str(session.user.email)}</Label>}
          </View>
        </RowView>
      </View>
      <View style={drawer.group}>
        <Label weight="bold" style={drawer.groupLabel}>{t('menu_browse')}</Label>
        {menuRow(t('Home'), 'home-outline', home)}
        {menuRow(t('all_products'), 'grid-outline', () => open('/products'))}
        {menuRow(t('brands'), 'pricetags-outline', () => open('/brands'))}
        {menuRow(t('all_coupons'), 'ticket-outline', () => open('/coupons', true))}
      </View>
      <View style={drawer.group}>
        <Label weight="bold" style={drawer.groupLabel}>{t('settings')}</Label>
        {menuRow(t('notifications'), 'notifications-outline', () => open('/notifications'))}
        {menuRow(t('language'), 'language-outline', () => preference('language'))}
        {menuRow(t('currency'), 'cash-outline', () => preference('currency'))}
        {menuRow(t('app_updates'), 'cloud-download-outline', () => open('/app-updates'))}
      </View>
      <View style={drawer.group}>
        <Label weight="bold" style={drawer.groupLabel}>{t('menu_help')}</Label>
        {menuRow(t('support'), 'chatbubble-outline', () => open('/support', true))}
        {menuRow(t('common_question'), 'help-circle-outline', () => open('/faq', true))}
      </View>
      <Button title={t(session ? 'Logout' : 'Login')} outline={!!session} onPress={session ? () => setDialog('logout') : goToLogin} />
    </ScrollView>
    {dialog && <AccountDialog kind={dialog} dismiss={() => setDialog(undefined)} onPreference={home} onLogout={goToLogin} />}
  </SafeAreaView>;
}

function AccountDialog({ kind, dismiss, onPreference, onLogout }: {
  kind: AccountDialogKind; dismiss: () => void; onPreference?: () => void; onLogout: () => void;
}) {
  const { t, rtl, language, setLanguage, setSession, currency, currencies, setCurrency, call } = useRana();
  const action = useAction();
  const loadCurrencies = useCallback(async (signal: AbortSignal) =>
    kind === 'currency' && !currencies.length ? rows(await call('currencies', { signal })) : currencies, [call, currencies, kind]);
  const currencyQuery = useQuery(loadCurrencies, currencies);
  const choose = (save: Promise<void>) => {
    dismiss();
    void save.then(onPreference);
  };
  const confirmLogout = () => void action.run(async () => {
    await call('auth/logout');
    await setSession(null);
    dismiss();
    onLogout();
  });
  const option = (label: string, active: boolean, onPress: () => void) =>
    <Pressable accessibilityRole="radio" accessibilityLabel={label} aria-checked={active} key={label} onPress={onPress}>
      <RowView style={drawer.option}>
        {active && <Icon name="checkmark" size={15} color={colors.gold} />}
        <Label style={[drawer.optionText, active && { color: colors.gold }]}>{label}</Label>
      </RowView>
    </Pressable>;
  return <Modal transparent animationType="fade" onRequestClose={dismiss}>
      <View style={[drawer.overlay, directionStyle(rtl ? 'rtl' : 'ltr')]}>
        <View accessibilityViewIsModal style={drawer.dialog}>
          <View style={drawer.close}><IconButton name="close" label={t('close')} onPress={dismiss} /></View>
          <Label style={drawer.dialogTitle} weight="bold">{t('drawer_' + kind)}</Label>
          <Label style={drawer.description}>{t('drawer_' + kind + '_description')}</Label>
          {kind === 'language' && drawerLanguages.map(([code, label]) =>
            option(label, language === code, () => choose(setLanguage(code))))}
          {kind === 'currency' && <ScrollView style={drawer.options} keyboardShouldPersistTaps="handled">
            <Result {...currencyQuery} empty={!currencies.length && !currencyQuery.data.length ? t('empty_list') : undefined}>
              {(currencies.length ? currencies : currencyQuery.data).map(entry => {
                const code = str(entry.code);
                return option(str(entry.symbol, code) + ' (' + str(entry.name) + ')', currency.code === code, () => choose(setCurrency(code)));
              })}
            </Result>
          </ScrollView>}
          {kind === 'logout' && <>
            {!!action.error && <Notice message={action.error} error />}
            <RowView>
              <Button title={t('cancel')} outline style={styles.flex} onPress={dismiss} />
              <Button title={t('confirm')} loading={action.busy} style={styles.flex} onPress={confirmLogout} />
            </RowView>
          </>}
        </View>
      </View>
    </Modal>;
}

export function Menu() {
  return <ShopFeedback>
    <ShopMenu standalone home={() => router.replace('/home')} close={() => undefined} />
  </ShopFeedback>;
}

const drawer = StyleSheet.create({
  body: { padding: 12, paddingTop: 5, paddingBottom: 24, gap: 12 },
  header: { paddingHorizontal: 13, paddingBottom: 13, paddingTop: 4, gap: 7, borderRadius: 20, backgroundColor: colors.espresso },
  top: { justifyContent: 'space-between' },
  avatar: { height: 44, width: 44, borderRadius: 22, backgroundColor: colors.rose, alignItems: 'center', justifyContent: 'center' },
  identity: { color: colors.white, fontSize: 15 },
  identityEmail: { color: '#EBDACC', fontSize: 11 },
  title: { flex: 1, fontSize: 13, lineHeight: 21 },
  icon: { width: 32, height: 32, borderRadius: 11, backgroundColor: colors.paper, alignItems: 'center', justifyContent: 'center' },
  item: { minHeight: 46, paddingHorizontal: 8, gap: 9 },
  pressed: { opacity: 0.65 },
  group: { paddingVertical: 5, borderRadius: 16, borderWidth: StyleSheet.hairlineWidth, borderColor: colors.border, backgroundColor: colors.white },
  groupLabel: { paddingHorizontal: 9, paddingTop: 3, fontSize: 11, color: colors.gold },
  overlay: { flex: 1, justifyContent: 'center', alignItems: 'center', backgroundColor: '#00000045', padding: 40 },
  dialog: { width: '100%', maxWidth: 350, paddingHorizontal: 15, paddingBottom: 20, gap: 8, backgroundColor: colors.white, borderRadius: 19 },
  close: { alignSelf: 'flex-end' },
  dialogTitle: { fontSize: 22, lineHeight: 30, textAlign: 'center' },
  description: { fontSize: 17, color: colors.muted, textAlign: 'center', marginBottom: 4 },
  options: { maxHeight: 260 },
  option: { minHeight: 36, paddingHorizontal: 10 },
  optionText: { fontSize: 15 },
});

export function Profile() {
  const { t, session, call, revision } = useRana();
  const [dialog, setDialog] = useState<AccountDialogKind>();
  const load = useCallback(async (signal: AbortSignal) => session ? item(await call('profile/counters', { signal })) : {}, [call, session]);
  const counters = useQuery(load, {}, revision);
  const edit = () => router.push('/edit-profile');
  return <ScrollView style={styles.page} contentContainerStyle={account.profileBody}>
    <Reveal>
      <View style={account.profileHeader}>
        <Image source={art.editorialDetail} contentFit="cover" style={account.profileBanner} />
        <RowView style={account.profileIdentity}>
          <Photo value={session?.user.avatar_original ?? session?.user.avatar} fallback={art.person} style={account.headerAvatar} />
          <View style={styles.flex}>
            <Display style={account.identityName}>{str(session?.user.name, t('Profile'))}</Display>
            {!!session && <Label style={account.profileEmail} numberOfLines={1}>{str(session.user.email)}</Label>}
          </View>
          {!!session && <IconButton name="create-outline" color={colors.champagne} label={t('edit_profile')} onPress={edit} />}
        </RowView>
      </View>
    </Reveal>
    {session ? <>
      <RowView style={account.counters}>
        {[
          { key: 'cart_item_count', title: 'cart' },
          { key: 'wishlist_item_count', title: 'favorite' },
          { key: 'order_count', title: 'orders' },
        ].map(({ key, title }) => <View key={key} style={account.counter}>
          <Display style={account.count} accessibilityRole="text">{counters.busy ? '–' : str(counters.data[key], '0')}</Display>
          <Label style={account.center}>{t(title)}</Label>
        </View>)}
      </RowView>
      <View style={account.profileDivider} />
      <Reveal delay={70}>
        <View style={[account.profileCard, account.profileLinks]}>
          <Display style={account.groupTitle}>{t('account_activity')}</Display>
          {accountLinks.map(entry => <MenuItem key={entry.label} title={t(entry.label)} glyph={entry.icon}
            onPress={() => router.navigate(entry.route)} />)}
        </View>
      </Reveal>
      <View style={account.profileCard}>
        <Display style={account.groupTitle}>{t('settings')}</Display>
        <MenuItem title={t('language')} glyph="language-outline" onPress={() => setDialog('language')} />
        <MenuItem title={t('currency')} glyph="cash-outline" onPress={() => setDialog('currency')} />
        <MenuItem title={t('app_updates')} glyph="cloud-download-outline" onPress={() => router.push('/app-updates')} />
        <MenuItem title={t('Logout')} glyph="log-out-outline" onPress={() => setDialog('logout')} />
        <MenuItem title={t('delete_account')} glyph="trash-outline" onPress={() => router.push('/delete-account')} />
      </View>
      {dialog && <AccountDialog kind={dialog} dismiss={() => setDialog(undefined)} onLogout={() => router.replace('/login')} />}
    </> : <RowView style={styles.body}>
      <Button title={t('Login')} style={styles.flex} onPress={() => router.push('/login')} />
      <Button title={t('Sign Up')} style={styles.flex} outline onPress={() => router.push('/sign-up')} />
    </RowView>}
  </ScrollView>;
}

export function Settings() {
  const { t, session } = useRana();
  return <Page title={t('settings')}>
    {settings.map(entry => <MenuItem key={entry.label} title={t(entry.label)} icon={entry.icon} onPress={() => router.push(entry.route)} />)}
    <MenuItem title={t('app_updates')} icon={art.setting} onPress={() => router.push('/app-updates')} />
    <MenuItem title={t('terms')} onPress={() => router.push({ pathname: '/policy/[type]', params: { type: 'terms' } })} />
    <MenuItem title={t('privacy')} onPress={() => router.push({ pathname: '/policy/[type]', params: { type: 'privacy' } })} />
    {session && <MenuItem title={t('delete_account')} onPress={() => router.push('/delete-account')} />}
  </Page>;
}

export function LanguageSettings() {
  const { t, language, setLanguage } = useRana();
  const languages: [Language, string][] = [['ar', 'العربية'], ['en', 'English'], ['de', 'Deutsch']];
  return <Page title={t('language')}>
    {languages.map(([code, label]) => <Choice key={code} label={label} active={language === code} onPress={() => { void setLanguage(code); }} />)}
  </Page>;
}

export function Currencies() {
  const { t, currency, currencies, setCurrency, call } = useRana();
  const load = useCallback(async (signal: AbortSignal) => rows(await call('currencies', { signal })), [call]);
  const query = useQuery(load, currencies);
  return <Page title={t('currency')}>
    <Result {...query} empty={!query.data.length ? t('empty_list') : undefined}>
      {query.data.map(entry => <Choice key={str(entry.code)} label={str(entry.name) + ' (' + str(entry.symbol ?? entry.code) + ')'}
        active={currency.code === entry.code} onPress={() => { void setCurrency(str(entry.code)); }} />)}
    </Result>
  </Page>;
}

export function Policy() {
  const { type } = useLocalSearchParams<{ type: string }>();
  const { t } = useRana();
  const policy = type === 'terms' ? 'terms' : 'privacy-policy';
  const action = useAction();
  return <Page title={t(type === 'terms' ? 'terms' : 'privacy')}>
    <Button title={t('open_policy')} onPress={() => void action.run(async () => {
      await Linking.openURL(new URL('/' + policy, backendUrl).href);
    })} />
    {!!action.error && <Notice message={action.error} error />}
  </Page>;
}

async function pickProfilePhoto(camera = false) {
  const options: ImagePicker.ImagePickerOptions = { mediaTypes: ['images'], allowsEditing: true, aspect: [1, 1], base64: true, quality: 0.58 };
  if (camera) {
    const permission = await ImagePicker.requestCameraPermissionsAsync();
    if (!permission.granted) throw Error('camera_permission');
    return ImagePicker.launchCameraAsync(options);
  }
  return ImagePicker.launchImageLibraryAsync(options);
}

function EditProfileContent() {
  const { t, session, updateUser, call } = useRana();
  const user = session?.user ?? {};
  const [first, setFirst] = useState(str(user.first_name) || str(user.name).split(' ')[0]);
  const [last, setLast] = useState(str(user.last_name) || str(user.name).split(' ').slice(1).join(' '));
  const [phone, setPhone] = useState(str(user.phone));
  const [countryCode, setCountryCode] = useState(str(user.country_code));
  const [password, setPassword] = useState('');
  const [notice, setNotice] = useState('');
  const action = useAction();
  const upload = (camera: boolean) => void action.run(async () => {
    const file = await pickProfilePhoto(camera);
    if (file.canceled || !file.assets[0]?.base64) return;
    const picture = file.assets[0];
    const extension = picture.mimeType === 'image/png' ? 'png' : picture.mimeType === 'image/webp' ? 'webp' : 'jpg';
    const response = item(await call('profile/update-image', { body: {
      user_id: user.id, filename: 'expo-' + str(user.id) + '-' + Date.now() + '.' + extension, image: picture.base64,
    } }));
    if (response.path) await updateUser({ avatar_original: response.path });
    setNotice(t('profile_updated'));
  });
  const save = () => void action.run(async () => {
    if (!first.trim() || !last.trim()) throw Error('required_fields');
    if (password && password.length < 6) throw Error('password_length');
    const data = { first_name: first.trim(), last_name: last.trim(), phone: phone.trim(), country_code: countryCode.trim() };
    await call('profile/update', { body: { ...data, ...(password && { password }) } });
    await updateUser({ ...data, name: data.first_name + ' ' + data.last_name });
    setPassword('');
    setNotice(t('profile_updated'));
  });
  return <Page title={t('edit_profile')}>
    <View style={account.profileHero}>
      <Photo value={user.avatar_original} fallback={art.person} style={account.profileAvatar} />
      <RowView>
        <TextButton title={t('select_photo')} disabled={action.busy} onPress={() => upload(false)} />
        {Platform.OS !== 'web' && <TextButton title={t('take_photo')} disabled={action.busy} onPress={() => upload(true)} />}
      </RowView>
    </View>
    <Field label={t('First Name')} value={first} onChangeText={setFirst} autoCapitalize="words" />
    <Field label={t('Last Name')} value={last} onChangeText={setLast} autoCapitalize="words" />
    <Label>{str(user.email)}</Label>
    <Field label={t('country_code')} value={countryCode} onChangeText={setCountryCode} keyboardType="phone-pad" />
    <Field label={t('phone')} value={phone} onChangeText={setPhone} keyboardType="phone-pad" />
    <Field label={t('new_password_optional')} value={password} onChangeText={setPassword} secret />
    {!!notice && <Notice message={notice} />}
    {!!action.error && <Notice message={action.error} error />}
    <Button title={t('save')} loading={action.busy} onPress={save} />
  </Page>;
}

export function EditProfile() {
  return <RequireAccount><EditProfileContent /></RequireAccount>;
}

function DeleteAccountContent() {
  const { t, call, setSession } = useRana();
  const [password, setPassword] = useState('');
  const [confirm, setConfirm] = useState(false);
  const action = useAction();
  const submit = () => void action.run(async () => {
    if (!password || !confirm) throw Error('required_fields');
    await call('auth/delete-account', { body: { password } });
    await setSession(null);
    router.replace('/login');
  });
  return <Page title={t('delete_account')}>
    <Notice message={t('confirm_delete')} />
    <Field label={t('Password')} value={password} onChangeText={setPassword} secret />
    <Choice label={t('confirm_delete_account')} active={confirm} onPress={() => setConfirm(!confirm)} />
    {!!action.error && <Notice message={action.error} error />}
    <Button title={t('delete_account')} disabled={!confirm} loading={action.busy} onPress={submit} />
  </Page>;
}

export function DeleteAccount() {
  return <RequireAccount><DeleteAccountContent /></RequireAccount>;
}

function FavoriteCard({ product, wide, busy, remove }: {
  product: Row; wide: boolean; busy: boolean; remove: (id: unknown) => void;
}) {
  const { t, rtl, currencyText } = useRana();
  const reduceMotion = useReducedMotion();
  const photoScale = useSharedValue(1);
  const photoMotion = useAnimatedStyle(() => ({ transform: [{ scale: photoScale.get() }] }));
  const title = str(product.name, t('product'));
  const category = str(product.category);
  const rating = Number(product.rate ?? product.rating);
  const price = currencyText(product.base_price);

  return <View style={[favorites.card, wide && favorites.wideCard, directionStyle(rtl ? 'rtl' : 'ltr')]}>
    <Pressable accessibilityRole="button" accessibilityLabel={title} accessibilityHint={price} style={styles.flex}
      onPressIn={() => { if (!reduceMotion) photoScale.set(withTiming(1.055, { duration: 210 })); }}
      onPressOut={() => { if (!reduceMotion) photoScale.set(withTiming(1, { duration: 235 })); }}
      onPress={() => router.push({ pathname: '/product/[id]', params: { id: str(product.id) } })}>
      <View style={favorites.photoFrame}>
        <Animated.View style={[StyleSheet.absoluteFill, photoMotion]}>
          <Photo value={product.thumbnail_image} style={favorites.photo} catalogMedia />
        </Animated.View>
        {Number.isFinite(rating) && rating > 0 && <RowView style={favorites.rating}>
          <Icon name="star" color={colors.gold} size={11} />
          <Label weight="bold" style={favorites.ratingText}>{rating.toFixed(1)}</Label>
        </RowView>}
      </View>
      <View style={favorites.details}>
        {!!category && <Label numberOfLines={1} style={favorites.category}>{category}</Label>}
        <Label weight="bold" numberOfLines={2} style={favorites.name}>{title}</Label>
      </View>
      <RowView style={favorites.footer}>
        <Label weight="bold" style={favorites.price}>{price}</Label>
        <View style={favorites.arrow}>
          <Icon name={rtl ? 'arrow-back-outline' : 'arrow-forward-outline'} color={colors.espresso} size={15} />
        </View>
      </RowView>
    </Pressable>
    <Pressable accessibilityRole="button" accessibilityLabel={t('remove') + ' ' + title}
      accessibilityState={{ disabled: busy }} disabled={busy} onPress={() => remove(product.id)}
      style={({ pressed }) => [favorites.remove, pressed && favorites.removePressed]}>
      <Icon name="heart" color={colors.rose} size={18} />
    </Pressable>
  </View>;
}

function FavoritesContent() {
  const { t, rtl, language, call, changed, revision } = useRana();
  const { width } = useWindowDimensions();
  const wide = width >= 720;
  const request = useCallback((page: number, signal: AbortSignal) => call('wishlists', { signal, query: { page } }), [call]);
  const query = useScrollPages(request, revision);
  const action = useAction();
  const remove = (id: unknown) => void action.run(async () => {
    await call('wishlists-remove-product', { query: { product_id: str(id) } });
    changed();
  });
  const total = new Intl.NumberFormat(language).format(Number(query.meta.total ?? query.items.length));
  return <ScrollView contentContainerStyle={[styles.body, favorites.body]} {...query.scrollEvents} scrollEventThrottle={16}
    refreshControl={<RefreshControl refreshing={query.busy && !!query.items.length} onRefresh={query.reload} tintColor={colors.gold} />}>
    <RowView style={favorites.heading}>
      <Display style={favorites.title}>{t('favorite')}</Display>
      {!query.busy && !query.error && <View style={[favorites.count, directionStyle(rtl ? 'rtl' : 'ltr')]} accessible
        aria-label={t('saved_items') + ' ' + total}>
        <Icon name="heart-outline" color={colors.espresso} size={14} />
        <Label weight="bold" style={favorites.countText}>{total}</Label>
      </View>}
    </RowView>
    {!!action.error && <Notice message={action.error} error />}
    {query.busy ? <ShimmerGroup style={[favorites.grid, directionStyle(rtl ? 'rtl' : 'ltr')]}>
      {Array.from({ length: wide ? 6 : 4 }, (_, index) => <View key={index} style={[favorites.card, wide && favorites.wideCard]}>
        <ShimmerBlock style={favorites.photoFrame} />
        <View style={favorites.details}>
          <ShimmerBlock style={favorites.skeletonCategory} />
          <ShimmerBlock style={favorites.skeletonName} />
        </View>
        <RowView style={favorites.footer}>
          <ShimmerBlock style={favorites.skeletonPrice} />
          <ShimmerBlock style={favorites.skeletonArrow} />
        </RowView>
      </View>)}
    </ShimmerGroup> : <Result {...query}>
      {!query.items.length && <View style={account.empty}>
        <View style={favorites.emptyIcon}><Icon name="heart-outline" color={colors.espresso} size={27} /></View>
        <Label style={account.center}>{t('no_favorites')}</Label>
        <Button title={t('shop_collections')} onPress={() => router.navigate('/discover')} />
      </View>}
      {!!query.items.length && <RowView style={favorites.grid}>
        {query.items.map(entry => {
          const product = record(entry.product ?? entry);
          return <FavoriteCard key={str(entry.id ?? product.id)} product={product} wide={wide} busy={action.busy} remove={remove} />;
        })}
      </RowView>}
    </Result>}
    <PaginationStatus {...query.next} />
  </ScrollView>;
}

export function Favorites() {
  return <View style={styles.page}><RequireAccount><FavoritesContent /></RequireAccount></View>;
}

function AddressesContent() {
  const { t, call, revision, changed } = useRana();
  const [deleting, setDeleting] = useState('');
  const action = useAction();
  const load = useCallback(async (signal: AbortSignal) => rows(await call('user/shipping/address', { signal })), [call]);
  const query = useQuery(load, [], revision);
  const setDefault = (address: Row) => void action.run(async () => {
    await call('user/shipping/make_default', { body: { id: address.id } });
    changed();
  });
  const remove = () => void action.run(async () => {
    await call('user/shipping/delete/' + key(deleting));
    setDeleting('');
    changed();
  });
  return <Page title={t('addresses')} refreshing={query.busy} reload={query.reload}>
    {!!action.error && <Notice message={action.error} error />}
    <Result {...query} empty={!query.data.length ? t('no_addresses') : undefined}>
      {query.data.map(address => <View style={styles.panel} key={str(address.id)}>
        <AddressInfo address={address} />
        <RowView style={{ justifyContent: 'space-between' }}>
          {Number(address.set_default) === 1 ? <Label style={{ color: colors.gold }}>{t('default_address')}</Label> :
            <TextButton title={t('make_default')} onPress={() => setDefault(address)} />}
          <RowView>
            <IconButton name="create-outline" label={t('edit')} onPress={() => router.push({ pathname: '/address/[id]', params: { id: str(address.id) } })} />
            <IconButton name="trash-outline" color={colors.red} label={t('remove')} onPress={() => setDeleting(str(address.id))} />
          </RowView>
        </RowView>
      </View>)}
    </Result>
    <Button title={t('add_address')} onPress={() => router.push('/address/new')} />
    <Modal transparent visible={!!deleting} onRequestClose={() => setDeleting('')}>
      <View style={account.overlay}><View style={account.dialog}>
        <Label>{t('remove_address')}</Label>
        {!!action.error && <Notice message={action.error} error />}
        <Button title={t('remove')} onPress={remove} loading={action.busy} />
        <Button title={t('cancel')} outline onPress={() => setDeleting('')} />
      </View></View>
    </Modal>
  </Page>;
}

export function Addresses() {
  return <RequireAccount><AddressesContent /></RequireAccount>;
}

function SelectField({ label, choices, value, onChange, busy }: {
  label: string; choices: Row[]; value: string; onChange: (entry: Row) => void; busy?: boolean;
}) {
  const { t } = useRana();
  const [open, setOpen] = useState(false);
  const [search, setSearch] = useState('');
  const selected = choices.find(entry => str(entry.id) === value);
  return <>
    <MenuItem title={label} detail={selected ? str(selected.name) : undefined} onPress={() => { setSearch(''); setOpen(true); }} />
    <Modal transparent visible={open} animationType="slide" onRequestClose={() => setOpen(false)}>
      <View style={account.overlay}><View style={account.dialog}>
        <RowView>
          <Label style={styles.flex} weight="bold">{label}</Label>
          <IconButton name="close-outline" label={t('close')} onPress={() => setOpen(false)} />
        </RowView>
        <Field label={t('Search')} value={search} onChangeText={setSearch} />
        <ScrollView keyboardShouldPersistTaps="handled" style={{ maxHeight: 340 }}>
          {choices.filter(entry => str(entry.name).toLocaleLowerCase().includes(search.toLocaleLowerCase())).map(entry =>
            <MenuItem key={str(entry.id)} title={str(entry.name)} onPress={() => { onChange(entry); setOpen(false); }} />)}
          {!choices.length && <Label>{t(busy ? 'loading' : 'empty_list')}</Label>}
        </ScrollView>
      </View></View>
    </Modal>
  </>;
}

const addressFields = [
  ['address', 'additional_address'], ['street', 'street'], ['building', 'building_number'],
  ['postal_code', 'postal_code'], ['floor', 'floor'], ['apartment_number', 'apartment'],
  ['country_code', 'country_code'], ['phone', 'phone'],
] as const;

function AddressForm({ existing, editing }: { existing: Row; editing: boolean }) {
  const { t, call, changed, session } = useRana();
  const [country, setCountry] = useState(str(existing.country_id));
  const [state, setState] = useState(str(existing.state_id));
  const [city, setCity] = useState(str(existing.city_id));
  const [fields, setFields] = useState<Record<string, string>>(() => Object.fromEntries(addressFields.map(([key]) => [key, str(existing[key])])));
  const loadCountries = useCallback(async (signal: AbortSignal) => rows(await call('countries', { signal })), [call]);
  const loadStates = useCallback(async (signal: AbortSignal) => country ? rows(await call('states-by-country/' + key(country), { signal })) : [], [call, country]);
  const loadCities = useCallback(async (signal: AbortSignal) => state ? rows(await call('cities-by-state/' + key(state), { signal })) : [], [call, state]);
  const countries = useQuery(loadCountries, []);
  const states = useQuery(loadStates, []);
  const cities = useQuery(loadCities, []);
  const act = useAction();
  const save = () => void act.run(async () => {
    if (!country || !state || !city || !fields.street?.trim() || !fields.postal_code?.trim() || !fields.building?.trim() || !fields.phone?.trim()) throw Error('required_fields');
    const trimmed = Object.fromEntries(Object.entries(fields).map(([name, value]) => [name, value.trim()]));
    await call(editing ? 'user/shipping/update' : 'user/shipping/create', { body: {
      ...trimmed, address: trimmed.address || trimmed.street, floor: trimmed.floor || '1',
      country_id: Number(country), state_id: Number(state), city_id: Number(city),
      ...(editing && { id: existing.id, user_id: session?.user.id }),
    } });
    changed();
    if (router.canGoBack()) router.back();
    else router.replace('/addresses');
  });

  return <>
    <SelectField label={t('country')} choices={countries.data} value={country} busy={countries.busy} onChange={entry => {
      setCountry(str(entry.id)); setState(''); setCity('');
    }} />
    {!!country && <SelectField label={t('state')} choices={states.busy ? [] : states.data} value={state} busy={states.busy} onChange={entry => {
      setState(str(entry.id)); setCity('');
    }} />}
    {!!state && <SelectField label={t('city')} choices={cities.busy ? [] : cities.data} value={city} busy={cities.busy} onChange={entry => setCity(str(entry.id))} />}
    {[countries, states, cities].filter(query => query.error).map((query, index) => <Notice key={index} message={query.error} error retry={query.reload} />)}
    {addressFields.map(([key, label]) => <Field key={key} label={t(label)} value={fields[key]}
      keyboardType={key === 'phone' || key === 'country_code' ? 'phone-pad' : 'default'}
      onChangeText={value => setFields(previous => ({ ...previous, [key]: value }))} />)}
    {!!act.error && <Notice message={act.error} error />}
    <Button title={t('save')} loading={act.busy} onPress={save} />
  </>;
}

function AddressContent() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const { call, t } = useRana();
  const editing = id !== 'new';
  const load = useCallback(async (signal: AbortSignal) => {
    if (!editing) return {};
    let page = 1;
    while (!signal.aborted) {
      const listing = await call('user/shipping/address', { signal, query: { page } });
      const found = rows(listing).find(entry => str(entry.id) === id);
      if (found) return found;
      if (page >= (Number(record(listing.meta).last_page) || 1)) break;
      page += 1;
    }
    throw Error('no_addresses');
  }, [call, editing, id]);
  const query = useQuery(load, {});
  return <Page title={t(editing ? 'edit_address' : 'add_address')}><Result {...query}>
    <AddressForm key={id} existing={query.data} editing={editing} />
  </Result></Page>;
}

export function Address() {
  return <RequireAccount><AddressContent /></RequireAccount>;
}

function NotificationsContent() {
  const { call, t } = useRana();
  const load = useCallback(async (signal: AbortSignal) => rows(await call('firebase-notifications', { signal })), [call]);
  const query = useQuery(load, []);
  return <Page title={t('notifications')} refreshing={query.busy} reload={query.reload}>
    <Result {...query}>
      {!query.data.length && <NotificationEmpty />}
      {query.data.map((entry, index) => {
        const id = str(entry.item_type_id);
        const type = str(entry.item_type);
        const message = htmlText(entry.text ?? entry.body);
        const linked = Boolean(id && (type === 'product' || type === 'order'));
        const content = <RowView style={notifications.card}>
          <View style={notifications.icon}><Icon name={type === 'order' ? 'bag-check-outline' : type === 'product' ? 'pricetag-outline' : 'notifications-outline'}
            size={19} color={colors.gold} /></View>
          <View style={styles.flex}>
            <Label weight="bold">{str(entry.title, t('notifications'))}</Label>
            {!!message && <Label style={notifications.message}>{message}</Label>}
            {!!str(entry.created_at) && <Label style={notifications.time}>{str(entry.created_at)}</Label>}
          </View>
        </RowView>;
        const entryKey = str(entry.id, String(index));
        return linked ? <Pressable key={entryKey} accessibilityRole="button" style={({ pressed }) => pressed && drawer.pressed} onPress={() => {
          if (type === 'product') router.push({ pathname: '/product/[id]', params: { id } });
          else router.push({ pathname: '/order/[id]', params: { id } });
        }}>{content}</Pressable> : <View key={entryKey}>{content}</View>;
      })}
    </Result>
  </Page>;
}

export function Notifications() {
  const { session, t } = useRana();
  return session ? <NotificationsContent /> :
    <Page title={t('notifications')}><NotificationEmpty guest /></Page>;
}

function NotificationEmpty({ guest = false }: { guest?: boolean }) {
  const { t } = useRana();
  return <Reveal><View style={notifications.empty}>
    <View style={notifications.emptyIcon}><Icon name="notifications-outline" size={30} color={colors.espresso} /></View>
    <Display style={notifications.title}>{t(guest ? 'notifications_guest_title' : 'no_notifications')}</Display>
    <Label style={notifications.caption}>{t(guest ? 'notifications_guest_hint' : 'notifications_empty_hint')}</Label>
    {guest && <Button title={t('Login')} style={notifications.action} onPress={() => router.push('/login')} />}
  </View></Reveal>;
}

const notifications = StyleSheet.create({
  card: { alignItems: 'flex-start', backgroundColor: colors.white, borderWidth: 1, borderColor: colors.border, borderRadius: 17, padding: 13 },
  icon: { width: 38, height: 38, backgroundColor: colors.paper, alignItems: 'center', justifyContent: 'center', borderRadius: 13 },
  message: { fontSize: 13, color: colors.muted },
  time: { fontSize: 11, lineHeight: 18, marginTop: 4, color: colors.subtle },
  empty: { alignItems: 'center', backgroundColor: colors.white, borderColor: colors.border, borderWidth: 1, borderRadius: 23, padding: 20, paddingVertical: 28, gap: 9 },
  emptyIcon: { width: 68, height: 68, borderRadius: 34, alignItems: 'center', justifyContent: 'center', backgroundColor: colors.rose, marginBottom: 4 },
  title: { fontSize: 22, lineHeight: 32, textAlign: 'center' },
  caption: { color: colors.muted, textAlign: 'center', fontSize: 13, lineHeight: 21 },
  action: { alignSelf: 'stretch', marginTop: 7 },
});

export function FAQ() {
  const { call, t } = useRana();
  const [open, setOpen] = useState<number>();
  const load = useCallback(async (signal: AbortSignal) => rows(item(await call('get-faqs', { signal })).faqs), [call]);
  const query = useQuery(load, []);
  return <Page title={t('faq')} refreshing={query.busy} reload={query.reload}>
    <Result {...query} empty={!query.data.length ? t('empty_list') : undefined}>
      {query.data.map((entry, index) => <View key={str(entry.id, String(index))} style={styles.panel}>
        <MenuItem title={htmlText(entry.question ?? entry.title)} onPress={() => setOpen(open === index ? undefined : index)} />
        {open === index && <Label>{htmlText(entry.answer ?? entry.description)}</Label>}
      </View>)}
    </Result>
  </Page>;
}

function CouponsContent() {
  const { call, t } = useRana();
  const load = useCallback(async (signal: AbortSignal) => rows(await call('coupons', { signal })), [call]);
  const query = useQuery(load, []);
  return <Page title={t('coupons')} refreshing={query.busy} reload={query.reload}>
    <Result {...query} empty={!query.data.length ? t('no_coupons') : undefined}>
      {query.data.map((entry, index) => <View key={str(entry.id, String(index))} style={[styles.panel, account.coupon]}>
        <Label weight="bold" style={account.name}>{str(entry.code ?? entry.coupon_code)}</Label>
        <Label>{str(entry.discount)} {str(entry.discount_type) === 'percent' ? '%' : ''}</Label>
        <Label style={styles.muted}>{[str(entry.start_date), str(entry.end_date)].filter(Boolean).join(' – ')}</Label>
      </View>)}
    </Result>
  </Page>;
}

export function Coupons() {
  return <RequireAccount><CouponsContent /></RequireAccount>;
}

const account = StyleSheet.create({
  headerAvatar: { width: 52, height: 52, borderRadius: 26, backgroundColor: colors.paper },
  profileBody: { paddingTop: 10, paddingBottom: 25 },
  profileHeader: { marginHorizontal: 18, overflow: 'hidden', borderRadius: 21, backgroundColor: colors.espresso },
  profileBanner: { width: '100%', height: 104 },
  profileIdentity: { minHeight: 80, padding: 14 },
  identityName: { color: colors.white, fontSize: 23, lineHeight: 30 },
  profileEmail: { color: '#EBDACC', fontSize: 11 },
  profileHero: { alignItems: 'center', gap: 10, paddingVertical: 22 },
  profileAvatar: { width: 92, height: 92, borderRadius: 46, backgroundColor: colors.background },
  name: { fontSize: 19, lineHeight: 29 },
  counters: { paddingHorizontal: 18, marginTop: 12, gap: 7 },
  counter: { flex: 1, alignItems: 'center', borderWidth: 1, borderColor: colors.border, borderRadius: 14, backgroundColor: colors.white,
    paddingHorizontal: 5, paddingVertical: 9, gap: 2 },
  count: { fontSize: 24, lineHeight: 31, color: colors.gold, textAlign: 'center' },
  profileDivider: { backgroundColor: colors.border, height: 1, marginHorizontal: 18, marginVertical: 16 },
  profileCard: { marginHorizontal: 18, padding: 12, borderRadius: 18, backgroundColor: colors.white, borderWidth: 1, borderColor: colors.border },
  profileLinks: { marginBottom: 14 },
  groupTitle: { fontSize: 22, lineHeight: 32, marginHorizontal: 9, marginBottom: 5 },
  center: { textAlign: 'center' },
  empty: { alignItems: 'center', borderRadius: 21, borderWidth: 1, borderColor: colors.border, backgroundColor: colors.white, padding: 23, gap: 15 },
  overlay: { flex: 1, justifyContent: 'center', alignItems: 'center', backgroundColor: '#0005', padding: 20 },
  dialog: { width: '100%', maxWidth: 460, padding: 20, gap: 10, borderRadius: 12, backgroundColor: colors.white },
  coupon: { backgroundColor: '#FAF6EF' },
});

const favorites = StyleSheet.create({
  body: { width: '100%', maxWidth: 1030, alignSelf: 'center', paddingHorizontal: 16, gap: 16 },
  heading: { minHeight: 55, paddingBottom: 10, justifyContent: 'space-between',
    borderBottomWidth: StyleSheet.hairlineWidth, borderBottomColor: colors.line },
  title: { fontSize: 30, lineHeight: 42, flexShrink: 1 },
  count: { minHeight: 33, minWidth: 55, borderRadius: 19, paddingHorizontal: 10, gap: 6,
    backgroundColor: colors.paper, flexDirection: 'row', alignItems: 'center', justifyContent: 'center' },
  countText: { color: colors.espresso, fontSize: 12, lineHeight: 19 },
  grid: { flexDirection: 'row', flexWrap: 'wrap', alignItems: 'stretch', justifyContent: 'flex-start', gap: 0, rowGap: 14, columnGap: '3.4%' },
  card: { width: '48.3%', borderRadius: 20, overflow: 'hidden', borderWidth: 1,
    borderColor: colors.border, backgroundColor: colors.white },
  wideCard: { width: '31.05%' },
  photoFrame: { width: '100%', aspectRatio: 0.86, overflow: 'hidden', borderRadius: 0, backgroundColor: colors.paper },
  photo: { width: '100%', height: '100%' },
  rating: { position: 'absolute', bottom: 8, start: 8, minHeight: 24, gap: 4, paddingHorizontal: 7,
    borderRadius: 14, backgroundColor: colors.white },
  ratingText: { color: colors.espresso, fontSize: 10, lineHeight: 16 },
  details: { flexGrow: 1, minHeight: 69, paddingHorizontal: 10, paddingTop: 9, paddingBottom: 8, gap: 3 },
  category: { color: colors.gold, fontSize: 10, lineHeight: 15 },
  name: { fontSize: 12, lineHeight: 18 },
  footer: { marginHorizontal: 10, paddingVertical: 7, borderTopWidth: StyleSheet.hairlineWidth,
    borderTopColor: colors.border, minHeight: 44, justifyContent: 'space-between', gap: 4 },
  price: { color: colors.espresso, fontSize: 13, lineHeight: 19, flexShrink: 1 },
  arrow: { width: 29, height: 29, borderRadius: 15, alignItems: 'center', justifyContent: 'center', backgroundColor: colors.rose },
  remove: { position: 'absolute', top: 8, end: 8, width: 44, height: 44, borderRadius: 22, borderWidth: 1,
    borderColor: '#FFFFFF66', justifyContent: 'center', alignItems: 'center', backgroundColor: colors.espresso },
  removePressed: { backgroundColor: '#604650', transform: [{ scale: 0.92 }] },
  emptyIcon: { width: 57, height: 57, borderRadius: 29, alignItems: 'center', justifyContent: 'center', backgroundColor: colors.rose },
  skeletonCategory: { height: 9, width: '47%', marginBottom: 3 },
  skeletonName: { height: 13, width: '78%' },
  skeletonPrice: { height: 12, width: '45%' },
  skeletonArrow: { width: 29, height: 29, borderRadius: 15 },
});
