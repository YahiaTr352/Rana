<?php

use Carbon\Carbon;
use App\Models\Cart;
use App\Models\City;
use App\Models\Shop;
use App\Models\User;
use App\Models\Addon;
use App\Models\Coupon;
use App\Models\Seller;
use App\Models\Upload;
use App\Models\Wallet;
use App\Models\Address;
use App\Models\Carrier;
use App\Models\Country;
use App\Models\Product;
use App\Models\Currency;
use App\Models\CouponUsage;
use App\Models\Translation;
use App\Models\ProductStock;
use App\Models\CombinedOrder;
use App\Models\SellerPackage;
use App\Models\BusinessSetting;
use App\Models\CustomerPackage;
use App\Utility\SendSMSUtility;
use App\Utility\CategoryUtility;
use App\Models\SellerPackagePayment;
use App\Utility\NotificationUtility;
use App\Http\Resources\V2\CarrierCollection;
use App\Http\Controllers\AffiliateController;
use App\Http\Controllers\ClubPointController;
use App\Http\Controllers\CommissionController;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Mtc\Dhl\Datatype\EU\Shipment;
use Mvdnbrk\DhlParcel\Client;
use Mvdnbrk\DhlParcel\Resources\Address as ResourcesAddress;
use Mvdnbrk\DhlParcel\Resources\ShipmentOptions;

//sensSMS function for OTP
if (!function_exists('sendSMS')) {
    function sendSMS($to, $from, $text, $template_id)
    {
        return SendSMSUtility::sendSMS($to, $from, $text, $template_id);
    }
}

//highlights the selected navigation on admin panel
if (!function_exists('areActiveRoutes')) {
    function areActiveRoutes(array $routes, $output = "active")
    {
        foreach ($routes as $route) {
            if (Route::currentRouteName() == $route) return $output;
        }
    }
}

//highlights the selected navigation on frontend
if (!function_exists('areActiveRoutesHome')) {
    function areActiveRoutesHome(array $routes, $output = "active")
    {
        foreach ($routes as $route) {
            if (Route::currentRouteName() == $route) return $output;
        }
    }
}

//highlights the selected navigation on frontend
if (!function_exists('default_language')) {
    function default_language()
    {
        return env("DEFAULT_LANGUAGE");
    }
}

/**
 * Save JSON File
 * @return Response
 */
if (!function_exists('convert_to_usd')) {
    function convert_to_usd($amount)
    {
        $currency = Currency::find(get_setting('system_default_currency'));
        return (floatval($amount) / floatval($currency->exchange_rate)) * Currency::where('code', 'USD')->first()->exchange_rate;
    }
}

if (!function_exists('convert_to_kes')) {
    function convert_to_kes($amount)
    {
        $currency = Currency::find(get_setting('system_default_currency'));
        return (floatval($amount) / floatval($currency->exchange_rate)) * Currency::where('code', 'KES')->first()->exchange_rate;
    }
}

//filter products based on vendor activation system
if (!function_exists('filter_products')) {
    function filter_products($products)
    {
        $verified_sellers = verified_sellers_id();
        if (get_setting('vendor_system_activation') == 1) {
            return $products->where('approved', '1')
                ->where('published', '1')
                ->where('auction_product', 0)
                ->where(function ($p) use ($verified_sellers) {
                    $p->where('added_by', 'admin')->orWhere(function ($q) use ($verified_sellers) {
                        $q->whereIn('user_id', $verified_sellers);
                    });
                });
        } else {
            return $products->where('published', '1')->where('auction_product', 0)->where('added_by', 'admin');
        }
    }
}

//cache products based on category
if (!function_exists('get_cached_products')) {
    function get_cached_products($category_id = null)
    {
        $products = \App\Models\Product::where('published', 1)->where('approved', '1')->where('auction_product', 0);
        $verified_sellers = verified_sellers_id();
        if (get_setting('vendor_system_activation') == 1) {
            $products = $products->where(function ($p) use ($verified_sellers) {
                $p->where('added_by', 'admin')->orWhere(function ($q) use ($verified_sellers) {
                    $q->whereIn('user_id', $verified_sellers);
                });
            });
        } else {
            $products = $products->where('added_by', 'admin');
        }

        if ($category_id != null) {
            return Cache::remember('products-category-' . $category_id, 86400, function () use ($category_id, $products) {
                $category_ids = CategoryUtility::children_ids($category_id);
                $category_ids[] = $category_id;
                return $products->whereIn('category_id', $category_ids)->latest()->take(12)->get();
            });
        } else {
            return Cache::remember('products', 86400, function () use ($products) {
                return $products->latest()->take(12)->get();
            });
        }
    }
}

if (!function_exists('verified_sellers_id')) {
    function verified_sellers_id()
    {
        return Cache::rememberForever('verified_sellers_id', function () {
            return App\Models\Shop::where('verification_status', 1)->pluck('user_id')->toArray();
        });
    }
}

if (!function_exists('get_system_default_currency')) {
    function get_system_default_currency()
    {
        return Cache::remember('system_default_currency', 86400, function () {
            return Currency::findOrFail(get_setting('system_default_currency'));
        });
    }
}

//converts currency to home default currency
if (!function_exists('convert_price')) {
    function convert_price($price)
    {
        if (Session::has('currency_code') && (Session::get('currency_code') != get_system_default_currency()->code)) {
            $price = floatval($price) / floatval(get_system_default_currency()->exchange_rate);
            $price = floatval($price) * floatval(Session::get('currency_exchange_rate'));
        }
        return $price;
    }
}

//gets currency symbol
if (!function_exists('currency_symbol')) {
    function currency_symbol()
    {
        if (Session::has('currency_symbol')) {
            return Session::get('currency_symbol');
        }
        return get_system_default_currency()->symbol;
    }
}

//formats currency
if (!function_exists('format_price')) {
    function format_price($price, $isMinimize = false)
    {
        if (get_setting('decimal_separator') == 1) {
            $fomated_price = number_format($price, get_setting('no_of_decimals'));
        } else {
            $fomated_price = number_format($price, get_setting('no_of_decimals'), ',', '.');
        }


        // Minimize the price 
        if ($isMinimize) {
            $temp = number_format($price / 1000000000, get_setting('no_of_decimals'), ".", "");

            if ($temp >= 1) {
                $fomated_price = $temp . "B";
            } else {
                $temp = number_format($price / 1000000, get_setting('no_of_decimals'), ".", "");
                if ($temp >= 1) {
                    $fomated_price = $temp . "M";
                }
            }
        }

        if (get_setting('symbol_format') == 1) {
            return currency_symbol() . $fomated_price;
        } else if (get_setting('symbol_format') == 3) {
            return currency_symbol() . ' ' . $fomated_price;
        } else if (get_setting('symbol_format') == 4) {
            return $fomated_price . ' ' . currency_symbol();
        }
        return $fomated_price . currency_symbol();
    }
}


//formats price to home default price with convertion
if (!function_exists('single_price')) {
    function single_price($price)
    {
        return format_price(convert_price($price));
    }
}

if (!function_exists('discount_in_percentage')) {
    function discount_in_percentage($product)
    {
        $base = home_base_price($product, false);
        $reduced = home_discounted_base_price($product, false);
        $discount = $base - $reduced;
        $dp = ($discount * 100) / ($base > 0 ? $base : 1);
        return round($dp);
    }
}

//Shows Price on page based on carts
if (!function_exists('cart_product_price')) {
    function cart_product_price($cart_product, $product, $formatted = true, $tax = true)
    {
        if ($product->auction_product == 0) {
            $str = '';
            if ($cart_product['variation'] != null) {
                $str = $cart_product['variation'];
            }
            $price = 0;
            $product_stock = $product->stocks->where('variant', $str)->first();
            if ($product_stock) {
                $price = $product_stock->price;
            }

            if ($product->wholesale_product) {
                $wholesalePrice = $product_stock->wholesalePrices->where('min_qty', '<=', $cart_product['quantity'])->where('max_qty', '>=', $cart_product['quantity'])->first();
                if ($wholesalePrice) {
                    $price = $wholesalePrice->price;
                }
            }

            //discount calculation
            $discount_applicable = false;

            if ($product->discount_start_date == null) {
                $discount_applicable = true;
            } elseif (
                strtotime(date('d-m-Y H:i:s')) >= $product->discount_start_date &&
                strtotime(date('d-m-Y H:i:s')) <= $product->discount_end_date
            ) {
                $discount_applicable = true;
            }

            if ($discount_applicable) {
                if ($product->discount_type == 'percent') {
                    $price -= ($price * $product->discount) / 100;
                } elseif ($product->discount_type == 'amount') {
                    $price -= $product->discount;
                }
            }
        } else {
            $price = $product->bids->max('amount');
        }

        //calculation of taxes 
        if ($tax) {
            $taxAmount = 0;
            foreach ($product->taxes as $product_tax) {
                if ($product_tax->tax_type == 'percent') {
                    $taxAmount += ($price * $product_tax->tax) / 100;
                } elseif ($product_tax->tax_type == 'amount') {
                    $taxAmount += $product_tax->tax;
                }
            }
            $price += $taxAmount;
        }

        if ($formatted) {
            return format_price(convert_price($price));
        } else {
            return $price;
        }
    }
}

