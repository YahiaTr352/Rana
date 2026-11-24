<?php

namespace App\Utility;

use App\Mail\InvoiceEmailManager;
use App\Models\User;
use App\Models\SmsTemplate;
use App\Http\Controllers\OTPVerificationController;
use Mail;
use Illuminate\Support\Facades\Notification;
use App\Notifications\OrderNotification;
use App\Models\FirebaseNotification;
use Illuminate\Support\Facades\Log;
use Google\Client;

class NotificationUtility
{
    public static function sendOrderPlacedNotification($order, $request = null)
    {
        //sends email to customer with the invoice pdf attached
        $array['view'] = 'emails.invoice';
        $array['subject'] = translate('A new order has been placed') . ' - ' . $order->code;
        $array['from'] = env('MAIL_FROM_ADDRESS');
        $array['order'] = $order;
        try {
            Mail::to($order->user->email)->send(new InvoiceEmailManager($array));
            Mail::to($order->orderDetails->first()->product->user->email)->send(new InvoiceEmailManager($array));
            //mail to admin
            Mail::to('ranasecretgroup@gmail.com')->send(new InvoiceEmailManager($array));
            // Mail::to('Yarakharma10@gmail.com')->send(new InvoiceEmailManager($array));
        } catch (\Exception $e) {
            // dd($e);
            // \Log::info("mail error: ".print_r($e, true));
        }

        if (addon_is_activated('otp_system') && SmsTemplate::where('identifier', 'order_placement')->first()->status == 1) {
            try {
                $otpController = new OTPVerificationController;
                $otpController->send_order_code($order);
            } catch (\Exception $e) {
            }
        }

        //sends Notifications to user
        self::sendNotification($order, 'placed');
        if ($request != null && get_setting('google_firebase') == 1 && $order->user->device_token != null) {
            $request->device_token = $order->user->device_token;
            $request->title = "Order placed !";
            $request->text = "An order {$order->code} has been placed";

            $request->type = "order";
            $request->id = $order->id;
            $request->user_id = $order->user->id;
            $request->item_type = Order::class;
            $request->item_id = $order->id;

            self::sendFirebaseNotification($request);
        }
    }

    public static function sendNotification($order, $order_status)
    {
        if ($order->seller_id == \App\Models\User::where('user_type', 'admin')->first()->id) {
            $users = User::findMany([$order->user->id, $order->seller_id]);
        } else {
            $users = User::findMany([$order->user->id, $order->seller_id, \App\Models\User::where('user_type', 'admin')->first()->id]);
        }

        $order_notification = array();
        $order_notification['order_id'] = $order->id;
        $order_notification['order_code'] = $order->code;
        $order_notification['user_id'] = $order->user_id;
        $order_notification['seller_id'] = $order->seller_id;
        $order_notification['status'] = $order_status;

        Notification::send($users, new OrderNotification($order_notification));
    }

    public static function sendFirebaseNotification($req)
    {
        $url = 'https://fcm.googleapis.com/fcm/send';

        $fields = array(
            'to' => $req->device_token,
            'notification' => [
                'body' => $req->text,
                'title' => $req->title,
                'sound' => 'default' /*Default sound*/
            ],
            'data' => [
                'item_type' => $req->type,
                'item_type_id' => $req->id,
                'click_action' => 'FLUTTER_NOTIFICATION_CLICK'
            ]
        );

        //$fields = json_encode($arrayToSend);
        $headers = array(
            'Authorization: key=' . env('FCM_SERVER_KEY'),
            'Content-Type: application/json'
        );

        $ch = curl_init();
        curl_setopt($ch, CURLOPT_URL, $url);
        curl_setopt($ch, CURLOPT_POST, true);
        curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
        curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($fields));

        $result = curl_exec($ch);
        curl_close($ch);

        $firebase_notification = new FirebaseNotification;
        $firebase_notification->title = $req->title;
        $firebase_notification->text = $req->text;
        $firebase_notification->item_type = $req->item_type;
        $firebase_notification->item_type_id = $req->item_type_id;
        // $firebase_notification->receiver_id = $req->user_id;

        $firebase_notification->save();
        $firebase_notification->users()->attach($req->user_id);
    }

    public static function sendFirebaseNotificationMultiple(FirebaseNotification $notification)
    {
        $tokens = $notification->users()->whereNotNull('device_token')->get()->pluck('device_token')->toArray();
        if (count($tokens) == 0) return;

        // Path to your service account key file
        $serviceAccountPath = base_path(env('FIREBASE_PROJECT_KEY'));
        $jsonContents = file_get_contents($serviceAccountPath);
        $authConfig = json_decode($jsonContents, true);

        $client = new Client();
        $client->setAuthConfig($authConfig);
        $client->addScope('https://www.googleapis.com/auth/firebase.messaging');

        // Generate an OAuth token
        $accessToken = $client->fetchAccessTokenWithAssertion()['access_token'];

        // HTTP headers
        $headers = [
            'Authorization: Bearer ' . $accessToken,
            'Content-Type: application/json',
        ];

        // Prepare the FCM v1 API URL
        $url = 'https://fcm.googleapis.com/v1/projects/' . env('FIREBASE_PROJECT_ID') . '/messages:send';

        foreach ($tokens as $token) {
            // Prepare the payload for each token
            $fields = [
                'message' => [
                    'notification' => [
                        'title' => $notification->title,
                        'body' => $notification->text,
                    ],
                    'data' => [
                        'item_type' => (string) $notification->item_type,
                        'item_type_id' => (string) $notification->item_id,
                        'click_action' => 'FLUTTER_NOTIFICATION_CLICK',
                    ],
                    'token' => $token, // Single token
                ],
            ];

            // Send the notification
            $ch = curl_init();
            curl_setopt($ch, CURLOPT_URL, $url);
            curl_setopt($ch, CURLOPT_POST, true);
            curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
            curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
            curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($fields));
            $result = curl_exec($ch);
            logger("FCM API result for token: $token", [json_decode($result, true)]);
            curl_close($ch);
        }
    }


    // public static function sendFirebaseNotificationMultiple(FirebaseNotification $notification)
    // {
    //     $tokens = $notification->users()->whereNotNull('device_token')->get()->pluck('device_token')->toArray();
    //     if(count($tokens) == 0) return;
    //     $url = 'https://fcm.googleapis.com/fcm/send';
    //     $fields = array(
    //         'registration_ids' => $tokens, // Array of device tokens
    //         'notification' => [
    //             'body' => $notification->text,
    //             'title' => $notification->title,
    //             'sound' => 'default' // Default sound
    //         ],
    //         'data' => [
    //             'item_type' => $notification->item_type,
    //             'item_type_id' => $notification->item_type_id,
    //             'click_action' => 'FLUTTER_NOTIFICATION_CLICK'
    //         ]
    //     );

    //     $headers = array(
    //         'Authorization: key=' . env('FCM_SERVER_KEY'),
    //         'Content-Type: application/json'
    //     );

    //     $ch = curl_init();
    //     curl_setopt($ch, CURLOPT_URL, $url);
    //     curl_setopt($ch, CURLOPT_POST, true);
    //     curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
    //     curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    //     curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
    //     curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($fields));

    //     $result = curl_exec($ch);
    //     logger("notification result", [$result]);
    //     curl_close($ch);
    // }
}
