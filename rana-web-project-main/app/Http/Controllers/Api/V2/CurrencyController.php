<?php

namespace App\Http\Controllers\Api\V2;

use App\Http\Resources\V2\CurrencyCollection;
use Illuminate\Http\Request;
use App\Models\Currency;

class CurrencyController extends Controller
{
    public function index()
    {
        return new CurrencyCollection(Currency::where('status', 1)->get());
    }

    public function change(Request $request)
    {
        $currency = Currency::where('code', $request->currency_code)->firstOrFail();
        $request->session()->put('currency_code', $request->currency_code);
        $request->session()->put('currency_symbol', $currency->symbol);
        $request->session()->put('currency_exchange_rate', $currency->exchange_rate);
        return response()->json([
            'result' => true,
            'message' => translate('Currency changed to ').$currency->name,
        ]);
    }
}