if (!function_exists('cart_product_tax')) {
    function cart_product_tax($cart_product, $product, $formatted = true)
    {
        $str = '';
        if ($cart_product['variation'] != null) {
            $str = $cart_product['variation'];
        }
        $product_stock = $product->stocks->where('variant', $str)->first();
        $price = $product_stock->price;

        //discount calculation
        $discount_applicable = false;

        if ($product->discount_start_date == null) {
            $discount_applicable = true;
        } elseif (
            strtotime(date('d-m-Y H:i:s')) >= $product->discount_start_date &&
            strtotime(date('d-m-Y H:i:s')) <= $product->discount_end_date
        ) {
            $discount_applicable = true;
        }

        if ($discount_applicable) {
            if ($product->discount_type == 'percent') {
                $price -= ($price * $product->discount) / 100;
            } elseif ($product->discount_type == 'amount') {
                $price -= $product->discount;
            }
        }

        //calculation of taxes 
        $tax = 0;
        foreach ($product->taxes as $product_tax) {
            if ($product_tax->tax_type == 'percent') {
                $tax += ($price * $product_tax->tax) / 100;
            } elseif ($product_tax->tax_type == 'amount') {
                $tax += $product_tax->tax;
            }
        }

        if ($formatted) {
            return format_price(convert_price($tax));
        } else {
            return $tax;
        }
    }
}

if (!function_exists('cart_product_discount')) {
    function cart_product_discount($cart_product, $product, $formatted = false)
    {
        $str = '';
        if ($cart_product['variation'] != null) {
            $str = $cart_product['variation'];
        }
        $product_stock = $product->stocks->where('variant', $str)->first();
        $price = $product_stock->price;

        //discount calculation
        $discount_applicable = false;
        $discount = 0;

        if ($product->discount_start_date == null) {
            $discount_applicable = true;
        } elseif (
            strtotime(date('d-m-Y H:i:s')) >= $product->discount_start_date &&
            strtotime(date('d-m-Y H:i:s')) <= $product->discount_end_date
        ) {
            $discount_applicable = true;
        }

        if ($discount_applicable) {
            if ($product->discount_type == 'percent') {
                $discount = ($price * $product->discount) / 100;
            } elseif ($product->discount_type == 'amount') {
                $discount = $product->discount;
            }
        }

        if ($formatted) {
            return format_price(convert_price($discount));
        } else {
            return $discount;
        }
    }
}

// all discount
if (!function_exists('carts_product_discount')) {
    function carts_product_discount($cart_products, $formatted = false)
    {
        $discount = 0;
        foreach ($cart_products as $key => $cart_product) {
            $str = '';
            $product = \App\Models\Product::find($cart_product['product_id']);
            if ($cart_product['variation'] != null) {
                $str = $cart_product['variation'];
            }
            $product_stock = $product->stocks->where('variant', $str)->first();
            $price = $product_stock->price;

            //discount calculation
            $discount_applicable = false;

            if ($product->discount_start_date == null) {
                $discount_applicable = true;
            } elseif (
                strtotime(date('d-m-Y H:i:s')) >= $product->discount_start_date &&
                strtotime(date('d-m-Y H:i:s')) <= $product->discount_end_date
            ) {
                $discount_applicable = true;
            }

            if ($discount_applicable) {
                if ($product->discount_type == 'percent') {
                    $discount += ($price * $product->discount) / 100;
                } elseif ($product->discount_type == 'amount') {
                    $discount += $product->discount;
                }
            }
        }

        if ($formatted) {
            return format_price(convert_price($discount));
        } else {
            return $discount;
        }
    }
}

if (!function_exists('carts_coupon_discount')) {
    function carts_coupon_discount($code, $formatted = false)
    {
        $coupon = Coupon::where('code', $code)->first();
        $coupon_discount = 0;
        if ($coupon != null) {
            if (strtotime(date('d-m-Y')) >= $coupon->start_date && strtotime(date('d-m-Y')) <= $coupon->end_date) {
                if (CouponUsage::where('user_id', Auth::user()->id)->where('coupon_id', $coupon->id)->first() == null) {
                    $coupon_details = json_decode($coupon->details);

                    $carts = Cart::where('user_id', Auth::user()->id)
                        ->where('owner_id', $coupon->user_id)
                        ->get();

                    if ($coupon->type == 'cart_base') {
                        $subtotal = 0;
                        $tax = 0;
                        $shipping = 0;
                        foreach ($carts as $key => $cartItem) {
                            $product = Product::find($cartItem['product_id']);
                            $subtotal += cart_product_price($cartItem, $product, false, false) * $cartItem['quantity'];
                            $tax += cart_product_tax($cartItem, $product, false) * $cartItem['quantity'];
                            $shipping += $cartItem['shipping_cost'];
                        }
                        $sum = $subtotal + $tax + $shipping;

                        if ($sum >= $coupon_details->min_buy) {
                            if ($coupon->discount_type == 'percent') {
                                $coupon_discount = ($sum * $coupon->discount) / 100;
                                if ($coupon_discount > $coupon_details->max_discount) {
                                    $coupon_discount = $coupon_details->max_discount;
                                }
                            } elseif ($coupon->discount_type == 'amount') {
                                $coupon_discount = $coupon->discount;
                            }
                        }
                    } elseif ($coupon->type == 'product_base') {
                        foreach ($carts as $key => $cartItem) {
                            $product = Product::find($cartItem['product_id']);
                            foreach ($coupon_details as $key => $coupon_detail) {
                                if ($coupon_detail->product_id == $cartItem['product_id']) {
                                    if ($coupon->discount_type == 'percent') {
                                        $coupon_discount += (cart_product_price($cartItem, $product, false, false) * $coupon->discount / 100) * $cartItem['quantity'];
                                    } elseif ($coupon->discount_type == 'amount') {
                                        $coupon_discount += $coupon->discount * $cartItem['quantity'];
                                    }
                                }
                            }
                        }
                    }
                }
            }

            if ($coupon_discount > 0) {
                Cart::where('user_id', Auth::user()->id)
                    ->where('owner_id', $coupon->user_id)
                    ->update(
                        [
                            'discount' => $coupon_discount / count($carts),
                        ]
                    );
            } else {
                Cart::where('user_id', Auth::user()->id)
                    ->where('owner_id', $coupon->user_id)
                    ->update(
                        [
                            'discount' => 0,
                            'coupon_code' => null,
                        ]
                    );
            }
        }

        if ($formatted) {
            return format_price(convert_price($coupon_discount));
        } else {
            return $coupon_discount;
        }
    }
}

//Shows Price on page based on low to high
if (!function_exists('home_price')) {
    function home_price($product, $formatted = true)
    {
        $lowest_price = $product->unit_price;
        $highest_price = $product->unit_price;

        if ($product->variant_product) {
            foreach ($product->stocks as $key => $stock) {
                if ($lowest_price > $stock->price) {
                    $lowest_price = $stock->price;
                }
                if ($highest_price < $stock->price) {
                    $highest_price = $stock->price;
                }
            }
        }

        foreach ($product->taxes as $product_tax) {
            if ($product_tax->tax_type == 'percent') {
                $lowest_price += ($lowest_price * $product_tax->tax) / 100;
                $highest_price += ($highest_price * $product_tax->tax) / 100;
            } elseif ($product_tax->tax_type == 'amount') {
                $lowest_price += $product_tax->tax;
                $highest_price += $product_tax->tax;
            }
        }

        if ($formatted) {
            if ($lowest_price == $highest_price) {
                return format_price(convert_price($lowest_price));
            } else {
                return format_price(convert_price($lowest_price)) . ' - ' . format_price(convert_price($highest_price));
            }
        } else {
            return $lowest_price . ' - ' . $highest_price;
        }
    }
}

//Shows Price on page based on low to high with discount
if (!function_exists('home_discounted_price')) {
    function home_discounted_price($product, $formatted = true)
    {
        $lowest_price = $product->unit_price;
        $highest_price = $product->unit_price;

        if ($product->variant_product) {
            foreach ($product->stocks as $key => $stock) {
                if ($lowest_price > $stock->price) {
                    $lowest_price = $stock->price;
                }
                if ($highest_price < $stock->price) {
                    $highest_price = $stock->price;
                }
            }
        }

        $discount_applicable = false;

        if ($product->discount_start_date == null) {
            $discount_applicable = true;
        } elseif (
            strtotime(date('d-m-Y H:i:s')) >= $product->discount_start_date &&
            strtotime(date('d-m-Y H:i:s')) <= $product->discount_end_date
        ) {
            $discount_applicable = true;
        }

        if ($discount_applicable) {
            if ($product->discount_type == 'percent') {
                $lowest_price -= ($lowest_price * $product->discount) / 100;
                $highest_price -= ($highest_price * $product->discount) / 100;
            } elseif ($product->discount_type == 'amount') {
                $lowest_price -= $product->discount;
                $highest_price -= $product->discount;
            }
        }

        foreach ($product->taxes as $product_tax) {
            if ($product_tax->tax_type == 'percent') {
                $lowest_price += ($lowest_price * $product_tax->tax) / 100;
                $highest_price += ($highest_price * $product_tax->tax) / 100;
            } elseif ($product_tax->tax_type == 'amount') {
                $lowest_price += $product_tax->tax;
                $highest_price += $product_tax->tax;
            }
        }

        if ($formatted) {
            if ($lowest_price == $highest_price) {
                return format_price(convert_price($lowest_price));
            } else {
                return format_price(convert_price($lowest_price)) . ' - ' . format_price(convert_price($highest_price));
            }
        } else {
            return $lowest_price . ' - ' . $highest_price;
        }
    }
}

