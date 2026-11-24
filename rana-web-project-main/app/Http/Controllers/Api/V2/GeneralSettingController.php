<?php

namespace App\Http\Controllers\Api\V2;

use App\Http\Resources\V2\GeneralSettingCollection;
use App\Models\BusinessSetting;
use App\Models\GeneralSetting;
use Illuminate\Http\Request;

class GeneralSettingController extends Controller
{
    public function index()
    {
        // return new GeneralSettingCollection(GeneralSetting::all());
    }

    public function force_update(Request $request)
    {
        $version = $request->version;
        $current_version = BusinessSetting::where('type', 'mobile_version')->first();
        $message = "New version available";
        if($version > $current_version->value){
            $current_version->update(['value' => $version]);
            $message = "You have the latest version";
        } elseif($version == $current_version->value) {
            $message = "You have the latest version";
        }
        return response()->json([
            'result' => true,
            'message' => $message,
            'current_version' => $current_version->value
        ]);
    }
}
