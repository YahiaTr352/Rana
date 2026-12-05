# Rana Secret for Expo

Standalone React Native and TypeScript client in the Rana repository. The application uses the Laravel v2 API, the original Rana logo, artwork and fonts, and the Arabic, English and German storefront languages. The Expo Android package and iOS bundle identifier default to `com.ranasecret.expo`, so the Expo app can sit alongside the Flutter app on the same device.

## Local development on Windows

Start the existing Laravel development environment and its seeded MariaDB database. The local Laravel server can be started from the existing backend directory using:

```powershell
php -d extension=sodium -d display_errors=0 -S 127.0.0.1:8000 -t public server.php
```

From this directory:

```powershell
npm.cmd ci
Copy-Item .env.example .env.local
npm.cmd run web -- --localhost
```

Open the URL printed by Expo. The local Metro preview forwards API and upload paths to Laravel on the same origin. The server running PHP also serves the original storefront on port 8000. The mobile app uses the API URL in `EXPO_PUBLIC_API_URL` directly. The default API with that variable unset is `https://ranasecret.com/api/v2/`. Keep secrets out of `EXPO_PUBLIC_*` values.

The local database dump references public catalogue photos whose files may be missing from the local server. `EXPO_PUBLIC_MEDIA_URL` can point to the Rana storefront to load these public catalogue images. Leave it unset when the local server already contains those files. Profile and support uploads still use the API host.

For an Android device connected by USB with USB debugging approved and Expo Go for SDK 57 installed:

```powershell
adb devices
adb reverse tcp:8000 tcp:8000
adb reverse tcp:8081 tcp:8081
npm.cmd start -- --go --localhost --android
```

For an Android emulator, use the same reverse commands or set `EXPO_PUBLIC_API_URL=http://10.0.2.2:8000/api/v2/`. Rebuild the development APK when switching between HTTP and HTTPS or when changing native settings. On macOS use `npm run ios` for a simulator. A physical iOS device needs a backend URL it can reach and a signed build.

For a separate Android development APK, run `npm.cmd run android`. The Expo SDK 57 native build uses Android SDK Platform 36, Build Tools 36.0.0, and NDK 27.1.12297006. The web preview and JavaScript exports can run with Node.js and npm alone.

For the local Laravel environment with `APP_ENV=local` and `DEV_FIXED_OTP=true`, use `111111` when the server requests a verification code. This code is controlled by Laravel. The Expo client always submits the digits the user enters.

## Storefront flows

- Splash, guest access, registration, verification and resend, sign-in, and password recovery.
- Home collections, categories and subcategories, brand pages, stars, flash deals, search, filtering, product details, variations, related products, and reviews.
- Favorites, cart and quantities, coupons, address book, shipping options, Stripe checkout, and order history, reordering, repaying and returns.
- Profile and photos, account deletion, language and currency, notifications, FAQ, support tickets and attachments.

The app reads the active catalogue, the user's data, and the enabled availability and shipping options from Laravel. Local catalogue contents, shipment rates, and payment setup depend on the backend environment. The native Stripe page follows Laravel's payment success and failure redirects. Web opens hosted checkout and lets the user confirm the result in Orders.

Android device push requires a development or signed build and a `google-services.json` matching the Expo Android package. Set `RANA_GOOGLE_SERVICES_FILE` before building and configure Laravel to send to that Firebase project. iOS uses the in-app notification list. Push on iOS requires a backend-compatible APNs or Firebase setup. Product URLs can open the app through `rana-expo://product/123`. Verified HTTPS product links additionally require `RANA_APP_LINK_HOST` and the association files on that host.

## Validation commands

```powershell
npm.cmd run typecheck
npm.cmd run lint
npx.cmd expo export --platform web --platform android
```

The `src/app` directory contains Expo Router routes. Shared React Native screens live in `src/screens`, shared UI and platform-specific integrations in `src/components`, and the API client, session preferences and translations in `src/lib`.
