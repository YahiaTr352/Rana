export type Language = 'ar' | 'en' | 'de';
type Query = Record<string, string | number | boolean | null | undefined>;
type Json = Record<string, unknown>;

const configuredUrl = process.env.EXPO_PUBLIC_API_URL?.trim();
export const backendUrl = (configuredUrl || 'https://ranasecret.com/api/v2/').replace(/\/?$/, '/');
const apiHost = new URL(backendUrl);
const localPreview = __DEV__ && apiHost.protocol === 'http:' && ['localhost', '127.0.0.1'].includes(apiHost.hostname) &&
  typeof window !== 'undefined' && typeof window.document !== 'undefined' && ['localhost', '127.0.0.1'].includes(window.location.hostname);
export const apiUrl = localPreview ? window.location.origin + apiHost.pathname : backendUrl;
const apiOrigin = new URL(apiUrl).origin;
const publicMedia = process.env.EXPO_PUBLIC_MEDIA_URL?.trim();

export class ApiError extends Error {
  constructor(message: string, public readonly status: number, public readonly payload: Json = {}) {
    super(message);
    this.name = 'ApiError';
  }
}

export function record(value: unknown): Json {
  return value && typeof value === 'object' && !Array.isArray(value) ? value as Json : {};
}

export function rows(value: unknown): Json[] {
  const content = record(value).data ?? value;
  return Array.isArray(content) ? content.map(record) : [];
}

export function item(value: unknown): Json {
  const content = record(value).data ?? value;
  return Array.isArray(content) ? record(content[0]) : record(content);
}

export function str(value: unknown, fallback = ''): string {
  return typeof value === 'string' || typeof value === 'number' ? String(value) : fallback;
}

export function htmlText(value: unknown): string {
  return str(value).replace(/<\/?(?:p|br|div|li)\b[^>]*>/gi, '\n')
    .replace(/<[^>]*>/g, '').replace(/&(?:nbsp|amp|quot|lt|gt|#39);/g, entity => ({
      '&nbsp;': ' ', '&amp;': '&', '&quot;': '"', '&lt;': '<', '&gt;': '>', '&#39;': "'",
    })[entity] ?? entity).trim();
}

export function imageUrl(value: unknown, catalogMedia = false): string | undefined {
  const source = str(value).trim();
  if (!source) return;
  try {
    const url = new URL(source, apiOrigin + '/');
    if (url.protocol !== 'http:' && url.protocol !== 'https:') return;
    if (['localhost', '127.0.0.1', '10.0.2.2'].includes(url.hostname)) {
      if (catalogMedia && publicMedia && /^\/(?:public\/)?uploads\//.test(url.pathname)) {
        const mediaUrl = new URL(publicMedia);
        if (mediaUrl.protocol === 'https:') return mediaUrl.origin + url.pathname + url.search;
      }
      return apiOrigin + url.pathname + url.search;
    }
    return url.href;
  } catch {
    return;
  }
}

export type RequestOptions = {
  query?: Query;
  body?: Json | FormData;
  method?: 'GET' | 'POST' | 'DELETE';
  signal?: AbortSignal;
  allowFailure?: boolean;
};

export async function request(path: string, locale: Language, token: string | null, options: RequestOptions = {}): Promise<Json> {
  const url = new URL(path, apiUrl);
  if (url.origin !== apiOrigin || !url.pathname.startsWith(new URL(apiUrl).pathname)) {
    throw new ApiError('Invalid API path.', 0);
  }
  for (const [key, value] of Object.entries(options.query ?? {})) {
    if (value !== undefined && value !== null && value !== '') url.searchParams.set(key, String(value));
  }
  const headers: Record<string, string> = { Accept: 'application/json', 'Accept-Language': locale === 'ar' ? 'sa' : locale };
  if (token) headers.Authorization = 'Bearer ' + token;
  const form = options.body instanceof FormData;
  if (options.body !== undefined && !form) headers['Content-Type'] = 'application/json';
  const method = options.method ?? (options.body !== undefined ? 'POST' : 'GET');
  const controller = new AbortController();
  const abort = () => controller.abort();
  const timeout = setTimeout(abort, 24000);
  options.signal?.addEventListener('abort', abort, { once: true });
  if (options.signal?.aborted) abort();
  try {
    let response: Response;
    try {
      response = await fetch(url.href, {
        method, headers, signal: controller.signal,
        body: form ? options.body as FormData : options.body === undefined ? undefined : JSON.stringify(options.body),
      });
    } catch {
      throw new ApiError('network_error', 0);
    }
    const data = record(await response.json().catch(() => ({})));
    if (!response.ok || (!options.allowFailure && (data.result === false || data.success === false))) {
      const validation = Object.values(record(data.errors)).flat().find(value => typeof value === 'string');
      const message = str(validation) || str(data.message) || 'request_failed';
      throw new ApiError(response.status >= 500 && message !== 'network_error' ? 'server_error' : message, response.status, data);
    }
    return data;
  } finally {
    clearTimeout(timeout);
    options.signal?.removeEventListener('abort', abort);
  }
}

export const key = (value: unknown) => encodeURIComponent(str(value));
export type Row = ReturnType<typeof record>;
