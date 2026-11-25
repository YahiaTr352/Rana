export function redirectSystemPath({ path }: { path: string; initial: boolean }) {
  try {
    const url = new URL(path);
    if (url.protocol === 'rana-expo:' && url.hostname === 'product') {
      return '/product' + url.pathname;
    }
    if (url.protocol === 'https:' && url.pathname.startsWith('/product/')) return url.pathname;
  } catch {
    return path;
  }
  return path;
}