//Shows Base Price
if (!function_exists('home_base_price_by_stock_id')) {
    function home_base_price_by_stock_id($id)
    {
        $product_stock = ProductStock::findOrFail($id);
        $price = $product_stock->price;
        $tax = 0;

        foreach ($product_stock->product->taxes as $product_tax) {
            if ($product_tax->tax_type == 'percent') {
                $tax += ($price * $product_tax->tax) / 100;
            } elseif ($product_tax->tax_type == 'amount') {
                $tax += $product_tax->tax;
            }
        }
        $price += $tax;
        return format_price(convert_price($price));
    }
}
if (!function_exists('home_base_price')) {
    function home_base_price($product, $formatted = true)
    {
        $price = $product->unit_price;
        $tax = 0;

        foreach ($product->taxes as $product_tax) {
            if ($product_tax->tax_type == 'percent') {
                $tax += ($price * $product_tax->tax) / 100;
            } elseif ($product_tax->tax_type == 'amount') {
                $tax += $product_tax->tax;
            }
        }
        $price += $tax;
        return $formatted ? format_price(convert_price($price)) : $price;
    }
}

//Shows Base Price with discount
if (!function_exists('home_discounted_base_price_by_stock_id')) {
    function home_discounted_base_price_by_stock_id($id)
    {
        $product_stock = ProductStock::findOrFail($id);
        $product = $product_stock->product;
        $price = $product_stock->price;
        $tax = 0;

        $discount_applicable = false;

        if ($product->discount_start_date == null) {
            $discount_applicable = true;
        } elseif (
            strtotime(date('d-m-Y H:i:s')) >= $product->discount_start_date &&
            strtotime(date('d-m-Y H:i:s')) <= $product->discount_end_date
        ) {
            $discount_applicable = true;
        }

        if ($discount_applicable) {
            if ($product->discount_type == 'percent') {
                $price -= ($price * $product->discount) / 100;
            } elseif ($product->discount_type == 'amount') {
                $price -= $product->discount;
            }
        }

        foreach ($product->taxes as $product_tax) {
            if ($product_tax->tax_type == 'percent') {
                $tax += ($price * $product_tax->tax) / 100;
            } elseif ($product_tax->tax_type == 'amount') {
                $tax += $product_tax->tax;
            }
        }
        $price += $tax;

        return format_price(convert_price($price));
    }
}

//Shows Base Price with discount
if (!function_exists('home_discounted_base_price')) {
    function home_discounted_base_price($product, $formatted = true)
    {
        $price = $product->unit_price;
        $tax = 0;

        $discount_applicable = false;

        if ($product->discount_start_date == null) {
            $discount_applicable = true;
        } elseif (
            strtotime(date('d-m-Y H:i:s')) >= $product->discount_start_date &&
            strtotime(date('d-m-Y H:i:s')) <= $product->discount_end_date
        ) {
            $discount_applicable = true;
        }

        if ($discount_applicable) {
            if ($product->discount_type == 'percent') {
                $price -= ($price * $product->discount) / 100;
            } elseif ($product->discount_type == 'amount') {
                $price -= $product->discount;
            }
        }

        foreach ($product->taxes as $product_tax) {
            if ($product_tax->tax_type == 'percent') {
                $tax += ($price * $product_tax->tax) / 100;
            } elseif ($product_tax->tax_type == 'amount') {
                $tax += $product_tax->tax;
            }
        }
        $price += $tax;

        return $formatted ? format_price(convert_price($price)) : $price;
    }
}

if (!function_exists('renderStarRating')) {
    function renderStarRating($rating, $maxRating = 5)
    {
        $fullStar = "<i class = 'las la-star active'></i>";
        $halfStar = "<i class = 'las la-star half'></i>";
        $emptyStar = "<i class = 'las la-star'></i>";
        $rating = $rating <= $maxRating ? $rating : $maxRating;

        $fullStarCount = (int)$rating;
        $halfStarCount = ceil($rating) - $fullStarCount;
        $emptyStarCount = $maxRating - $fullStarCount - $halfStarCount;

        $html = str_repeat($fullStar, $fullStarCount);
        $html .= str_repeat($halfStar, $halfStarCount);
        $html .= str_repeat($emptyStar, $emptyStarCount);
        echo $html;
    }
}

function translate($key, $lang = null, $addslashes = false)
{
    if ($lang == null) {
        $lang = App::getLocale();
    }

    $lang_key = preg_replace('/[^A-Za-z0-9\_]/', '', str_replace(' ', '_', strtolower($key)));

    $translations_en = Cache::rememberForever('translations-en', function () {
        return Translation::where('lang', 'en')->pluck('lang_value', 'lang_key')->toArray();
    });

    if (!isset($translations_en[$lang_key])) {
        $translation_def = new Translation;
        $translation_def->lang = 'en';
        $translation_def->lang_key = $lang_key;
        $translation_def->lang_value = str_replace(array("\r", "\n", "\r\n"), "", $key);
        $translation_def->save();
        Cache::forget('translations-en');
    }

    // return user session lang
    $translation_locale = Cache::rememberForever("translations-{$lang}", function () use ($lang) {
        return Translation::where('lang', $lang)->pluck('lang_value', 'lang_key')->toArray();
    });
    if (isset($translation_locale[$lang_key])) {
        return $addslashes ? addslashes(trim($translation_locale[$lang_key])) : trim($translation_locale[$lang_key]);
    }

    // return default lang if session lang not found
    $translations_default = Cache::rememberForever('translations-' . env('DEFAULT_LANGUAGE', 'en'), function () {
        return Translation::where('lang', env('DEFAULT_LANGUAGE', 'en'))->pluck('lang_value', 'lang_key')->toArray();
    });
    if (isset($translations_default[$lang_key])) {
        return $addslashes ? addslashes(trim($translations_default[$lang_key])) : trim($translations_default[$lang_key]);
    }

    // fallback to en lang
    if (!isset($translations_en[$lang_key])) {
        return trim($key);
    }
    return $addslashes ? addslashes(trim($translations_en[$lang_key])) : trim($translations_en[$lang_key]);
}

function remove_invalid_charcaters($str)
{
    $str = str_ireplace(array("\\"), '', $str);
    return str_ireplace(array('"'), '\"', $str);
}

function getDhlShippingCost($cart, $type)
{
    $qty = $cart->product->is_quantity_multiplied ? $cart->quantity : 1;
    $shipping_type = $type == 'dhl' ? 'shipping_cost' : 'express_shipping_cost';
    return $cart->product[$shipping_type] * $qty;
}

function getReturnDhlShippingCost($order, $type)
{
    $total = 0;
    $shipping_type = $type == 'dhl' ? 'shipping_cost' : 'express_shipping_cost';
    foreach($order->orderDetails as $item)
    {
        $qty = $item->product->is_quantity_multiplied ? $item->quantity : 1;
        $total += $item->product[$shipping_type] * $qty;
    }
    return $total;
}

function getShippingCost($carts, $index, $carrier = '')
{
    $shipping_type = get_setting('shipping_type');
    $admin_products = array();
    $seller_products = array();
    $admin_product_total_weight = 0;
    $admin_product_total_price = 0;
    $seller_product_total_weight = array();
    $seller_product_total_price = array();

    $cartItem = $carts[$index];
    $product = Product::find($cartItem['product_id']);

    if ($product->digital == 1) {
        return 0;
    }

    foreach ($carts as $key => $cart_item) {
        $item_product = Product::find($cart_item['product_id']);
        if ($item_product->added_by == 'admin') {
            array_push($admin_products, $cart_item['product_id']);

            // For carrier wise shipping
            if ($shipping_type == 'carrier_wise_shipping') {
                $admin_product_total_weight += ($item_product->weight * $cart_item['quantity']);
                $admin_product_total_price += (cart_product_price($cart_item, $item_product, false, false) * $cart_item['quantity']);
            }
        } else {
            $product_ids = array();
            $weight = 0;
            $price = 0;
            if (isset($seller_products[$item_product->user_id])) {
                $product_ids = $seller_products[$item_product->user_id];

                // For carrier wise shipping
                if ($shipping_type == 'carrier_wise_shipping') {
                    $weight += $seller_product_total_weight[$item_product->user_id];
                    $price += $seller_product_total_price[$item_product->user_id];
                }
            }

            array_push($product_ids, $cart_item['product_id']);
            $seller_products[$item_product->user_id] = $product_ids;

            // For carrier wise shipping
            if ($shipping_type == 'carrier_wise_shipping') {
                $weight += ($item_product->weight * $cart_item['quantity']);
                $seller_product_total_weight[$item_product->user_id] = $weight;

                $price += (cart_product_price($cart_item, $item_product, false, false) * $cart_item['quantity']);
                $seller_product_total_price[$item_product->user_id] = $price;
            }
        }
    }

    if ($shipping_type == 'flat_rate') {
        return get_setting('flat_rate_shipping_cost') / count($carts);
    } elseif ($shipping_type == 'seller_wise_shipping') {
        if ($product->added_by == 'admin') {
            return get_setting('shipping_cost_admin') / count($admin_products);
        } else {
            return Shop::where('user_id', $product->user_id)->first()->shipping_cost / count($seller_products[$product->user_id]);
        }
    } elseif ($shipping_type == 'area_wise_shipping') {
        $shipping_info = Address::where('id', $carts[0]['address_id'])->first();
        $city = City::where('id', $shipping_info->city_id)->first();
        if ($city != null) {
            if ($product->added_by == 'admin') {
                return $city->cost / count($admin_products);
            } else {
                return $city->cost / count($seller_products[$product->user_id]);
            }
        }
        return 0;
    } elseif ($shipping_type == 'carrier_wise_shipping') { // carrier wise shipping
        $user_zone = Address::where('id', $carts[0]['address_id'])->first()->country->zone_id;
        if ($carrier == null || $user_zone == 0) {
            return 0;
        }

        $carrier = Carrier::find($carrier);
        if ($carrier->carrier_ranges->first()) {
            $carrier_billing_type   = $carrier->carrier_ranges->first()->billing_type;
            if ($product->added_by == 'admin') {
                $itemsWeightOrPrice = $carrier_billing_type == 'weight_based' ? $admin_product_total_weight : $admin_product_total_price;
            } else {
                $itemsWeightOrPrice = $carrier_billing_type == 'weight_based' ? $seller_product_total_weight[$product->user_id] : $seller_product_total_price[$product->user_id];
            }
        }

        foreach ($carrier->carrier_ranges as $carrier_range) {
            if ($itemsWeightOrPrice >= $carrier_range->delimiter1 && $itemsWeightOrPrice < $carrier_range->delimiter2) {
                $carrier_price = $carrier_range->carrier_range_prices->where('zone_id', $user_zone)->first()->price;
                return $product->added_by == 'admin' ? ($carrier_price / count($admin_products)) : ($carrier_price / count($seller_products[$product->user_id]));
            }
        }
        return 0;
    } else {
        if ($product->is_quantity_multiplied && ($shipping_type == 'product_wise_shipping')) {
            return  $product->shipping_cost * $cartItem['quantity'];
        }
        return $product->shipping_cost;
    }
}

