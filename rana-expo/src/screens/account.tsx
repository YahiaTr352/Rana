import { useCallback, useState } from 'react';
import { Linking, Modal, Platform, Pressable, RefreshControl, ScrollView, StyleSheet, View } from 'react-native';
import * as ImagePicker from 'expo-image-picker';
import { Image } from 'expo-image';
import { router, useLocalSearchParams } from 'expo-router';
import { SafeAreaView } from 'react-native-safe-area-context';
import { BrandMark, Reveal } from '../components/editorial';
import { art, Button, Choice, colors, directionStyle, Display, Field, Icon, IconButton, Label, MenuItem, Notice, Page, Photo, Result, RowView, styles, TextButton, Top } from '../components/ui';
import { ShopFeedback, useShopFeedback } from '../components/shop-feedback';
import { backendUrl, htmlText, item, key, type Language, record, type Row, rows, str } from '../lib/api';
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
  { label: 'addresses', icon: art.address, route: '/addresses' },
  { label: 'orders', icon: art.order, route: '/orders' },
  { label: 'favorite', icon: art.heart, route: '/favorites' },
  { label: 'notifications', icon: art.notification, route: '/notifications' },
  { label: 'cart', icon: art.shopping, route: '/cart' },
  { label: 'returned_orders', icon: art.returned, route: '/returns' },
] as const;

const drawerLanguages: [Language, string][] = [['de', 'Deutsch'], ['ar', 'العربية'], ['en', 'English']];
type AccountDialogKind = 'language' | 'currency' | 'logout';

