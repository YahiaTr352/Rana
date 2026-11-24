<?php

namespace App\Http\Controllers\Api\V2;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Upload;
use App\Models\User;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Storage as FacadesStorage;
use Storage;

class FileUploadController extends Controller
{
    //

    public function  image_upload(Request $request)
    {
        $user = User::find(auth()->user()->id);
        if (!$user) {
            return response()->json([
                'result' => false,
                'message' => translate("User not found."),
                'path' => ""
            ]);
        }
        try {
            $image = $request->file('image');
            $filename = rand(10000000000, 9999999999) . date("YmdHis") .$image->getClientOriginalName();
            $dir = public_path('uploads/all');
            $image->move($dir, $filename);
            $upload = new Upload;
            $upload->file_original_name = $image->getClientOriginalName();
            $upload->extension = $image->getClientOriginalExtension();
            $upload->file_name = "uploads/all/$filename";
            $upload->user_id = $user->id;
            $upload->type = 'image';
            $upload->file_size = FacadesStorage::size('uploads/all/'.$filename);
            $upload->save();

            $user->avatar_original = $upload->id;
            $user->save();
            return response()->json([
                'result' => true,
                'message' => translate("Image updated"),
                'path' => uploaded_asset($upload->id),
                'upload' => $upload
            ]);
        } catch (\Exception $e) {
            // \Log::info("upload image error ".$e->getMessage());
            return response()->json([
                'result' => false,
                'message' => $e->getMessage(),
                'path' => ""
            ]);
        }
    }
}
