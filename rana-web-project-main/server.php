<?php

/**
 * Laravel - A PHP Framework For Web Artisans
 *
 * @package  Laravel
 * @author   Taylor Otwell <taylor@laravel.com>
 */

$requestPath = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH) ?: '/';
$uri = rawurldecode($requestPath);
$publicPath = realpath(__DIR__ . '/public');

// This file allows us to emulate Apache's "mod_rewrite" functionality from the
// built-in PHP web server. This provides a convenient way to test a Laravel
// application without having installed a "real" web server software here.
if (str_starts_with($uri, '/public/') && !str_contains($uri, "\0")) {
    // The storefront generates /public asset URLs, but the local document root is already public.
    $assetPath = realpath($publicPath . substr($uri, strlen('/public')));
    if ($assetPath && str_starts_with($assetPath, $publicPath . DIRECTORY_SEPARATOR) && is_file($assetPath)) {
        $relativePath = substr($assetPath, strlen($publicPath) + 1);
        $segments = explode(DIRECTORY_SEPARATOR, $relativePath);
        header('Location: /' . implode('/', array_map('rawurlencode', $segments)), true, 302);

        return;
    }
}

if ($uri !== '/' && !str_contains($uri, "\0")) {
    $file = realpath($publicPath . $uri);
    if ($file && str_starts_with($file, $publicPath . DIRECTORY_SEPARATOR) && is_file($file)) {
        return false;
    }
}

require_once __DIR__.'/public/index.php';
