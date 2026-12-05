import { useEffect, useState, type ReactNode } from 'react';
import { Image } from 'expo-image';
import { Pressable, ScrollView, StyleSheet, TextInput, View, useWindowDimensions } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { router, useLocalSearchParams } from 'expo-router';
import { ApiError, item, record, str } from '../lib/api';
import { useAction } from '../lib/query';
import { useRana } from '../lib/state';
import { BrandMark, Reveal } from '../components/editorial';
import { art, Button, Choice, directionStyle, Display, Field, Heading, IconButton, Label, Notice, RowView, TextButton, colors, styles } from '../components/ui';

const validEmail = (text: string) => /^\S+@\S+\.\S+$/.test(text);
let passwordRecovery: { email: string; code: string } | undefined;

function AuthPage({ title, subtitle, children, back = false }: {
  title: string; subtitle?: string; children: ReactNode; back?: boolean;
}) {
  const { rtl, t } = useRana();
  const { height } = useWindowDimensions();
  return <SafeAreaView style={[styles.page, directionStyle(rtl ? 'rtl' : 'ltr')]}>
    <ScrollView keyboardShouldPersistTaps="handled" contentContainerStyle={auth.form}>
      <RowView style={auth.brandBar}>
        {back && <IconButton name={rtl ? 'arrow-forward' : 'arrow-back'} label={t('back')}
          onPress={() => router.canGoBack() ? router.back() : router.replace('/login')} />
        }<View style={styles.flex}><BrandMark /></View>{back && <View style={auth.brandSpace} />}
      </RowView>
      <Reveal>
        {back ? <Heading title={title} subtitle={subtitle} /> : <View style={auth.hero}>
          <Image source={art.editorialDetail} contentFit="cover" style={[auth.heroPhoto, { height: Math.min(132, height * 0.17) }]} />
          <View style={auth.heroText}>
            <Display style={auth.heroTitle}>{title}</Display>
            {!!subtitle && <Label style={auth.heroSubtitle}>{subtitle}</Label>}
          </View>
        </View>}
      </Reveal>
      <View style={auth.fields}>{children}</View>
    </ScrollView>
  </SafeAreaView>;
}

export function Login() {
  const params = useLocalSearchParams<{ email?: string; verified?: string }>();
  const { t, call, setSession, enterGuest } = useRana();
  const [email, setEmail] = useState(params.email ?? '');
  const [password, setPassword] = useState('');
  const action = useAction();
  const signIn = () => void action.run(async () => {
    if (!validEmail(email.trim()) || !password) throw Error('valid_credentials');
    try {
      const response = await call('auth/login', { body: { email: email.trim(), password, fcm_token: null } });
      const data = item(response);
      const token = str(data.access_token);
      if (!token) throw Error('request_failed');
      await setSession({ token, user: record(data.user) });
      router.replace('/home');
    } catch (error) {
      if (error instanceof ApiError && record(error.payload.data).verified === false) {
        try { await call('auth/resend_code', { body: { email_or_phone: email.trim(), email: email.trim(), verify_by: 'email' } }); }
        catch { /* The previous verification code can still be used. */ }
        router.push({ pathname: '/verify', params: { email: email.trim() } });
        return;
      }
      throw error;
    }
  });

  return <AuthPage title={t('welcome')} subtitle={t('Login in to continue')}>
    {!!params.verified && <Notice message={t(params.verified)} />}
    <Field label={t('Email')} placeholder={t('Your Email')} value={email} onChangeText={setEmail} keyboardType="email-address" autoComplete="email" />
    <Field label={t('Password')} placeholder={t('Password')} value={password} onChangeText={setPassword} secret autoComplete="current-password" onSubmitEditing={signIn} />
    <RowView style={{ justifyContent: 'flex-end' }}>
      <TextButton title={t('Forget Password?')} onPress={() => router.push({ pathname: '/forgot-password', params: { email } })} />
    </RowView>
    {!!action.error && <Notice message={action.error} error />}
    <Button title={t('Login')} onPress={signIn} loading={action.busy} />
    <RowView style={auth.separator}><View style={styles.divider} /><Label>{t('or create a new account')}</Label><View style={styles.divider} /></RowView>
    <Button title={t('Sign Up')} outline onPress={() => router.push('/sign-up')} />
    <View style={auth.bottom}><TextButton title={t('Guest Skip')} onPress={() => {
      void enterGuest().then(() => router.replace('/home'));
    }} /></View>
  </AuthPage>;
}