export function ShopMenu({ close, home, hidden = false, standalone = false }: {
  close: () => void; home: () => void; hidden?: boolean; standalone?: boolean;
}) {
  const { t, rtl, session } = useRana();
  const show = useShopFeedback();
  const [dialog, setDialog] = useState<AccountDialogKind>();

  const open = (route: '/products' | '/brands' | '/notifications' | '/coupons' | '/support' | '/faq', accountOnly = false) => {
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
  const menuRow = (label: string, icon: number, onPress: () => void) =>
    <Pressable accessibilityRole="button" accessibilityLabel={label} onPress={onPress}>
      <RowView style={drawer.item}>
        <Image source={icon} style={drawer.icon} contentFit="contain" tintColor="#BBBBBB" />
        <Label style={drawer.title}>{label}</Label>
      </RowView>
    </Pressable>;
  return <SafeAreaView style={[styles.page, directionStyle(rtl ? 'rtl' : 'ltr')]}>
    {standalone && <Top title={t('menu')} />}
    <ScrollView keyboardShouldPersistTaps="handled" aria-hidden={hidden}
      importantForAccessibility={hidden ? 'no-hide-descendants' : 'auto'}>
      <View style={drawer.header}>
        <BrandMark light />
        <RowView>
          <Photo value={session?.user.avatar_original ?? session?.user.avatar} fallback={art.person} style={drawer.avatar} />
          <View style={styles.flex}>
            <Label weight="bold" style={drawer.identity} numberOfLines={1}>{str(session?.user.name, t('guest_user'))}</Label>
            {!!session && <Label style={drawer.identityEmail} numberOfLines={1}>{str(session.user.email)}</Label>}
          </View>
        </RowView>
      </View>
      <View style={drawer.separator} />
      {menuRow(t('Home'), art.home, home)}
      {menuRow(t('all_products'), art.newProducts, () => open('/products'))}
      {menuRow(t('brands'), art.brands, () => open('/brands'))}
      {menuRow(t('notifications'), art.notificationDrawer, () => open('/notifications', true))}
      {menuRow(t('language'), art.setting, () => preference('language'))}
      {menuRow(t('currency'), art.currency, () => preference('currency'))}
      {menuRow(t('all_coupons'), art.coupon, () => open('/coupons', true))}
      {menuRow(t('support'), art.support, () => open('/support', true))}
      {menuRow(t('common_question'), art.faq, () => open('/faq', true))}
      <View style={drawer.separator} />
      {menuRow(t(session ? 'Logout' : 'Login'), art.logout, session ? () => setDialog('logout') : goToLogin)}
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
  header: { paddingHorizontal: 18, paddingVertical: 20, gap: 16, backgroundColor: colors.espresso },
  avatar: { height: 48, width: 48, borderRadius: 24, backgroundColor: colors.paper },
  identity: { color: colors.white, fontSize: 15 },
  identityEmail: { color: '#EBDACC', fontSize: 11 },
  title: { fontSize: 17, lineHeight: 22 },
  icon: { width: 20, height: 20 },
  item: { minHeight: 50, paddingHorizontal: 16, gap: 16 },
  separator: { height: 1, backgroundColor: colors.border, marginVertical: 8, marginHorizontal: 16 },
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
      <View style={[account.profileCard, account.profileShortcuts]}>
        {[accountLinks.slice(0, 3), accountLinks.slice(3)].map(group => <RowView key={group[0].label} style={account.shortcutsRow}>
          {group.map(entry => <Pressable key={entry.label} accessibilityRole="button" accessibilityLabel={t(entry.label)} style={account.shortcut}
            onPress={() => router.navigate(entry.route)}>
            <Image source={entry.icon} style={account.shortcutIcon} contentFit="contain" />
            <Label style={account.center}>{t(entry.label)}</Label>
          </Pressable>)}
        </RowView>)}
      </View>
      <View style={account.profileCard}>
        <MenuItem title={t('language')} icon={art.setting} onPress={() => setDialog('language')} />
        <MenuItem title={t('currency')} icon={art.currency} onPress={() => setDialog('currency')} />
        <MenuItem title={t('Logout')} icon={art.logout} onPress={() => setDialog('logout')} />
        <MenuItem title={t('delete_account')} icon={art.delete} onPress={() => router.push('/delete-account')} />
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

function FavoritesContent() {
  const { t, call, changed, revision, currencyText } = useRana();
  const load = useCallback(async (signal: AbortSignal) => rows(await call('wishlists', { signal })), [call]);
  const query = useQuery(load, [], revision);
  const action = useAction();
  const remove = (id: unknown) => void action.run(async () => {
    await call('wishlists-remove-product', { query: { product_id: str(id) } });
    changed();
  });
  return <ScrollView contentContainerStyle={styles.body} refreshControl={<RefreshControl refreshing={query.busy} onRefresh={query.reload} />}>
    <Display>{t('favorite')}</Display>
    {!!action.error && <Notice message={action.error} error />}
    <Result {...query}>
      {!query.data.length && <View style={account.empty}>
        <Icon name="heart-outline" color={colors.gold} size={32} />
        <Label style={account.center}>{t('no_favorites')}</Label>
        <Button title={t('shop_collections')} outline onPress={() => router.navigate('/discover')} />
      </View>}
      <RowView style={account.savedGrid}>
      {query.data.map(entry => {
        const product = record(entry.product ?? entry);
        const title = str(product.name);
        return <View key={str(entry.id ?? product.id)} style={account.savedItem}>
          <Pressable accessibilityRole="button" accessibilityLabel={title} style={styles.flex}
            onPress={() => router.push({ pathname: '/product/[id]', params: { id: str(product.id) } })}>
            <Photo value={product.thumbnail_image} style={account.savedPhoto} catalogMedia />
            <View style={account.savedDetails}>
              <Label weight="medium" numberOfLines={2}>{title}</Label>
              <Label weight="bold" style={account.savedPrice}>{currencyText(product.base_price)}</Label>
            </View>
          </Pressable>
          <View style={account.savedRemove}><IconButton name="heart" color={colors.gold} label={t('remove') + ' ' + title}
            onPress={() => remove(product.id)} /></View>
        </View>;
      })}
      </RowView>
    </Result>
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
    <Result {...query} empty={!query.data.length ? t('no_notifications') : undefined}>
      {query.data.map((entry, index) => <Pressable key={str(entry.id, String(index))} accessibilityRole="button" style={styles.panel} onPress={() => {
        const id = str(entry.item_type_id);
        if (id && entry.item_type === 'product') router.push({ pathname: '/product/[id]', params: { id } });
        if (id && entry.item_type === 'order') router.push({ pathname: '/order/[id]', params: { id } });
      }}>
        <Label weight="bold">{str(entry.title)}</Label>
        <Label>{htmlText(entry.text ?? entry.body)}</Label>
        <Label style={styles.muted}>{str(entry.created_at)}</Label>
      </Pressable>)}
    </Result>
  </Page>;
}

export function Notifications() {
  return <RequireAccount><NotificationsContent /></RequireAccount>;
}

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
  profileShortcuts: { marginBottom: 14, gap: 9 },
  shortcutsRow: { justifyContent: 'space-around', alignItems: 'stretch', gap: 0 },
  shortcut: { flex: 1, alignItems: 'center', justifyContent: 'flex-start', paddingVertical: 8, paddingHorizontal: 4, gap: 6 },
  shortcutIcon: { width: 22, height: 24 },
  center: { textAlign: 'center' },
  empty: { alignItems: 'center', borderRadius: 21, borderWidth: 1, borderColor: colors.border, backgroundColor: colors.white, padding: 23, gap: 15 },
  savedGrid: { flexWrap: 'wrap', justifyContent: 'space-between', alignItems: 'stretch', rowGap: 14 },
  savedItem: { width: '48%', borderRadius: 16, overflow: 'hidden', borderWidth: 1, borderColor: colors.border, backgroundColor: colors.white },
  savedPhoto: { width: '100%', aspectRatio: 0.82, backgroundColor: colors.paper },
  savedDetails: { padding: 10, gap: 4 },
  savedPrice: { color: colors.gold, fontSize: 12 },
  savedRemove: { position: 'absolute', top: 6, end: 6, backgroundColor: colors.white, borderRadius: 24 },
  overlay: { flex: 1, justifyContent: 'center', alignItems: 'center', backgroundColor: '#0005', padding: 20 },
  dialog: { width: '100%', maxWidth: 460, padding: 20, gap: 10, borderRadius: 12, backgroundColor: colors.white },
  coupon: { backgroundColor: '#FAF6EF' },
});
