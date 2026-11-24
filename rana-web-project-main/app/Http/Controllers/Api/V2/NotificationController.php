<?php

namespace App\Http\Controllers\Api\V2;

use App\Http\Controllers\Controller;
use App\Models\FirebaseNotification;
use Illuminate\Http\Request;
use App\Models\Notification;
use Carbon\Carbon;

class NotificationController extends Controller
{
    /**
     * Display a listing of the resource.
     *
     * @return \Illuminate\Http\Response
     */
    public function index(Request $request)
    {
        $notifications = auth()->user()->notifications()
        ->orderBy('created_at', 'ASC')
        ->orderBy('read_at', 'DESC')
        ->paginate($request->perPage ?? 10);
        Notification::whereIn('id', $notifications->pluck('id'))->update(['read_at' => now()]);
        return response()->json([
            "result" => true,
            "data" => $notifications
        ]);
    }

    public function index_firebase(Request $request)
    {
         $notifications = FirebaseNotification::whereHas('users', function($query){
            $query->where('users.id', auth()->id());
         })
        ->latest()
        ->orderBy('is_read', 'DESC')
        ->paginate($request->perPage ?? 10);
        FirebaseNotification::whereIn('id', $notifications->pluck('id'))->update(['is_read' => true]);
        return response()->json([
            "result" => true,
            "data" => $notifications->map(function($data) {
                return [
                    'title' => $data->title,
                    'text' => $data->text,
                    'item_type' => $data->item_type,
                    'item_type_id' => $data->item_type_id,
                    'is_read' => $data->is_read,
                    'created_at' => Carbon::parse($data->created_at)->format("Y-m-d H:i")
                ];
            })
        ]);
    }

    /**
     * Store a newly created resource in storage.
     *
     * @param  \Illuminate\Http\Request  $request
     * @return \Illuminate\Http\Response
     */
    public function store(Request $request)
    {
        //
    }

    /**
     * Display the specified resource.
     *
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function show($id)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     *
     * @param  \Illuminate\Http\Request  $request
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function update(Request $request, $id)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     *
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function destroy($id)
    {
        //
    }
}