export function SignUp() {
  const { t, call } = useRana();
  const action = useAction();
  const [first, setFirst] = useState('');
  const [last, setLast] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [confirm, setConfirm] = useState('');
  const [accepted, accept] = useState(false);
  const signUp = () => void action.run(async () => {
    if (!first.trim() || !last.trim() || !validEmail(email.trim())) throw Error('required_fields');
    if (password.length < 6) throw Error('password_length');
    if (confirm !== password) throw Error('password_match');
    if (!accepted) throw Error('accept_terms');
    await call('auth/signup', {
      body: { first_name: first.trim(), last_name: last.trim(), email_or_phone: email.trim(), password, password_confirmation: confirm, passowrd_confirmation: confirm, register_by: 'email' },
    });
    router.push({ pathname: '/verify', params: { email: email.trim() } });
  });
  return <AuthPage title={t('hello')} subtitle={t('create an account')}>
    <Field label={t('First Name')} placeholder={t('First Name')} value={first} onChangeText={setFirst} autoCapitalize="words" autoComplete="given-name" />
    <Field label={t('Last Name')} placeholder={t('Last Name')} value={last} onChangeText={setLast} autoCapitalize="words" autoComplete="family-name" />
    <Field label={t('Email')} placeholder={t('Email')} value={email} onChangeText={setEmail} keyboardType="email-address" autoComplete="email" />
    <Field label={t('Password')} placeholder={t('Password')} value={password} onChangeText={setPassword} secret autoComplete="new-password" />
    <Field label={t('Retype Password')} placeholder={t('Retype Password')} value={confirm} onChangeText={setConfirm} secret />
    <Choice label={t('accept_terms')} active={accepted} onPress={() => accept(!accepted)} />
    <RowView style={{ flexWrap: 'wrap' }}>
      <TextButton title={t('terms')} onPress={() => router.push({ pathname: '/policy/[type]', params: { type: 'terms' } })} />
      <TextButton title={t('privacy')} onPress={() => router.push({ pathname: '/policy/[type]', params: { type: 'privacy' } })} />
    </RowView>
    {!!action.error && <Notice message={action.error} error />}
    <Button title={t('Sign Up')} onPress={signUp} loading={action.busy} />
    <Label style={{ textAlign: 'center' }}>{t('Already have an account?')}</Label>
    <Button title={t('Login')} outline onPress={() => router.replace('/login')} />
  </AuthPage>;
}

export function ForgotPassword() {
  const { email: initial } = useLocalSearchParams<{ email?: string }>();
  const [email, setEmail] = useState(initial ?? '');
  const { call, t } = useRana();
  const action = useAction();
  const submit = () => void action.run(async () => {
    if (!validEmail(email.trim())) throw Error('valid_email');
    await call('auth/password/forget_request', { body: { email_or_phone: email.trim(), send_code_by: 'email' } });
    router.push({ pathname: '/verify', params: { email: email.trim(), reset: '1' } });
  });
  return <AuthPage back title={t('forget password')} subtitle={t('please enter your email we will send a code to it')}>
    <Field label={t('Email')} value={email} onChangeText={setEmail} keyboardType="email-address" autoComplete="email" onSubmitEditing={submit} />
    {!!action.error && <Notice message={action.error} error />}
    <Button title={t('send_code')} onPress={submit} loading={action.busy} />
  </AuthPage>;
}

export function Verify() {
  const { email = '', reset } = useLocalSearchParams<{ email?: string; reset?: string }>();
  const { call, t } = useRana();
  const [code, setCode] = useState('');
  const [codeFocused, focusCode] = useState(false);
  const [deadline, setDeadline] = useState(() => Date.now() + 10000);
  const [remaining, setRemaining] = useState(10);
  const [notice, setNotice] = useState('');
  const action = useAction();
  useEffect(() => {
    const tick = () => setRemaining(Math.max(0, Math.ceil((deadline - Date.now()) / 1000)));
    tick();
    const timer = setInterval(tick, 1000);
    return () => clearInterval(timer);
  }, [deadline]);
  const submit = () => void action.run(async () => {
    if (!validEmail(email)) throw Error('valid_email');
    if (!/^\d{6}$/.test(code)) throw Error('valid_code');
    if (reset) {
      passwordRecovery = { email, code };
      router.replace('/reset-password');
      return;
    }
    await call('auth/confirm_code', { body: { email, verification_code: code } });
    router.replace({ pathname: '/login', params: { email, verified: 'account_verified' } });
  });
  const resend = () => void action.run(async () => {
    const path = reset ? 'auth/password/resend_code' : 'auth/resend_code';
    try {
      await call(path, { body: { email, email_or_phone: email, verify_by: 'email' } });
    } catch (error) {
      if (!(error instanceof ApiError && error.status === 429)) throw error;
      setDeadline(Date.now() + 120000);
      throw error;
    }
    setDeadline(Date.now() + 120000);
    setCode('');
    setNotice(t('code_sent'));
  });
  return <AuthPage back title={t('verify account')} subtitle={t('code_sent') + '\n\u2066' + email + '\u2069'}>
    <View style={auth.code}>
      <View pointerEvents="none" aria-hidden style={auth.codeBoxes}>
        {Array.from({ length: 6 }, (_, index) => <View key={index}
          style={[auth.digit, (index < code.length || (codeFocused && index === code.length)) && auth.digitEntered]}>
          <Label style={auth.digitText}>{code[index]}</Label>
        </View>)}
      </View>
      <TextInput accessibilityLabel={t('verification_code')} value={code} onChangeText={value => setCode(
        value.replace(/[٠-٩۰-۹]/g, digit => String(digit.charCodeAt(0) & 15)).replace(/\D/g, '')
      )} onFocus={() => focusCode(true)} onBlur={() => focusCode(false)} keyboardType="number-pad"
        autoComplete="one-time-code" maxLength={6} style={auth.codeInput} caretHidden selectionColor="transparent" onSubmitEditing={submit} />
    </View>
    <TextButton title={t('resend_code') + (remaining ? ' (' + remaining + ')' : '')} disabled={remaining > 0 || action.busy} onPress={resend} />
    {!!notice && <Notice message={notice} />}
    {!!action.error && <Notice message={action.error} error />}
    <Button title={t('verify')} style={auth.verifyButton} onPress={submit} loading={action.busy} />
    {reset && <TextButton title={t('Login')} onPress={() => router.replace('/login')} />}
  </AuthPage>;
}

