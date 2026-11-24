<?php

namespace App\Http\Controllers\Api\V2;

use App;
use Illuminate\Http\Request;
use App\Models\Language;
use App\Http\Resources\V2\LanguageCollection;
use Cache;
use Illuminate\Validation\Rule;
use Illuminate\Support\Facades\Validator;

class LanguageController extends Controller
{
    public function getList(Request $request)
    {
        return new LanguageCollection(Language::where('status', 1)->get());
    }

    public function change_mobile_language(Request $request)
    {
        $validator = Validator::make(
            $request->all(),
            [
                'language' => Rule::in(['en', 'sa', 'de'])
            ]
        );
        if ($validator->fails()) {
            $error = $validator->errors()->first();
            return $this->failed($error);
        }
        App::setLocale($request->language);
        return response()->json([
            'result' => true,
            'message' => translate('Language has been changed'),
            'data' => App::getLocale()
        ]);
    }
}