//return carrier wise shipping cost against seller
if (!function_exists('carrier_base_price')) {
    function carrier_base_price($carts, $carrier_id, $owner_id)
    {
        $shipping = 0;
        foreach ($carts as $key => $cartItem) {
            if ($cartItem->owner_id == $owner_id) {
                $shipping_cost = getShippingCost($carts, $key, $carrier_id);
                $shipping += $shipping_cost;
            }
        }
        return $shipping;
    }
}

//return seller wise carrier list
if (!function_exists('seller_base_carrier_list')) {
    function seller_base_carrier_list($owner_id)
    {
        $carrier_list = array();
        $carts = Cart::where('user_id', auth()->user()->id)->get();
        if (count($carts) > 0) {
            $zone = $carts[0]['address'] ? Country::where('id', $carts[0]['address']['country_id'])->first()->zone_id : null;
            $carrier_query = Carrier::query();
            $carrier_query->whereIn('id', function ($query) use ($zone) {
                $query->select('carrier_id')->from('carrier_range_prices')
                    ->where('zone_id', $zone);
            })->orWhere('free_shipping', 1);
            $carrier_list = $carrier_query->active()->get();
        }
        return (new CarrierCollection($carrier_list))->extra($owner_id);
    }
}

function timezones()
{
    $now = new DateTimeImmutable();
    $zones = [];

    foreach (DateTimeZone::listIdentifiers() as $name) {
        $offset = $now->setTimezone(new DateTimeZone($name))->format('P');
        $zones["(UTC$offset) $name"] = $name;
    }

    return $zones;
}

if (!function_exists('app_timezone')) {
    function app_timezone()
    {
        return config('app.timezone');
    }
}

//return file uploaded via uploader
if (!function_exists('uploaded_asset')) {
    function uploaded_asset($id)
    {
        if (($asset = \App\Models\Upload::find($id)) != null) {
            return $asset->external_link == null ? my_asset($asset->file_name) : $asset->external_link;
        }
        return static_asset('assets/img/placeholder.jpg');
    }
}

if (!function_exists('my_asset')) {
    /**
     * Generate an asset path for the application.
     *
     * @param string $path
     * @param bool|null $secure
     * @return string
     */
    function my_asset($path, $secure = null)
    {
        if (env('FILESYSTEM_DRIVER') == 's3') {
            return Storage::disk('s3')->url($path);
        } else {
            return app('url')->asset('public/' . $path, $secure);
        }
    }
}

if (!function_exists('static_asset')) {
    /**
     * Generate an asset path for the application.
     *
     * @param string $path
     * @param bool|null $secure
     * @return string
     */
    function static_asset($path, $secure = null)
    {
        return app('url')->asset('public/' . $path, $secure);
    }
}


// if (!function_exists('isHttps')) {
//     function isHttps()
//     {
//         return !empty($_SERVER['HTTPS']) && ('on' == $_SERVER['HTTPS']);
//     }
// }

if (!function_exists('getBaseURL')) {
    function getBaseURL()
    {
        $request = request();

        return '//' . $request->getHttpHost() . rtrim($request->getBasePath(), '/') . '/';
    }
}


if (!function_exists('getFileBaseURL')) {
    function getFileBaseURL()
    {
        if (env('FILESYSTEM_DRIVER') == 's3') {
            return env('AWS_URL') . '/';
        } else {
            return getBaseURL() . 'public/';
        }
    }
}


if (!function_exists('isUnique')) {
    /**
     * Generate an asset path for the application.
     *
     * @param string $path
     * @param bool|null $secure
     * @return string
     */
    function isUnique($email)
    {
        $user = \App\Models\User::where('email', $email)->first();

        if ($user == null) {
            return '1'; // $user = null means we did not get any match with the email provided by the user inside the database
        } else {
            return '0';
        }
    }
}

if (!function_exists('get_setting')) {
    function get_setting($key, $default = null, $lang = false)
    {
        $settings = Cache::remember('business_settings', 86400, function () {
            return BusinessSetting::all();
        });

        if ($lang == false) {
            $setting = $settings->where('type', $key)->first();
        } else {
            $setting = $settings->where('type', $key)->where('lang', $lang)->first();
            $setting = !$setting ? $settings->where('type', $key)->first() : $setting;
        }
        return $setting == null ? $default : $setting->value;
    }
}

function hex2rgba($color, $opacity = false)
{
    $hex = ltrim((string) $color, '#');
    if (strlen($hex) === 3 && ctype_xdigit($hex)) {
        $hex = $hex[0] . $hex[0] . $hex[1] . $hex[1] . $hex[2] . $hex[2];
    }
    if (strlen($hex) !== 6 || !ctype_xdigit($hex)) {
        $hex = '000000';
    }

    $red = hexdec(substr($hex, 0, 2));
    $green = hexdec(substr($hex, 2, 2));
    $blue = hexdec(substr($hex, 4, 2));

    if ($opacity === false) {
        return "rgb($red, $green, $blue)";
    }

    $alpha = max(0, min(1, (float) $opacity));

    return "rgba($red, $green, $blue, $alpha)";
}

if (!function_exists('isAdmin')) {
    function isAdmin()
    {
        if (Auth::check() && (Auth::user()->user_type == 'admin' || Auth::user()->user_type == 'staff')) {
            return true;
        }
        return false;
    }
}

if (!function_exists('isSeller')) {
    function isSeller()
    {
        if (Auth::check() && Auth::user()->user_type == 'seller') {
            return true;
        }
        return false;
    }
}

if (!function_exists('isCustomer')) {
    function isCustomer()
    {
        if (Auth::check() && Auth::user()->user_type == 'customer') {
            return true;
        }
        return false;
    }
}

if (!function_exists('formatBytes')) {
    function formatBytes($bytes, $precision = 2)
    {
        $units = array('B', 'KB', 'MB', 'GB', 'TB');

        $bytes = max($bytes, 0);
        $pow = floor(($bytes ? log($bytes) : 0) / log(1024));
        $pow = min($pow, count($units) - 1);

        // Uncomment one of the following alternatives
        $bytes /= pow(1024, $pow);
        // $bytes /= (1 << (10 * $pow));

        return round($bytes, $precision) . ' ' . $units[$pow];
    }
}

// duplicates m$ excel's ceiling function
if (!function_exists('ceiling')) {
    function ceiling($number, $significance = 1)
    {
        return (is_numeric($number) && is_numeric($significance)) ? (ceil($number / $significance) * $significance) : false;
    }
}

//for api
if (!function_exists('get_images_path')) {
    function get_images_path($given_ids, $with_trashed = false)
    {
        $paths = [];
        foreach (explode(',', $given_ids) as $id) {
            $paths[] = uploaded_asset($id);
        }

        return $paths;
    }
}

//for api
if (!function_exists('checkout_done')) {
    function checkout_done($combined_order_id, $payment)
    {
        $combined_order = CombinedOrder::find($combined_order_id);

        foreach ($combined_order->orders as $key => $order) {
            $order->payment_status = 'paid';
            $order->payment_details = $payment;
            $order->save();

            try {
                NotificationUtility::sendOrderPlacedNotification($order);
                calculateCommissionAffilationClubPoint($order);
            } catch (\Exception $e) {
            }
        }
    }
}

//for api
if (!function_exists('wallet_payment_done')) {
    function wallet_payment_done($user_id, $amount, $payment_method, $payment_details)
    {
        $user = \App\Models\User::find($user_id);
        $user->balance = $user->balance + $amount;
        $user->save();

        $wallet = new Wallet;
        $wallet->user_id = $user->id;
        $wallet->amount = $amount;
        $wallet->payment_method = $payment_method;
        $wallet->payment_details = $payment_details;
        $wallet->save();
    }
}

if (!function_exists('purchase_payment_done')) {
    function purchase_payment_done($user_id, $package_id)
    {
        $user = User::findOrFail($user_id);
        $user->customer_package_id = $package_id;
        $customer_package = CustomerPackage::findOrFail($package_id);
        $user->remaining_uploads += $customer_package->product_upload;
        $user->save();

        return 'success';
    }
}

