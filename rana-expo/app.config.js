const localApi = /^http:\/\//i.test(process.env.EXPO_PUBLIC_API_URL ?? '');
const linksHost = process.env.RANA_APP_LINK_HOST;
const firebaseConfig = process.env.RANA_GOOGLE_SERVICES_FILE;
const bundleId = process.env.RANA_IOS_BUNDLE_ID || 'com.ranasecret.expo';
const projectId = process.env.RANA_EAS_PROJECT_ID?.trim();
const owner = process.env.RANA_EAS_OWNER?.trim();

if (projectId && !/^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i.test(projectId)) {
  throw new Error('RANA_EAS_PROJECT_ID must be the UUID of the Rana Expo project.');
}

export default {
  name: 'Rana Secret',
  slug: 'rana-expo',
  ...(owner && { owner }),
  version: '1.0.0',
  orientation: 'portrait',
  scheme: 'rana-expo',
  icon: './assets/icon.png',
  userInterfaceStyle: 'light',
  ...(projectId && { runtimeVersion: { policy: 'fingerprint' } }),
  updates: projectId ? {
    url: `https://u.expo.dev/${projectId}`,
    checkAutomatically: 'ON_LOAD',
    fallbackToCacheTimeout: 0,
  } : { enabled: false },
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
  extra: {
    androidPushConfigured: Boolean(firebaseConfig),
    ...(projectId && { eas: { projectId } }),
  },
};
