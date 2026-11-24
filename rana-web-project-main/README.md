A complete solution for E-commerce Business with exclusive features & super responsive layout

## Local Laravel and Android setup

Use PHP 8.4 with the Sodium, PDO MySQL, GD and ZIP extensions and Composer 2.
Configure the local database in `.env`, then install the locked dependencies and start the loopback server:

```powershell
composer install
php -d display_errors=0 -S 127.0.0.1:8000 -t public server.php
```

The storefront is available at `http://127.0.0.1:8000`. On a USB-connected Android phone,
forward the port with `adb reverse tcp:8000 tcp:8000` and use a debug APK built with
`--dart-define=RANA_LOCAL_API=true`.

For local signup or password reset testing, set `APP_ENV=local` and `DEV_FIXED_OTP=true`.
The code is `111111` after the app requests a verification code.

For a restored database that already has the earlier Sanctum token table, apply
the expiration-column migration before signing in:

```powershell
php artisan migrate --path=database/migrations/2026_11_25_000000_add_expires_at_to_personal_access_tokens_table.php
```
