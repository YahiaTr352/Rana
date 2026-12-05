import { createContext, type ReactNode, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import { Platform } from 'react-native';
import * as SecureStore from 'expo-secure-store';
import { ApiError, type Language, type RequestOptions, request, record, rows, str, type Row } from './api';
import { translations } from './translations';

const keys = { session: 'rana.session', locale: 'rana.language', guest: 'rana.guest', currency: 'rana.currency', onboarding: 'rana.onboarding' };
type Session = { user: Row; token: string };
const read = async (name: string): Promise<string | null> => {
  if (Platform.OS === 'web') return name === keys.session ? globalThis.sessionStorage?.getItem(name) ?? null : globalThis.localStorage?.getItem(name) ?? null;
  return SecureStore.getItemAsync(name);
};

const write = async (name: string, value?: string) => {
  if (Platform.OS === 'web') {
    const storage = name === keys.session ? globalThis.sessionStorage : globalThis.localStorage;
    if (value === undefined) storage?.removeItem(name);
    else storage?.setItem(name, value);
  } else if (value === undefined) await SecureStore.deleteItemAsync(name);
  else await SecureStore.setItemAsync(name, value);
};

type Store = {
  language: Language;
  rtl: boolean;
  t: (label: string) => string;
  ready: boolean;
  guest: boolean;
  onboarded: boolean;
  finishOnboarding: () => Promise<void>;
  session: Session | null;
  call: (path: string, options?: RequestOptions) => Promise<Row>;
  setLanguage: (language: Language) => Promise<void>;
  setSession: (session: Session | null) => Promise<void>;
  enterGuest: () => Promise<void>;
  updateUser: (user: Row) => Promise<void>;
  revision: number;
  changed: () => void;
  currency: Row;
  currencies: Row[];
  setCurrency: (code: string) => Promise<void>;
  currencyText: (value: unknown, formatted?: boolean) => string;
  errorText: (error: unknown) => string;
};

const Context = createContext<Store | null>(null);

export function RanaProvider({ children }: { children: ReactNode }) {
  const [language, changeLanguage] = useState<Language>('ar');
  const [ready, setReady] = useState(false);
  const [guest, setGuest] = useState(false);
  const [onboarded, setOnboarded] = useState(false);
  const [session, saveSession] = useState<Session | null>(null);
  const [revision, setRevision] = useState(0);
  const [currencyCode, changeCurrency] = useState('');
  const [currencies, saveCurrencies] = useState<Row[]>([]);
  const changed = useCallback(() => setRevision(current => current + 1), []);
  const t = useCallback((label: string) => translations[language][label] ?? label, [language]);

  useEffect(() => {
    let active = true;
    void Promise.allSettled([read(keys.locale), read(keys.session), read(keys.guest), read(keys.currency), read(keys.onboarding)]).then(values => {
      if (!active) return;
      const [locale, stored, browsing, storedCurrency, intro] = values.map(value => value.status === 'fulfilled' ? value.value : null);
      if (locale === 'de' || locale === 'en' || locale === 'ar') changeLanguage(locale);
      if (stored) {
        try {
          const parsed = record(JSON.parse(stored));
          const token = str(parsed.token);
          if (token) saveSession({ user: record(parsed.user), token });
        } catch {
          void write(keys.session).catch(() => undefined);
        }
      }
      setGuest(browsing === '1');
      setOnboarded(intro === '1' || browsing === '1' || !!stored);
      if (storedCurrency) changeCurrency(storedCurrency);
      setReady(true);
    });
    return () => { active = false; };
  }, []);

  const finishOnboarding = useCallback(async () => {
    setOnboarded(true);
    await write(keys.onboarding, '1').catch(() => undefined);
  }, []);

  const setSession = useCallback(async (next: Session | null) => {
    saveSession(next);
    setGuest(false);
    await Promise.all([write(keys.session, next ? JSON.stringify(next) : undefined), write(keys.guest)]).catch(() => undefined);
  }, []);

  const token = session?.token ?? null;
  const call = useCallback(async (path: string, options?: RequestOptions) => {
    try {
      return await request(path, language, token, options);
    } catch (error) {
      if (token && !path.startsWith('auth/') && error instanceof ApiError && error.status === 401) {
        await setSession(null);
      }
      throw error;
    }
  }, [language, token, setSession]);

  const setLanguage = useCallback(async (next: Language) => {
    changeLanguage(next);
    await write(keys.locale, next).catch(() => undefined);
    if (token) {
      await request('change-mobile-language', next, token, {
        query: { language: next === 'ar' ? 'sa' : next },
      }).catch(() => undefined);
    }
  }, [token]);

  useEffect(() => {
    if (!ready) return;
    const controller = new AbortController();
    request('currencies', language, null, { signal: controller.signal }).then(response => {
      if (!controller.signal.aborted) saveCurrencies(rows(response));
    }).catch(() => undefined);
    return () => controller.abort();
  }, [ready, language]);

  const setCurrency = useCallback(async (code: string) => {
    changeCurrency(code);
    await write(keys.currency, code).catch(() => undefined);
  }, []);
  const baseCurrency = currencies.find(entry => Number(entry.default) === 1) ?? currencies[0];
  const currency = useMemo(() => currencies.find(entry => entry.code === currencyCode) ?? baseCurrency ?? {}, [currencies, currencyCode, baseCurrency]);
  const currencyText = useCallback((value: unknown, formatted = false) => {
    if (value === undefined || value === null || value === '') return '';
    const raw = str(value);
    if (formatted && (!currencyCode || currency.code === baseCurrency?.code)) return raw;
    const numeric = typeof value === 'number' ? value : Number(raw.replace(/,/g, '').replace(/[^\d.-]/g, ''));
    const rate = (Number(currency.exchange_rate) || 1) / (Number(baseCurrency?.exchange_rate) || 1);
    if (!Number.isFinite(numeric) || !str(currency.code)) return raw;
    return (numeric * rate).toFixed(2) + ' ' + str(currency.symbol, str(currency.code));
  }, [baseCurrency, currency, currencyCode]);

  const enterGuest = useCallback(async () => {
    setGuest(true);
    await write(keys.guest, '1').catch(() => undefined);
  }, []);

  const updateUser = useCallback(async (user: Row) => {
    if (!session) return;
    const next = { ...session, user: { ...session.user, ...user } };
    saveSession(next);
    await write(keys.session, JSON.stringify(next)).catch(() => undefined);
  }, [session]);

  const errorText = useCallback((error: unknown) => {
    if (!(error instanceof Error)) return t('request_failed');
    return t(error.message || 'request_failed');
  }, [t]);

  const state = useMemo(() => ({
    language, rtl: language === 'ar', t, ready, guest, onboarded, finishOnboarding, session, call, setLanguage,
    setSession, enterGuest, updateUser, revision, changed, errorText, currency, currencies, setCurrency, currencyText,
  }), [language, t, ready, guest, onboarded, finishOnboarding, session, call, setLanguage, setSession, enterGuest, updateUser, revision, changed, errorText, currency, currencies, setCurrency, currencyText]);

  return <Context.Provider value={state}>{children}</Context.Provider>;
}

export function useRana(): Store {
  const state = useContext(Context);
  if (!state) throw new Error('RanaProvider is missing.');
  return state;
}