if (!function_exists('seller_purchase_payment_done')) {
    function seller_purchase_payment_done($user_id, $seller_package_id, $amount, $payment_method, $payment_details)
    {
        $seller = Shop::where('user_id', $user_id)->first();
        $seller->seller_package_id = $seller_package_id;
        $seller_package = SellerPackage::findOrFail($seller_package_id);
        $seller->product_upload_limit = $seller_package->product_upload_limit;
        $seller->package_invalid_at = date('Y-m-d', strtotime($seller->package_invalid_at . ' +' . $seller_package->duration . 'days'));
        $seller->save();

        $seller_package = new SellerPackagePayment();
        $seller_package->user_id = $user_id;
        $seller_package->seller_package_id = $seller_package_id;
        $seller_package->payment_method = $payment_method;
        $seller_package->payment_details = $payment_details;
        $seller_package->approval = 1;
        $seller_package->offline_payment = 2;
        $seller_package->save();
    }
}

if (!function_exists('customer_purchase_payment_done')) {
    function customer_purchase_payment_done($user_id, $customer_package_id)
    {
        $user = User::findOrFail($user_id);
        $user->customer_package_id = $customer_package_id;
        $customer_package = CustomerPackage::findOrFail($customer_package_id);
        $user->remaining_uploads += $customer_package->product_upload;
        $user->save();
    }
}

if (!function_exists('product_restock')) {
    function product_restock($orderDetail)
    {
        $variant = $orderDetail->variation;
        if ($orderDetail->variation == null) {
            $variant = '';
        }

        $product_stock = ProductStock::where('product_id', $orderDetail->product_id)
            ->where('variant', $variant)
            ->first();

        if ($product_stock != null) {
            $product_stock->qty += $orderDetail->quantity;
            $product_stock->save();
        }
    }
}

//Commission Calculation
if (!function_exists('calculateCommissionAffilationClubPoint')) {
    function calculateCommissionAffilationClubPoint($order)
    {
        (new CommissionController)->calculateCommission($order);

        if (addon_is_activated('affiliate_system')) {
            (new AffiliateController)->processAffiliatePoints($order);
        }

        if (addon_is_activated('club_point')) {
            if ($order->user != null) {
                (new ClubPointController)->processClubPoints($order);
            }
        }

        $order->commission_calculated = 1;
        $order->save();
    }
}

// Addon Activation Check
if (!function_exists('addon_is_activated')) {
    function addon_is_activated($identifier, $default = null)
    {
        $addons = Cache::remember('addons', 86400, function () {
            return Addon::all();
        });

        $activation = $addons->where('unique_identifier', $identifier)->where('activated', 1)->first();
        return $activation == null ? false : true;
    }
}

// Addon Activation Check
if (!function_exists('seller_package_validity_check')) {
    function seller_package_validity_check($user_id = null)
    {
        $user = $user_id == null ? \App\Models\User::find(Auth::user()->id) : \App\Models\User::find($user_id);
        $shop = $user->shop;
        $package_validation = false;
        if (
            $shop->product_upload_limit > $shop->user->products()->count()
            && $shop->package_invalid_at != null
            && Carbon::now()->diffInDays(Carbon::parse($shop->package_invalid_at), false) >= 0
        ) {
            $package_validation = true;
        }

        return $package_validation;
        // Ture = Seller package is valid and seller has the product upload limit
        // False = Seller package is invalid or seller product upload limit exists.
    }
}

// Get URL params
if (!function_exists('get_url_params')) {
    function get_url_params($url, $key)
    {
        $query_str = parse_url($url, PHP_URL_QUERY);
        parse_str($query_str, $query_params);

        return $query_params[$key] ?? '';
    }
}


if (!function_exists('productShipment')) {
    function productShipment($order, $address)
    {

        //    try {
        $reference = config('Constants.dhl.reference');
        $shipment = new \Mtc\Dhl\Entity\EU\ShipmentRequest();
        $shipment->SiteID = config('Constants.dhl.id_test');
        $shipment->Password = config('Constants.dhl.pass_test');
        $shipment->MessageTime = Carbon::now()->format(Carbon::ATOM);
        $shipment->MessageReference = substr($reference, 0, 30);
        $shipment->LanguageCode = 'en';
        $shipment->PiecesEnabled = 'Y';

        $shipment->Reference->ReferenceID = $address->user->id . '-' . $order->id;

        //    $shipment->Billing->PaymentAccountNumber = config('Constants.dhl.shipperAccountNumber');

        $shipment->Billing->ShipperAccountNumber = config('Constants.dhl.shipperAccountNumber');
        $shipment->Billing->ShippingPaymentType = 'S';
        $shipment->Billing->BillingAccountNumber = config('Constants.dhl.BillingAccountNumber');


        if (!Country::isEu($address->country->code)) {
            $shipment->Billing->DutyPaymentType = 'R';
        }

        $contact_name = $address->user->name;
        $shipment->Consignee->CompanyName = $address->address_name ?? '--';
        $shipment->Consignee->Contact->PersonName = $address->user->name;
        // $shipment->Consignee->addAddressLine(substr($address->street . '-' . $address->floor ?? 1 . '-' . $address->apartment_number ?? 1, 0, 35));
        $shipment->Consignee->AddressLine1 = (substr($address->street . '-' . $address->floor ?? 1 . '-' . $address->apartment_number ?? 1, 0, 35));
        $shipment->Consignee->AddressLine2 = (substr($address->street . '-' . $address->floor ?? 1 . '-' . $address->apartment_number ?? 1, 0, 35));

        $shipment->Consignee->City = $address->city->name_en;
        $shipment->Consignee->PostalCode = $address->postal_code;
        $shipment->Consignee->Division = $address->city->name_en;
        $shipment->Consignee->CountryCode = Str::upper($address->country->code);
        $shipment->Consignee->CountryName = $address->country->name_en;
        $shipment->Consignee->Contact->PhoneNumber = $address->phone;
        $shipment->Consignee->Contact->Email = $order->user->email;
        $shipment->Consignee->Contact->PhoneExtension = '+90';
        $shipment->Consignee->Contact->FaxNumber = '';
        $shipment->Consignee->Contact->Telex = '';

        $shipment->RegionCode = 'EU'; //TODO:dont forget


        // $order_value = $order->orderDetails->sum('total_price') + $order->shipment_cost;
        $order_value = 100.0; //TODO
        $shipment->Dutiable->DeclaredValue = $order_value;
        $shipment->Dutiable->DeclaredCurrency = 'GBP';
        $shipment->Dutiable->TermsOfTrade = 'DDP';


        $shipment->Shipper->ShipperID = config('Constants.dhl.id');
        $shipment->Shipper->RegisteredAccount = config('Constants.dhl.shipperAccountNumber');
        $shipment->Shipper->CompanyName = config('Constants.dhl.CompanyName');
        // $shipment->Shipper->addAddressLine(config('Constants.dhl.CountryNameEn') . '-' . config('Constants.dhl.State') . '-' . config('Constants.dhl.PhoneNumber'));
        $shipment->Shipper->AddressLine1 = (config('Constants.dhl.CountryNameEn') . '-' . config('Constants.dhl.State') . '-' . config('Constants.dhl.PhoneNumber'));
        $shipment->Shipper->AddressLine2 = (config('Constants.dhl.CountryNameEn') . '-' . config('Constants.dhl.State') . '-' . config('Constants.dhl.PhoneNumber'));
        $shipment->Shipper->City = config('Constants.dhl.CityCode');
        $shipment->Shipper->PostalCode = config('Constants.dhl.postalCode');
        $shipment->Shipper->CountryCode = config('Constants.dhl.CountryCode');
        $shipment->Shipper->CountryName = config('Constants.dhl.CountryNameEn');

        $shipment->Shipper->Contact->PersonName = config('Constants.dhl.PersonName');
        $shipment->Shipper->Contact->PhoneNumber = config('Constants.dhl.PhoneNumber');
        $shipment->Shipper->Contact->Email = config('Constants.dhl.Email');
        $shipment->Shipper->Contact->PhoneExtension = '+90';
        $shipment->Shipper->Contact->FaxNumber = '';
        $shipment->Shipper->Contact->Telex = '';

        // $shipment->ShipmentDetails->GlobalProductCode = $order->global_product_code;
        $shipment->ShipmentDetails->GlobalProductCode = "P";
        $shipment->ShipmentDetails->LocalProductCode = "P";
        // $shipment->ShipmentDetails->LocalProductCode = $order->local_product_code;
        if (Country::isEu($address->country->code) === false) {
            $shipment->ShipmentDetails->DoorTo = 'DD';
        }


        $shipment->ShipmentDetails->Contents = 'Books Shipment for gwthani';
        $shipment->ShipmentDetails->CurrencyCode = config('Constants.dhl.CurrencyCode');
        $shipment->ShipmentDetails->WeightUnit = 'K'; //TODO: I put KG but it not work
        $shipment->ShipmentDetails->Weight = calculateWeight($order->orderDetails) / 1000;
        $shipment->ShipmentDetails->Date = Carbon::now()->format('Y-m-d');
        $shipment->ShipmentDetails->DimensionUnit = 'C';  //TODO: I put KG but it not work
        $shipment->ShipmentDetails->InsuredAmount = $order->insurance_total ?? 0;
        $shipment->ShipmentDetails->PackageType = $order->package_type ?? 'PA';
        $shipment->ShipmentDetails->IsDutiable = Country::isEu($address->country->code) ? 'Y' : 'N';


        $shipment->ShipmentDetails->AdditionalProtection = new \Mtc\Dhl\Datatype\EU\AdditionalProtection();
        $shipment->ShipmentDetails->DOSFlag = 'N';
        $shipment->ShipmentDetails->CustData = config('Constants.dhl.PersonName');
        // $shipment->ShipmentDetails->ShipmentCharges = $order->orderDetails()->sum('shipping_cost');

        // Information about Packages in shipment
        $shipment->ShipmentDetails->NumberOfPieces = count($order->orderDetails);
        foreach ($order->orderDetails as $package_id => $package) {
            $piece = new \Mtc\Dhl\Datatype\EU\Piece();
            $piece->PieceID = $order->user->id . $order->id . $package_id;
            $piece->PackageType = $order->package_type ?? 'CP';
            $piece->Weight = $package->product->weight / 1000;
            $piece->DimWeight = $package->product->weight / 1000;
            $shipment->ShipmentDetails->addPiece($piece);
        }
        $shipment->EProcShip = 'N';
        $shipment->LabelImageFormat = 'PDF';
        $shipment->Label->LabelTemplate = '8X4_PDF';


        $shipment->SoftwareName = 'DHL';
        $shipment->SoftwareVersion = '3.0';

        $client = new \Mtc\Dhl\Client\Web('staging');

        $xml = $client->call($shipment);

        $resultRequest = simplexml_load_string($xml);
        echo ($xml);


        if (!isset($resultRequest->Note)) {
            return null;
        }


        $result = json_decode(json_encode((array)$resultRequest), TRUE);


        return $result;

        //    } catch (Exception $exception) {
        //        return false;
        //    }
    }
}