export function ResetPassword() {
  const recovery = passwordRecovery;
  const { call, t } = useRana();
  const [password, setPassword] = useState('');
  const [confirm, setConfirm] = useState('');
  const action = useAction();
  const submit = () => void action.run(async () => {
    if (!recovery) throw Error('valid_code');
    if (password.length < 6) throw Error('password_length');
    if (password !== confirm) throw Error('password_match');
    await call('auth/password/confirm_reset', { body: { email: recovery.email, password, verification_code: recovery.code, password_confirmation: confirm } });
    passwordRecovery = undefined;
    router.replace({ pathname: '/login', params: { email: recovery.email, verified: 'password_updated' } });
  });
  return <AuthPage back title={t('reset password')} subtitle={t('please enter new password')}>
    {!recovery && <Button title={t('send_code')} outline onPress={() => router.replace('/forgot-password')} />}
    <Field label={t('Password')} value={password} onChangeText={setPassword} secret autoComplete="new-password" />
    <Field label={t('Retype Password')} value={confirm} onChangeText={setConfirm} secret onSubmitEditing={submit} />
    {!!action.error && <Notice message={action.error} error />}
    <Button title={t('reset password')} onPress={submit} loading={action.busy} disabled={!recovery} />
  </AuthPage>;
}

export function RequireAccount({ children }: { children: ReactNode }) {
  const { ready, session, t } = useRana();
  if (!ready) return null;
  if (session) return <>{children}</>;
  return <View style={auth.requireAccount}>
    <Heading logo title={t('Login in to continue')} />
    <Button title={t('Login')} onPress={() => router.push('/login')} />
    <Pressable accessibilityRole="button" onPress={() => router.push('/sign-up')}>
      <Label style={{ textAlign: 'center', color: colors.gold }}>{t('Sign Up')}</Label>
    </Pressable>
  </View>;
}

const auth = StyleSheet.create({
  form: { flexGrow: 1, paddingHorizontal: 20, paddingTop: 5, paddingBottom: 28, width: '100%', maxWidth: 520, alignSelf: 'center' },
  brandBar: { minHeight: 50, marginBottom: 9 },
  brandSpace: { width: 46 },
  hero: { overflow: 'hidden', borderRadius: 20, backgroundColor: colors.espresso },
  heroPhoto: { width: '100%' },
  heroText: { gap: 2, paddingHorizontal: 18, paddingVertical: 11 },
  heroTitle: { color: colors.white, fontSize: 30, lineHeight: 40 },
  heroSubtitle: { color: '#EDDDD0', fontSize: 12 },
  fields: { gap: 13, paddingTop: 18 },
  separator: { marginVertical: 3 },
  bottom: { marginTop: 18, alignItems: 'center' },
  code: { ...directionStyle('ltr'), marginHorizontal: 12 },
  codeBoxes: { ...directionStyle('ltr'), flexDirection: 'row', gap: 6, justifyContent: 'center' },
  digit: { flex: 1, maxWidth: 60, height: 60, borderWidth: 1, borderColor: colors.black, justifyContent: 'center', alignItems: 'center' },
  digitEntered: { borderColor: colors.gold },
  digitText: { fontSize: 18, textAlign: 'center', writingDirection: 'ltr' },
  codeInput: { ...StyleSheet.absoluteFill, color: 'transparent', backgroundColor: 'transparent', padding: 0 },
  verifyButton: { marginTop: 16 },
  requireAccount: { padding: 20, gap: 16 },
});
