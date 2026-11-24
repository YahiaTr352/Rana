<?php

namespace App\Services;

use App\Models\User;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Kreait\Firebase\Messaging\CloudMessage;
use Kreait\Firebase\Messaging\Notification as KreaitNotification;
use Kreait\Firebase\Factory;

use Illuminate\Notifications\Notification;
use Illuminate\Support\Facades\Log;
use NotificationChannels\Fcm\FcmChannel;
use NotificationChannels\Fcm\FcmMessage;
use NotificationChannels\Fcm\Resources\Notification as FcmNotification;

class NotificationService
{

    protected $notification;
    public function __construct()
    {
        $this->notification = Firebase::messaging(); //TODO remove comment
        // $firebase = (new Factory)
        //     ->withServiceAccount(config('firebase.credentials.file'))
        //     ->create();

        // $this->notification = $firebase->getMessaging();
    }

    // public function sendNotification($notification_model)
    // {
    //     try {
    //         $data = [
    //             'item_type' => (string) $notification_model->item_type,
    //             'item_type_id' => (string) $notification_model->item_id,
    //             'click_action' => 'FLUTTER_NOTIFICATION_CLICK',
    //         ];
    //         $tokens = $notification_model->users()->whereNotNull('device_token')->get()->pluck('device_token')->toArray();
    //         $tokens = ['dd6oTjZWRBq6lLG4ocyS24:APA91bGYhcVUnwyfwWy5GD78bCHKG7h6uwfbxBS7hV2WrBPWOtgZrg--cdWj7K2Qb_6LzeEMd0MLbjMvVgisQ6qYu1LhKbwGZkNI3QszAsEwRR0jvSMbMtw'];
    //         $notification = KreaitNotification::fromArray([
    //             "title" => $notification_model->title,
    //             "body" => $notification_model->text,
    //         ]);

    //         $message = CloudMessage::new();
    //         $message = $message->withNotification($notification);
    //         if ($data)
    //             $message = $message->withData($data);
    //         if ($tokens)
    //             $response = $this->notification->sendMulticast($message, $tokens);
    //             dd($response);
    //             logger()->info('Multicast Notification Sent', [
    //                 'success_count' => $response->successes()->count(),
    //                 'failure_count' => $response->failures()->count()
    //             ]);
    //             logger("failure" , [$response->failures()]);
    //         // Log::info("notification sent: ", print_r($response, true));
    //         return true;
    //     } catch (\Exception $e) {
    //         logger("sendNOtification error", ['exception' => $e]);
    //         return false;
    //         dd($e);
    //     }
    // }
    public function sendNotification1($notification_model)
    {
        try {
            $data = [
                'item_type' => (string) $notification_model->item_type,
                'item_type_id' => (string) $notification_model->item_id,
                'click_action' => 'FLUTTER_NOTIFICATION_CLICK',
            ];

            $tokens = $notification_model->users()
                ->whereNotNull('device_token')
                ->get()
                ->pluck('device_token')
                ->toArray();

            // Example static token for testing
            $tokens = ['e3nWmAcGSH6fdOGRjwGooL:APA91bFIDciOfw-9QnLzJb-sD18AZ-jBTD3mq5LHSLzvjGF_XeQYjV4OaAFU8Bln5kg4PMlFiYiYfTKgADqH-qTN6gVBXxOfQJudfB_DuiuE89uhRC8ZSzc'];

            $notification = KreaitNotification::fromArray([
                "title" => $notification_model->title,
                "body" => $notification_model->text,
            ]);

            $successCount = 0;
            $failureCount = 0;
            $failureDetails = [];

            foreach ($tokens as $token) {
                try {
                    $message = CloudMessage::new()
                        ->withNotification($notification)
                        ->withData($data)
                        ->withToken($token); // Targeting the individual token

                    // $response = $this->notification->send($message);
                    $response = $this->notification->sendMulticast($message, $tokens);
                    dd($response);
                } catch (\Exception $e) {
                    $failureCount++;
                    $failureDetails[] = $e->getMessage();
                }
            }

            logger()->info('Notification Sent', [
                'success_count' => $successCount,
                'failure_count' => $failureCount,
                'failures' => $failureDetails,
            ]);

            return true;
        } catch (\Exception $e) {
            logger("sendNotification error", ['exception' => $e]);
            return false;
        }
    }

    public function sendNotification($notification_model)
    {
        try {
            $data = [
                'item_type' => (string) $notification_model->item_type,
                'item_type_id' => (string) $notification_model->item_id,
                'click_action' => 'FLUTTER_NOTIFICATION_CLICK',
            ];

            $tokens = $notification_model->users()
                ->whereNotNull('device_token')
                ->get()
                ->pluck('device_token')
                ->toArray();
            // $tokens = ['e3nWmAcGSH6fdOGRjwGooL:APA91bFIDciOfw-9QnLzJb-sD18AZ-jBTD3mq5LHSLzvjGF_XeQYjV4OaAFU8Bln5kg4PMlFiYiYfTKgADqH-qTN6gVBXxOfQJudfB_DuiuE89uhRC8ZSzc'];

            $notification = KreaitNotification::create($notification_model->title, $notification_model->text);

            foreach ($tokens as $token) {
                try {
                    $message = CloudMessage::new()
                        ->withToken($token)
                        ->withNotification($notification)
                        ->withData($data);
                    $result = $this->notification->send($message);
                    // $result = $this->notification->sendMulticast($message, $tokens);
                } catch (\Exception $e) {
                    logger("notification error ", [$e->getMessage()]);
                }
            }

            return true;
        } catch (\Exception $e) {
            logger("sendNotification error", ['exception' => $e]);
            return false;
        }
    }



    // public function updateFcmToken($notification_token, $user_id)
    // {
    //     $user = User::find($user_id);
    //     $user->update(['notification_token' => $notification_token]);
    //     return $user;
    // }

    // public function registerToken(string $token, string $topic = "all", User $user = NULL)
    // {
    //     $this->notification->subscribeToTopic($topic, $token);
    // }

    // public function sendNotificationForTopic(string $title, string $body, array $data = [], ?string $topic = "ALL")
    // {
    //     try {

    //         $notification = KreaitNotification::fromArray([
    //             "title" => $title,
    //             "body" => $body,
    //             // "data" => $data
    //         ]);

    //         $message = CloudMessage::new();
    //         $message = $message->withTarget("topic", $topic);
    //         $message = $message->withNotification($notification);
    //         $message = $message->withData($data);
    //         // $message = $message->fromArray([
    //         //     "notification" => $notification,
    //         //     "data" => $data['data']
    //         // ]);
    //         // $x = $this->messaging->send($message);
    //         // dd($x);

    //         // event(new NotificationSentEvent($title, $body));
    //         return $this->notification->send($message);
    //     } catch (KreaitNotification $e) {
    //         // Handle the InvalidMessage exception
    //         //dd($e);
    //         return "Invalid message: ";
    //     }
    // }
}
