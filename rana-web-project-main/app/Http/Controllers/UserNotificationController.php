<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreUserNotificationRequest;
use App\Jobs\SendFirebaseNotifications;
use App\Jobs\SendNotificationJob;
use App\Models\Category;
use App\Models\Coupon;
use App\Models\FirebaseNotification;
use App\Models\Notification;
use App\Models\Product;
use App\Models\User;
use App\Services\NotificationService;
use Illuminate\Http\Request;
use Illuminate\Database\Eloquent\Relations\Relation;
use App\Utility\NotificationUtility;

class UserNotificationController extends Controller
{
    /**
     * Display a listing of the resource.
     *
     * @return \Illuminate\Http\Response
     */
    public function index()
    {
        $notifications = FirebaseNotification::latest()->paginate(10);
        return view('backend.user_notification.index', ['notifications' => $notifications]);
    }

    public function create()
    {
        $categories = Category::get();
        $products = Product::get();
        $coupons = Coupon::get();
        return view('backend.user_notification.create', compact('categories', 'products', 'coupons'));
    }

    /**
     * Store a newly created resource in storage.
     *
     * @param  \Illuminate\Http\Request  $request
     * @return \Illuminate\Http\Response
     */
    public function store(StoreUserNotificationRequest $request)
    {
        $data = $request->validated();
        $users = User::where('user_type', 'customer')->get();
        if ($data['item_type'] == 'no_type') {
            $data['item_type'] = User::class;
            $data['item_type_id'] = auth()->id();
        } else {
            $data['item_type_id'] = $data[strtolower($data['item_type']) . '_id'];
            $data['item_type'] = 'App\\Models\\' . $data['item_type'];
        }
        $notification = FirebaseNotification::create($data);
        $notification->users()->attach($users);
        SendNotificationJob::dispatch($notification);
        // $notification = resolve(NotificationService::class)->sendNotification($notification);
        // NotificationUtility::sendFirebaseNotificationMultiple($notification);
        flash(translate('Success'))->success();
        return redirect()->route('notification.index');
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
