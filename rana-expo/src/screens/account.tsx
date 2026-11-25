import { useCallback, useState } from 'react';
import { Linking, Modal, Platform, Pressable, RefreshControl, ScrollView, StyleSheet, View } from 'react-native';
import * as ImagePicker from 'expo-image-picker';
import { router, useLocalSearchParams } from 'expo-router';
import { art, Button, Choice, colors, Field, IconButton, Label, MenuItem, Notice, Page, Photo, Result, RowView, styles, TextButton } from '../components/ui';
import { backendUrl, htmlText, item, key, type Language, record, type Row, rows, str } from '../lib/api';
import { useAction, useQuery } from '../lib/query';
import { useRana } from '../lib/state';
import { RequireAccount } from './auth';
import { AddressInfo, OrderLine } from './checkout';

const settings = [
  { label: 'language', icon: art.setting, route: '/language' },
  { label: 'currency', icon: art.currency, route: '/currency' },
  { label: 'notifications', icon: art.notification, route: '/notifications' },
  { label: 'faq', icon: art.faq, route: '/faq' },
  { label: 'support', icon: art.support, route: '/support' },
] as const;
const accountLinks = [
  { label: 'edit_profile', icon: art.edit, route: '/edit-profile' },
  { label: 'addresses', icon: art.address, route: '/addresses' },
  { label: 'orders', icon: art.order, route: '/orders' },
  { label: 'returned_orders', icon: art.order, route: '/returns' },
  { label: 'coupons', icon: art.coupon, route: '/coupons' },
] as const;

export function Menu() {
  const { t, session } = useRana();
  const entries = [
    { label: 'Home', icon: art.home, route: '/home' },
    { label: 'categories', icon: art.category, route: '/categories' },
    { label: 'products', icon: art.newProducts, route: '/products' },
    { label: 'brands', icon: art.brands, route: '/brands' },
    { label: 'stars', icon: art.star, route: '/stars' },
    { label: 'coupons', icon: art.coupon, route: '/coupons' },
    ...settings,
  ] as const;
  return <Page title={t('menu')}>
    <RowView style={styles.panel}>
      <Photo value={session?.user.avatar_original} fallback={art.logo} style={account.avatar} fit="contain" />
      <Label weight="bold">{str(session?.user.name, t('welcome'))}</Label>
    </RowView>
    {entries.map(entry => <MenuItem key={entry.label} title={t(entry.label)} icon={entry.icon} onPress={() => {
      if (entry.route === '/home') router.navigate('/home');
      else router.push(entry.route);
    }} />)}
  </Page>;
}

export function Profile() {
  const { t, session, setSession, call, revision } = useRana();
  const action = useAction();
  const load = useCallback(async (signal: AbortSignal) => session ? item(await call('profile/counters', { signal })) : {}, [call, session]);
  const counters = useQuery(load, {}, revision);
  const logout = () => void action.run(async () => {
    await call('auth/logout').catch(() => undefined);
    await setSession(null);
    router.replace('/login');
  });
  return <ScrollView style={styles.page} contentContainerStyle={styles.body}>
    <RowView style={account.profileHeader}>
      <Photo value={session?.user.avatar_original ?? session?.user.avatar} fallback={art.person} style={account.headerAvatar} />
      <View style={styles.flex}>
        <Label weight="bold">{str(session?.user.name, t('Profile'))}</Label>
        {!!session && <Label style={styles.muted} numberOfLines={1}>{str(session.user.email)}</Label>}
      </View>
      {!!session && <TextButton title={t('edit_profile')} onPress={() => router.push('/edit-profile')} />}
    </RowView>
    {session ? <>
      <RowView style={account.counters}>
        {[
          { key: 'order_count', title: 'orders', route: '/orders' },
          { key: 'wishlist_item_count', title: 'favorite', route: '/favorites' },
          { key: 'cart_item_count', title: 'cart', route: '/cart' },
        ].map(({ key, title, route }) => <Pressable key={key} accessibilityRole="button" style={account.counter}
          onPress={() => router.navigate(route as '/orders' | '/favorites' | '/cart')}>
          <Label style={account.count} weight="bold">{str(counters.data[key], '0')}</Label>
          <Label style={account.center}>{t(title)}</Label>
        </Pressable>)}
      </RowView>
      {accountLinks.map(entry => <MenuItem key={entry.label} title={t(entry.label)} icon={entry.icon} onPress={() => router.push(entry.route)} />)}
    </> : <RowView>
      <Button title={t('Login')} style={styles.flex} onPress={() => router.push('/login')} />
      <Button title={t('Sign Up')} style={styles.flex} outline onPress={() => router.push('/sign-up')} />
    </RowView>}
    <MenuItem title={t('settings')} icon={art.setting} onPress={() => router.push('/settings')} />
    {session && <>
      <MenuItem title={t('Logout')} icon={art.logout} onPress={logout} />
      {!!action.error && <Notice message={action.error} error />}
    </>}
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
    <Label weight="bold" style={account.name}>{t('favorite')}</Label>
    {!!action.error && <Notice message={action.error} error />}
    <Result {...query} empty={!query.data.length ? t('no_favorites') : undefined}>
      {query.data.map(entry => {
        const product = record(entry.product ?? entry);
        return <OrderLine key={str(entry.id)} title={str(product.name)} image={product.thumbnail_image} detail={currencyText(product.base_price)}
          onPress={() => router.push({ pathname: '/product/[id]', params: { id: str(product.id) } })}>
          <RowView><IconButton name="heart" color={colors.gold} label={t('remove')} onPress={() => remove(product.id)} /></RowView>
        </OrderLine>;
      })}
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
  avatar: { width: 55, height: 55, borderRadius: 28 },
  headerAvatar: { width: 44, height: 44, borderRadius: 22, backgroundColor: colors.background },
  profileHeader: { paddingVertical: 25 },
  profileHero: { alignItems: 'center', gap: 10, paddingVertical: 22 },
  profileAvatar: { width: 92, height: 92, borderRadius: 46, backgroundColor: colors.background },
  name: { fontSize: 19, lineHeight: 29 },
  counters: { justifyContent: 'space-evenly', borderBottomColor: colors.border, borderBottomWidth: 1, paddingVertical: 15 },
  counter: { flex: 1, alignItems: 'center', justifyContent: 'center' },
  count: { color: colors.gold, fontSize: 20 },
  center: { textAlign: 'center' },
  overlay: { flex: 1, justifyContent: 'center', alignItems: 'center', backgroundColor: '#0005', padding: 20 },
  dialog: { width: '100%', maxWidth: 460, padding: 20, gap: 10, borderRadius: 12, backgroundColor: colors.white },
  coupon: { backgroundColor: '#FAF6EF' },
});