function testDhlParcel($order, $address)
{
    $dhlparcel = new \Mvdnbrk\DhlParcel\Client();
    $dhlparcel->setUserId(env('DHL_API_KEY'));
    $dhlparcel->setApiKey(env('DHL_API_SECRET'));
    // $dhlparcel->setAccountId('123456'); //optional
    $parcel = new \Mvdnbrk\DhlParcel\Resources\Parcel([
        'reference' => 'your own reference for the parcel (optional)',
        'recipient' => [
            'first_name' => 'John',
            'last_name' => 'Doe',
            'street' => 'Poststraat',
            'number' => '1',
            'number_suffix' => 'A',
            'postal_code' => '1234AA',
            'city' => 'Amsterdam',
            'cc' => 'NL',
        ],
        'sender' => [
            'company_name' => 'Your Company Name',
            'street' => 'Pakketstraat',
            'additional_address_line' => 'Industrie 9999',
            'number' => '99',
            'postal_code' => '9999AA',
            'city' => 'Amsterdam',
            'cc' => 'NL',
        ],
        // Optional. This will be set as the default.
        'pieces' => [
            [
                'parcel_type' => \Mvdnbrk\DhlParcel\Resources\Piece::PARCEL_TYPE_SMALL,
                'quantity' => 1,
            ],
        ],
    ]);
    $shipment = $dhlparcel->shipments->create($parcel);

    $shipment->id;
    // For shipments with multiple pieces:
    $shipment->pieces->each(function ($item) {
        $item->label_id;
        $item->barcode;
    });
    // For a shipment with one single piece:
    $shipment->label_id;
    $shipment->barcode;
    $dhlparcel->labels->get($shipment->label_id);
    $dhlparcel->labels->get($shipment);
    echo ($shipment);
}

function calculateWeight($orderDetails)
{
    $weight = 0.0;
    foreach ($orderDetails as $orderDetail) {
        $weight += $orderDetail->product->weight;
    }

    return $weight;
}

function productQuote($books, $address)
{
    $reference = config('Constants.dhl.reference');
    $sample = new \Mtc\Dhl\Entity\AM\GetQuote();
    $sample->SiteID = config('Constants.dhl.id');
    $sample->Password = config('Constants.dhl.pass');
    $sample->MessageTime = Carbon::now()->format(Carbon::ATOM);
    $sample->MessageReference = substr($reference, 0, 30);

    $sample->BkgDetails->Date = date('Y-m-d');
    $sample->BkgDetails->PaymentCountryCode = config('Constants.dhl.CountryCode'); //the currency code it must in 2 digit from iso
    $sample->BkgDetails->DimensionUnit = 'CM'; //the dimension of the books
    $sample->BkgDetails->WeightUnit = 'KG'; //the Weight symbol of the books
    $sample->BkgDetails->ReadyTime = 'PT10H21M'; // ??
    $sample->BkgDetails->ReadyTimeGMTOffset = '+01:00'; // ??
    $sample->BkgDetails->PaymentAccountNumber = config('Constants.dhl.BillingAccountNumber');
    $sample->BkgDetails->NumberOfPieces = sizeof($books);

    $dimensions = [
        "Weight" => 0,
        "Width" => 0,
        "Depth" => 0,
        "Height" => 0,
        "TotalWeight" => 0
    ];

    foreach ($books as $index => $book) {


        // $piece = new PieceType();
        $piece = new DHL\Datatype\AM\PieceType();
        $piece->PieceID = $index + 1;
        $piece->PackageTypeCode = 'BOX'; //new field
        $piece->Height = $book->shipping_length ?? 1.0;
        $piece->Depth = $book->shipping_depth ?? 1.0;
        $piece->Width = $book->shipping_width ?? 1.0;
        $piece->Weight = round(($book->weight / 1000), 3) ?? 1.0; //Convert from G to KG
        $dimensions['Height'] = $piece->Height > $dimensions['Height'] ? $piece->Height : $dimensions['Height'];
        $dimensions['Depth'] = $piece->Depth > $dimensions['Depth'] ? $piece->Depth : $dimensions['Depth'];
        $dimensions['Width'] = $piece->Width > $dimensions['Width'] ? $piece->Width : $dimensions['Width'];
        $dimensions['Weight'] = $piece->Weight > $dimensions['Weight'] ? $piece->Weight : $dimensions['Weight'];
        $dimensions['TotalWeight'] += $dimensions['Weight'];
        $sample->BkgDetails->addPiece($piece);
    }

    $sample->BkgDetails->MaxPieceHeight = round($dimensions['Height'], 3);
    $sample->BkgDetails->MaxPieceDepth = round($dimensions['Depth'], 3);
    $sample->BkgDetails->MaxPieceWidth = round($dimensions['Width'], 3);
    $sample->BkgDetails->MaxPieceWeight = round($dimensions['Weight'], 3);
    $sample->BkgDetails->ShipmentWeight = round($dimensions['TotalWeight'], 3);

    $sample->From->CountryCode = config('Constants.dhl.CountryCode');
    $sample->From->Postalcode = config('Constants.dhl.postalCode');

    $sample->To->City = $address->city->name_en;
    $sample->To->Postalcode = $sample->To->Postalcode = $address->postal_code;
    $sample->To->CountryCode = \Illuminate\Support\Str::upper($address->country->code);
    $sample->BkgDetails->IsDutiable = Country::isEu($address->country->code) ? 'N' : 'Y';

    if (!Country::isEu($address->country->code)) {
        $sample->Dutiable->DeclaredValue = calculatePriceExchange(getBasketBooksTotalDiscount($books), config('Constants.dhl.CurrencyCode'));
        //        $sample->Dutiable->DeclaredValue = getBasketBooksTotalDiscount($books);
        $sample->Dutiable->DeclaredCurrency = config('Constants.dhl.CurrencyCode');
    }

    $client = new \Mtc\Dhl\Client\Web('staging');

    $xml = $client->call($sample);

    $resultRequest = simplexml_load_string($xml);
    return $resultRequest;
    // dd($resultRequest);
    if (isset($resultRequest->Response->Status->Condition->ConditionCode) && $resultRequest->Response->Status->Condition->ConditionCode  == 111) {
        return 'error';
    }
    if (!empty($resultRequest->Response)) {
        return null;
    }

    if (empty($resultRequest->GetQuoteResponse)) {
        return null;
    }

    if (empty($resultRequest->GetQuoteResponse->BkgDetails)) {
        return null;
    }

    if (empty($resultRequest->GetQuoteResponse->BkgDetails->QtdShp)) {
        return null;
    }


    $qtdShp = json_decode(json_encode((array)$resultRequest->GetQuoteResponse->BkgDetails), TRUE);


    if (count($qtdShp['QtdShp']) > 6) {
        $arrayData = array();
        $arrayData[0] = $qtdShp['QtdShp'];
        $qtdShp = $arrayData;
    }


    $result = (new QuoteCollection($qtdShp['QtdShp']))->toArray(null);

    $result['quotes'] = $result['quotes']->filter();
    $result['quotes'] = array_values($result['quotes']->toArray());

    return $result;
}


