<?php

namespace App\Http\Controllers\Api\V2\Payment;

use App\Models\CustomerPackage;
use App\Http\Controllers\CheckoutController;
use App\Http\Controllers\CustomerPackageController;
use App\Http\Controllers\WalletController;
use App\Models\CombinedOrder;
use App\Models\Currency;
use App\Models\Order;
use App\Utility\NotificationUtility;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Session;
use stdClass;
use Stripe\Exception\CardException;
use Stripe\PaymentIntent;
use Stripe\Stripe;
use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Resources\Json\JsonResource;
use Response;
use Stripe\Refund;

class StripeController extends Controller 
{
    public function stripe(Request $request)
    {
        $data['payment_type'] = $request->payment_type;
        $data['combined_order_id'] = $request->combined_order_id;
        $data['amount'] = $request->amount;
        $data['user_id'] = $request->user_id;
        $data['package_id'] = 0;


        if(isset($request->package_id)) {
            $data['package_id'] = $request->package_id;
        }
        
        return view('frontend.payment.stripe_app', $data);
    }

    public function pay(Request $request)
    {
        return $this->create_checkout_session($request);
    }

    public function create_checkout_session(Request $request)
    {
        $amount = 0;

        if ($request->payment_type == 'cart_payment') {
            $combined_order = CombinedOrder::find($request->combined_order_id);
            $amount = round($combined_order->grand_total * 100);
        } elseif ($request->payment_type == 'wallet_payment') {
            $amount = round($request->amount * 100);
        } elseif ($request->payment_type == 'customer_package_payment') {
            $amount = round($request->amount * 100);
        } elseif ($request->payment_type == 'seller_package_payment') {
            $amount = round($request->amount * 100);
        }

        $data = array();
        $data['payment_type'] = $request->payment_type;
        $data['combined_order_id'] = $request->combined_order_id;
        $data['amount'] = $amount;
        $data['user_id'] = $request->user_id;
        $data['package_id'] = $request->package_id ?? null;

        // \Stripe\Stripe::setApiKey("STRIPE_TEST_KEY_REMOVED"); // remove test key on production
        \Stripe\Stripe::setApiKey(env('STRIPE_SECRET'));

        $session = \Stripe\Checkout\Session::create([
            // 'payment_method_types' => [
            //     'card',
            //     'wallet',
            //     // 'klarna',
            //     // 'apple_pay',
            // ],
            'line_items' => [
                [
                    'price_data' => [
                        'currency' => Currency::findOrFail(get_setting('system_default_currency'))->code,
                        'product_data' => [
                            'name' => "Payment"
                        ],
                        'unit_amount' => $amount,
                    ],
                    'quantity' => 1,
                ]
            ],
            'mode' => 'payment',
            'client_reference_id' => json_encode($data),
            // 'success_url' => route('api.stripe.success', $data),
            'success_url' => env('APP_URL') . "api/v2/stripe/success?session_id={CHECKOUT_SESSION_ID}",
            'cancel_url' => route('api.stripe.cancel'),
        ]);
        $payment_url = $session->url ?? null;

        return response()->json([
            'result' => true,
            'data' => [
                'id' => $session->id,
                'payment_url' => $payment_url,
            ]
        ]);
    }

    public function payment_success(Request $request)
    {
        \Stripe\Stripe::setApiKey(env('STRIPE_SECRET'));
        // \Stripe\Stripe::setApiKey("STRIPE_TEST_KEY_REMOVED");
        $session_id = $request->query('session_id');
        
        try {
            \Log::info("stripe response: ".$session_id);
            // $session = $stripe->checkout->sessions->retrieve($request->session_id);
            $session = \Stripe\Checkout\Session::retrieve($session_id);
            
            $decoded_reference_data = json_decode($session->client_reference_id);
            \Log::info("stripe response: ".print_r($decoded_reference_data, true));
            
            $payment = ["status" => "Success", 'payment_intent' => $session->payment_intent];

            $payment_type = $decoded_reference_data->payment_type;

            if ($payment_type == 'cart_payment') {
                return $this->checkout_done($decoded_reference_data->combined_order_id, json_encode($payment));
            }

            if ($payment_type == 'wallet_payment') {
                wallet_payment_done($decoded_reference_data->user_id, $decoded_reference_data->amount, 'Stripe', json_encode($payment));
            }

            if ($payment_type == 'seller_package_payment') {
                seller_purchase_payment_done($decoded_reference_data->user_id, $decoded_reference_data->package_id, $decoded_reference_data->amount, 'Stripe', json_encode($payment));
            }
            if ($payment_type == 'customer_package_payment') {
                customer_purchase_payment_done($decoded_reference_data->user_id, $decoded_reference_data->package_id);
            }



        } catch (\Exception $e) {
            \Log::info("payment_success error: ".print_r($e, true));
            return response()->json(['result' => false, 'message' => translate("Payment is failed")]);
        }
    }

    public function checkout_done($combined_order_id, $payment)
    {
        $combined_order = CombinedOrder::findOrFail($combined_order_id);
        foreach ($combined_order->orders as $key => $order) 
        {
            $order = Order::findOrFail($order->id);
            $order->payment_status = 'paid';
            $order->payment_details = $payment;
            $order->save();

            calculateCommissionAffilationClubPoint($order);
            $request = new stdClass;
            $request->device_token = $order->user->device_token;
            $request->title = "Order updated !";
            // $status = str_replace("_", "", $order->delivery_status);
            $request->text = " Your order {$order->code} has been Paid";

            $request->type = "order_payment_done";
            $request->id = $order->id;
            $request->user_id = $order->user->id;
            $request->item_type = Order::class;
            $request->item_type_id = $order->id;
            NotificationUtility::sendFirebaseNotification($request);
            NotificationUtility::sendOrderPlacedNotification($order);
            // return redirect()->route('home');
        }
        return redirect()->route('stripe_payment_success');
        // return view('frontend.loading_payment');
    }   

    public function cancel(Request $request)
    {
        \Stripe\Stripe::setApiKey(env('STRIPE_SECRET'));
        // \Stripe\Stripe::setApiKey("STRIPE_TEST_KEY_REMOVED");
        $session_id = $request->query('session_id');
        $session = \Stripe\Checkout\Session::retrieve($session_id);

        $decoded_reference_data = json_decode($session->client_reference_id);
        $combined_order = CombinedOrder::findOrFail($decoded_reference_data->combined_order_id);
        foreach ($combined_order->orders as $key => $order) 
        {
            $payment_details = "";
            foreach($response->collect() as $key => $value)
                $payment_details = $payment_details. "Key: $key, Value: $value \n";
            $order = Order::findOrFail($order->id);
            $order->payment_status = 'failed';
            $order->payment_details = $payment_details;
            $order->save();
            //TODO send notification order cancelled
            $request = new stdClass;
            $request->device_token = $order->user->device_token;
            $request->title = "Order updated !";
            // $status = str_replace("_", "", $order->delivery_status);
            $request->text = " Your order {$order->code} has not been Paid";

            $request->type = "order_payment_failed";
            $request->id = $order->id;
            $request->user_id = $order->user->id;
            $request->item_type = Order::class;
            $request->item_id = $order->id;
            NotificationUtility::sendFirebaseNotification($request);
        }
        return redirect()->route('stripe_payment_fail');
        // return view('frontend.loading_payment');
        // return redirect()->route('home');
    }
}
