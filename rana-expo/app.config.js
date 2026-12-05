const localApi = /^http:\/\//i.test(process.env.EXPO_PUBLIC_API_URL ?? '');
const linksHost = process.env.RANA_APP_LINK_HOST;
const firebaseConfig = process.env.RANA_GOOGLE_SERVICES_FILE;
const bundleId = process.env.RANA_IOS_BUNDLE_ID || 'com.ranasecret.expo';

export default {
  name: 'Rana Secret',
  slug: 'rana-expo',
  version: '1.0.0',
  orientation: 'portrait',
  scheme: 'rana-expo',
  icon: './assets/icon.png',
  userInterfaceStyle: 'light',
  ios: {
    bundleIdentifier: bundleId,
    ...(linksHost && { associatedDomains: ['applinks:' + linksHost] }),
    ...(localApi && { infoPlist: { NSAppTransportSecurity: { NSAllowsLocalNetworking: true } } }),
  },
  android: {
    package: process.env.RANA_ANDROID_PACKAGE || 'com.ranasecret.expo',
    ...(firebaseConfig && { googleServicesFile: firebaseConfig }),
    ...(linksHost && {
      intentFilters: [{
        action: 'VIEW', autoVerify: true, category: ['BROWSABLE', 'DEFAULT'],
        data: [{ scheme: 'https', host: linksHost, pathPrefix: '/product/' }],
      }],
    }),
  },
  web: { bundler: 'metro', output: 'single', favicon: './assets/favicon.png' },
  plugins: [
    'expo-router',
    ['expo-splash-screen', { image: './assets/logo_without_name.png', imageWidth: 112, backgroundColor: '#2F201A' }],
    'expo-secure-store',
    ['expo-image-picker', { photosPermission: 'Allow Rana Secret to select your profile photo.', cameraPermission: 'Allow Rana Secret to take a profile photo.', microphonePermission: false }],
    'expo-notifications',
    ['expo-build-properties', { android: { usesCleartextTraffic: localApi } }],
  ],
  extra: { androidPushConfigured: Boolean(firebaseConfig) },
};