function productShipment($order, $address)
{

    //    try {
    $reference = config('config.dhl.reference');
    $shipment = new \Mtc\Dhl\Entity\GB\ShipmentRequest();
    $shipment->SiteID = config('config.dhl.id');
    $shipment->Password = config('config.dhl.pass');
    $shipment->MessageTime = Carbon::now()->format(Carbon::ATOM);
    $shipment->MessageReference = substr($reference, 0, 30);
    $shipment->LanguageCode = 'en';
    $shipment->PiecesEnabled = 'Y';

    $shipment->Reference->ReferenceID = $address->customer->id . '-' . $order->id;

    //    $shipment->Billing->PaymentAccountNumber = config('config.dhl.shipperAccountNumber');

    $shipment->Billing->ShipperAccountNumber = config('config.dhl.shipperAccountNumber');
    $shipment->Billing->ShippingPaymentType = 'S';
    $shipment->Billing->BillingAccountNumber = config('config.dhl.BillingAccountNumber');


    if (!Country::isEu($address->country->code)) {
        $shipment->Billing->DutyPaymentType = 'R';
    }

    $contact_name = $address->customer->first_name . ' ' . $address->customer->last_name;
    $shipment->Consignee->CompanyName = $address->address_name ?? '--';
    $shipment->Consignee->Contact->PersonName = $address->customer->first_name . ' ' . $address->customer->last_name;
    $shipment->Consignee->addAddressLine(substr($address->street . '-' . $address->floor . '-' . $address->apartment_number, 0, 35));

    $shipment->Consignee->City = $address->city->name_en;
    $shipment->Consignee->PostalCode = $address->postal_code;
    $shipment->Consignee->Division = $address->city->name_en;
    $shipment->Consignee->CountryCode = \Illuminate\Support\Str::upper($address->country->code);
    $shipment->Consignee->CountryName = $address->country->name_en;
    $shipment->Consignee->Contact->PhoneNumber = $address->phone;
    $shipment->Consignee->Contact->Email = $order->customer->email;
    $shipment->Consignee->Contact->PhoneExtension = '+90';
    $shipment->Consignee->Contact->FaxNumber = '';
    $shipment->Consignee->Contact->Telex = '';

    $shipment->RegionCode = 'AP'; //TODO:dont forget


    $order_value = $order->books->sum('total_price') + $order->shipment_cost;
    $shipment->Dutiable->DeclaredValue = $order_value;
    $shipment->Dutiable->DeclaredCurrency = 'USD';
    $shipment->Dutiable->TermsOfTrade = 'DDP';


    $shipment->Shipper->ShipperID = config('config.dhl.id');
    $shipment->Shipper->RegisteredAccount = config('config.dhl.shipperAccountNumber');
    $shipment->Shipper->CompanyName = config('config.dhl.CompanyName');
    $shipment->Shipper->addAddressLine(config('config.dhl.CountryNameEn') . '-' . config('config.dhl.State') . '-' . config('config.dhl.PhoneNumber'));
    $shipment->Shipper->City = config('config.dhl.CityCode');
    $shipment->Shipper->PostalCode = config('config.dhl.postalCode');
    $shipment->Shipper->CountryCode = config('config.dhl.CountryCode');
    $shipment->Shipper->CountryName = config('config.dhl.CountryNameEn');

    $shipment->Shipper->Contact->PersonName = config('config.dhl.PersonName');
    $shipment->Shipper->Contact->PhoneNumber = config('config.dhl.PhoneNumber');
    $shipment->Shipper->Contact->Email = config('config.dhl.Email');
    $shipment->Shipper->Contact->PhoneExtension = '+90';
    $shipment->Shipper->Contact->FaxNumber = '';
    $shipment->Shipper->Contact->Telex = '';

    $shipment->ShipmentDetails->GlobalProductCode = $order->global_product_code;
    $shipment->ShipmentDetails->LocalProductCode = $order->local_product_code;
    if (Country::isEu($address->country->code) === false) {
        $shipment->ShipmentDetails->DoorTo = 'DD';
    }


    $shipment->ShipmentDetails->Contents = 'Books Shipment for gwthani';
    $shipment->ShipmentDetails->CurrencyCode = config('config.dhl.CurrencyCode');
    $shipment->ShipmentDetails->WeightUnit = 'K'; //TODO: I put KG but it not work
    $shipment->ShipmentDetails->Weight = calculateWeight($order->books) / 1000;
    $shipment->ShipmentDetails->Date = Carbon::now()->format('Y-m-d');
    $shipment->ShipmentDetails->DimensionUnit = 'C';  //TODO: I put KG but it not work
    $shipment->ShipmentDetails->InsuredAmount = $order->insurance_total ?? 0;
    $shipment->ShipmentDetails->PackageType = $order->package_type ?? 'PA';
    $shipment->ShipmentDetails->IsDutiable = Country::isEu($address->country->code) ? 'Y' : 'N';


    $shipment->ShipmentDetails->AdditionalProtection = new \Mtc\Dhl\Datatype\GB\AdditionalProtection();
    $shipment->ShipmentDetails->DOSFlag = 'N';
    $shipment->ShipmentDetails->CustData = config('config.dhl.PersonName');
    // $shipment->ShipmentDetails->ShipmentCharges = $order->shipment_cost;

    // Information about Packages in shipment
    $shipment->ShipmentDetails->NumberOfPieces = count($order->books);
    foreach ($order->books as $package_id => $package) {
        $piece = new \Mtc\Dhl\Datatype\GB\Piece();
        $piece->PieceID = $order->customer->id . $order->id . $package_id;
        $piece->PackageType = $order->package_type ?? 'CP';
        $piece->Weight = $package->book->weight / 1000;
        $piece->DimWeight = $package->book->weight / 1000;
        $shipment->ShipmentDetails->addPiece($piece);
    }
    $shipment->EProcShip = 'N';
    $shipment->LabelImageFormat = 'PDF';
    $shipment->Label->LabelTemplate = '8X4_PDF';

    $shipment->SoftwareName = 'XMLPI';
    $shipment->SoftwareVersion = '3.0';

    $client = new \Mtc\Dhl\Client\Web('production');

    $xml = $client->call($shipment);

    $resultRequest = simplexml_load_string($xml);

    if (!isset($resultRequest->Note)) {
        return null;
    }

    $result = json_decode(json_encode((array)$resultRequest), TRUE);

    return $result;

    //    } catch (Exception $exception) {
    //        return false;
    //    }
}

function calculatePriceExchange($price, $from = null, $to = null)
{


    if ($from && $to) {
        $currencySetting = CurrencyValue::where('from', $from)->where('to', $to)->first();

        return round($price * $currencySetting->rate, 1);
    }


    $currencySession = Session::get('currency_code');

    if (is_null($currencySession)) {
        $currencySession = PaymentCurrency::DOLLAR;
        Session::put('currency_code', PaymentCurrency::DOLLAR);
    }

    //    dump($currencySession);
    //    dump(PaymentCurrency::DOLLAR);
    //    die();


    if ($currencySession != PaymentCurrency::DOLLAR) {

        $currencySetting = CurrencyValue::where('from', PaymentCurrency::DOLLAR)->where('to', $currencySession)->first();

        if (is_null($currencySetting)) {
            getCurrencies();

            $currencySetting = CurrencyValue::where('from', PaymentCurrency::DOLLAR)->where('to', $currencySession)->first();
        }
        //return round($price * $currencySetting->rate, 1);
        return $price * $currencySetting->rate;
    } else {
        //return round($price, 1);

        return $price;
    }
}

function getBasketBooksTotalDiscount($books)
{

    $totalDiscount = 0.0;
    foreach ($books as $book) {
        $totalDiscount += discountCalculate($book, $book->pivot->book_type) * $book->pivot->amount;
    }

    return $totalDiscount;
}

function createDHLShipment()
{
    $api_key = "hG1nahZJKqHmPM23qqIqdX913d9jWzfn";
    $user_id = "57810";
    $dhlparcel = new \Mvdnbrk\DhlParcel\Client();

    $dhlparcel->setUserId($user_id);
    $dhlparcel->setApiKey($api_key);
    $parcel = new \Mvdnbrk\DhlParcel\Resources\Parcel([
        'reference' => 'TEST1234',
        'recipient' => [
            'first_name' => 'John',
            'last_name' => 'Doe',
            'street' => 'Poststraat',
            'number' => '1',
            'number_suffix' => 'A',
            'postal_code' => '1234AA',
            'city' => 'Amsterdam',
            'cc' => 'NL',
        ],
        'sender' => [
            'company_name' => 'Rana Secret',
            'street' => 'Pakketstraat',
            'additional_address_line' => 'Industrie 9999',
            'number' => '99',
            'postal_code' => '9999AA',
            'city' => 'Amsterdam',
            'cc' => 'NL',
        ],
        // Optional. This will be set as the default.
        'pieces' => [
            [
                'parcel_type' => \Mvdnbrk\DhlParcel\Resources\Piece::PARCEL_TYPE_SMALL,
                'quantity' => 1,
            ],
        ],
    ]);
    $shipment = $dhlparcel->shipments->create($parcel);

    $shipment->id;
    // For shipments with multiple pieces:
    // $shipment->pieces->each(function ($item) {
    //     $item->label_id;
    //     $item->barcode;
    // });
    // For a shipment with one single piece:
    $shipment->label_id;
    $shipment->barcode;
    return $dhlparcel->labels->get($shipment->label_id);
}

function testDhl()
{
    $api_key = "hG1nahZJKqHmPM23qqIqdX913d9jWzfn";
    $production_url = "https://api-eu.dhl.com/parcel/de/shipping/v2/orders";
    $production_auth = base64_encode('rana3322:Rana3322463$3322463');
    $production_billingNumber = "53000992750101";
    $sandbox_url = "https://api-sandbox.dhl.com/parcel/de/shipping/v2/orders";
    $sandbox_auth = base64_encode('sandy_sandbox:pass');
    $sandbox_billingNumber = "33333333330102";
    $curl = curl_init();

    curl_setopt_array($curl, array(
        CURLOPT_URL => $sandbox_url,
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_ENCODING => '',
        CURLOPT_MAXREDIRS => 10,
        CURLOPT_TIMEOUT => 0,
        CURLOPT_FOLLOWLOCATION => true,
        CURLOPT_HTTP_VERSION => CURL_HTTP_VERSION_1_1,
        CURLOPT_CUSTOMREQUEST => 'POST',
        CURLOPT_POSTFIELDS => '{
        "profile": "STANDARD_GRUPPENPROFIL",
        "shipments": [
            {
                "product": "V01PAK",
                "billingNumber": "33333333330102",
                "refNo": "Order No. 1234",
                "shipper": {
                    "name1": "Rana Secret",
                    "addressStreet": " jessner Strasse. 25",
                    "additionalAddressInformation1": "0EG , Right side",
                    "postalCode": "10247",
                    "city": "Berlin",
                    "country": "DEU",
                    "email": "ranasecretgroup@gmail.com",
                    "phone": "+4915754392521"
                },
                "consignee": {
                    "name1": "Maria Musterfrau",
                    "addressStreet": "Kurt-Schumacher-Str. 20",
                    "additionalAddressInformation1": "Apartment 107",
                    "postalCode": "53113",
                    "city": "Bonn",
                    "country": "DEU",
                    "email": "maria@musterfrau.de",
                    "phone": "+49 987654321"
                },
                "details": {
                    "dim": {
                        "uom": "mm",
                        "height": 100,
                        "length": 200,
                        "width": 150
                    },
                    "weight": {
                        "uom": "g",
                        "value": 500
                    }
                }
            }
        ]
    }',
        CURLOPT_HTTPHEADER => array(
            // 'dhl-api-key: add your specific dhl-api-key',
            'Content-Type: application/json',
            'Accept-Language: en',
            "Authorization: Basic $sandbox_auth",
            "dhl-api-key: $api_key"
        ),
    ));

    $response = json_decode(curl_exec($curl));
    curl_close($curl);
    if ($response->status->statusCode == 200 && isset($response->items)) {
        $pdfData = base64_decode($response->items[0]->label->b64);
        $fileName = strtotime(now()) . '-' . $response->items[0]->shipmentNo . '.pdf';
        $dir = public_path('uploads/all/dhl');
        $full_path = "$dir/$fileName";
        file_put_contents($full_path, $pdfData);
        echo 'done';
    } else {
        echo "No label found in the response.";
    }
    return $response;
}

