<?php

namespace App\Services;

use App\Models\User;

final class VerificationCode
{
    private const DEV_CODE = 111111;
    private const DEV_PREFIX = 'dev-otp:';

    public static function usesFixedCode(): bool
    {
        return app()->isLocal()
            && config('app.dev_fixed_otp') === true
            && in_array(request()->server('REMOTE_ADDR'), ['127.0.0.1', '::1'], true);
    }

    public static function issue(): string
    {
        if (self::usesFixedCode()) {
            // Store a unique challenge so the fixed input stays out of the database.
            return self::DEV_PREFIX . bin2hex(random_bytes(16));
        }

        return (string) random_int(100000, 999999);
    }

    public static function forSignupResponse(string $storedCode): int
    {
        return str_starts_with($storedCode, self::DEV_PREFIX)
            ? self::DEV_CODE
            : (int) $storedCode;
    }

    public static function matches(?string $storedCode, mixed $submittedCode): bool
    {
        $code = self::normalize($submittedCode);
        if ($storedCode === null || $code === null) {
            return false;
        }

        if (str_starts_with($storedCode, self::DEV_PREFIX)) {
            return self::usesFixedCode() && $code === (string) self::DEV_CODE;
        }

        return hash_equals($storedCode, $code);
    }

    public static function findUserForReset(mixed $email, mixed $submittedCode): ?User
    {
        $code = self::normalize($submittedCode);
        if (!is_string($email) || trim($email) === '' || $code === null) {
            return null;
        }

        $users = User::where('email', $email);
        if ($code === (string) self::DEV_CODE && self::usesFixedCode()) {
            $users->where(function ($query) use ($code) {
                $query->where('verification_code', $code)
                    ->orWhere('verification_code', 'like', self::DEV_PREFIX . '%');
            });
        } else {
            $users->where('verification_code', $code);
        }

        return $users->first();
    }

    private static function normalize(mixed $submittedCode): ?string
    {
        if (!is_string($submittedCode) && !is_int($submittedCode)) {
            return null;
        }

        $code = (string) $submittedCode;

        return preg_match('/\A[0-9]{6}\z/', $code) === 1 ? $code : null;
    }
}