function getIso3CountryCode($iso2)
{
    $codes = [
        'AF' => 'AFG',
        'AX' => 'ALA',
        'AL' => 'ALB',
        'DZ' => 'DZA',
        'AS' => 'ASM',
        'AD' => "AND",
        'AO' => 'AGO',
        'AI' => 'AIA',
        'AQ' => 'ATA',
        'AG' => 'ATG',
        'AR' => 'ARG',
        'AM' => 'ARM',
        'AW' => 'ABW',
        'AU' => 'AUS',
        'AT' => 'AUT',
        'AZ' => 'AZE',
        'BS' => 'BHS',
        'BH' => 'BHR',
        'BD' => 'BGD',
        'BB' => 'BRB',
        'BY' => 'BLR',
        'BE' => 'BEL',
        'BZ' => 'BLZ',
        'BJ' => 'BEN',
        'BM' => 'BMU',
        'BT' => 'BTN',
        'BO' => 'BOL',
        'BQ' => 'BES',
        'BA' => 'BIH',
        'BW' => 'BWA',
        'BV' => 'BVT',
        'BR' => 'BRA',
        'IO' => 'IOT',
        'BN' => 'BRN',
        'BG' => 'BGR',
        'BF' => 'BFA',
        'BI' => 'BDI',
        'CV' => 'CPV',
        'KH' => 'KHM',
        'CM' => 'CMR',
        'CA' => 'CAN',
        'KY' => 'CYM',
        'CF' => 'CAF',
        'TD' => 'TCD',
        'CL' => 'CHL',
        'CN' => 'CHN',
        'CX' => 'CXR',
        'CC' => 'CCK',
        'CO' => 'COL',
        'KM' => 'COM',
        'CG' => 'COG',
        'CD' => 'COD',
        'CK' => 'COK',
        'CR' => 'CRI',
        'CI' => 'CIV',
        'HR' => 'HRV',
        'CU' => 'CUB',
        'CW' => 'CUW',
        'CY' => 'CYP',
        'CZ' => 'CZE',
        'DK' => 'DNK',
        'DJ' => 'DJI',
        'DM' => 'DMA',
        'DO' => 'DOM',
        'EC' => 'ECU',
        'EG' => 'EGY',
        'SV' => 'SLV',
        'GQ' => 'GNQ',
        'ER' => 'ERI',
        'EE' => 'EST',
        'SZ' => 'SWZ',
        'ET' => 'ETH',
        'FK' => 'FLK',
        'FO' => 'FRO',
        'FJ' => 'FJI',
        'FI' => 'FIN',
        'FR' => 'FRA',
        'GF' => 'GUF',
        'PF' => 'PYF',
        'TF' => 'ATF',
        'GA' => 'GAB',
        'GM' => 'GMB',
        'GE' => 'GEO',
        'DE' => 'DEU',
        'GH' => 'GHA',
        'GI' => 'GIB',
        'GR' => 'GRC',
        'GL' => 'GRL',
        'GD' => 'GRD',
        'GP' => 'GLP',
        'GU' => 'GUM',
        'GT' => 'GTM',
        'GG' => 'GGY',
        'GN' => 'GIN',
        'GW' => 'GNB',
        'GY' => 'GUY',
        'HT' => 'HTI',
        'HM' => 'HMD',
        'VA' => 'VAT',
        'HN' => 'HND',
        'HK' => 'HKG',
        'HU' => 'HUN',
        'IS' => 'ISL',
        'IN' => 'IND',
        'ID' => 'IDN',
        'IR' => 'IRN',
        'IQ' => 'IRQ',
        'IE' => 'IRL',
        'IM' => 'IMN',
        'IL' => 'ISR',
        'IT' => 'ITA',
        'JM' => 'JAM',
        'JP' => 'JPN',
        'JE' => 'JEY',
        'JO' => 'JOR',
        'KZ' => 'KAZ',
        'KE' => 'KEN',
        'KI' => 'KIR',
        'KP' => 'PRK',
        'KR' => 'KOR',
        'KW' => 'KWT',
        'KG' => 'KGZ',
        'LA' => 'LAO',
        'LV' => 'LVA',
        'LB' => 'LBN',
        'LS' => 'LSO',
        'LR' => 'LBR',
        'LY' => 'LBY',
        'LI' => 'LIE',
        'LT' => 'LTU',
        'LU' => 'LUX',
        'MO' => 'MAC',
        'MG' => 'MDG',
        'MW' => 'MWI',
        'MY' => 'MYS',
        'MV' => 'MDV',
        'ML' => 'MLI',
        'MT' => 'MLT',
        'MH' => 'MHL',
        'MQ' => 'MTQ',
        'MR' => 'MRT',
        'MU' => 'MUS',
        'YT' => 'MYT',
        'MX' => 'MEX',
        'FM' => 'FSM',
        'MD' => 'MDA',
        'MC' => 'MCO',
        'MN' => 'MNG',
        'ME' => 'MNE',
        'MS' => 'MSR',
        'MA' => 'MAR',
        'MZ' => 'MOZ',
        'MM' => 'MMR',
        'NA' => 'NAM',
        'NR' => 'NRU',
        'NP' => 'NPL',
        'NL' => 'NLD',
        'NC' => 'NCL',
        'NZ' => 'NZL',
        'NI' => 'NIC',
        'NE' => 'NER',
        'NG' => 'NGA',
        'NU' => 'NIU',
        'NF' => 'NFK',
        'MK' => 'MKD',
        'MP' => 'MNP',
        'NO' => 'NOR',
        'OM' => 'OMN',
        'PK' => 'PAK',
        'PW' => 'PLW',
        'PS' => 'PSE',
        'PA' => 'PAN',
        'PG' => 'PNG',
        'PY' => 'PRY',
        'PE' => 'PER',
        'PH' => 'PHL',
        'PN' => 'PCN',
        'PL' => 'POL',
        'PT' => 'PRT',
        'PR' => 'PRI',
        'QA' => 'QAT',
        'RE' => 'REU',
        'RO' => 'ROU',
        'RU' => 'RUS',
        'RW' => 'RWA',
        'BL' => 'BLM',
        'SH' => 'SHN',
        'KN' => 'KNA',
        'LC' => 'LCA',
        'MF' => 'MAF',
        'PM' => 'SPM',
        'VC' => 'VCT',
        'WS' => 'WSM',
        'SM' => 'SMR',
        'ST' => 'STP',
        'SA' => 'SAU',
        'SN' => 'SEN',
        'RS' => 'SRB',
        'SC' => 'SYC',
        'SL' => 'SLE',
        'SG' => 'SGP',
        'SX' => 'SXM',
        'SK' => 'SVK',
        'SI' => 'SVN',
        'SB' => 'SLB',
        'SO' => 'SOM',
        'ZA' => 'ZAF',
        'GS' => 'SGS',
        'SS' => 'SSD',
        'ES' => 'ESP',
        'LK' => 'LKA',
        'SD' => 'SDN',
        'SR' => 'SUR',
        'SJ' => 'SJM',
        'SE' => 'SWE',
        'CH' => 'CHE',
        'SY' => 'SYR',
        'TW' => 'TWN',
        'TJ' => 'TJK',
        'TZ' => 'TZA',
        'TH' => 'THA',
        'TL' => 'TLS',
        'TG' => 'TGO',
        'TK' => 'TKL',
        'TO' => 'TON',
        'TT' => 'TTO',
        'TN' => 'TUN',
        'TR' => 'TUR',
        'TM' => 'TKM',
        'TC' => 'TCA',
        'TV' => 'TUV',
        'UG' => 'UGA',
        'UA' => 'UKR',
        'AE' => 'ARE',
        'GB' => 'GBR',
        'US' => 'USA',
        'UM' => 'UMI',
        'UY' => 'URY',
        'UZ' => 'UZB',
        'VU' => 'VUT',
        'VE' => 'VEN',
        'VN' => 'VNM',
        'VG' => 'VGB',
        'VI' => 'VIR',
        'WF' => 'WLF',
        'EH' => 'ESH',
        'YE' => 'YEM',
        'ZM' => 'ZMB',
        'ZW' => 'ZWE',
    ];
    try{
    return $codes[Str::upper($iso2)];
    }catch(\Exception $e){
        return "DEU";
    }
}
