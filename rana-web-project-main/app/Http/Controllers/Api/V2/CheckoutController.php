<?php


namespace App\Http\Controllers\Api\V2;

use App\Http\Resources\V2\Seller\CouponResource;
use App\Models\Address;
use App\Models\Coupon;
use App\Models\CouponUsage;
use Illuminate\Http\Request;
use App\Models\Cart;
use App\Models\Order;
use App\Models\Product;
use Illuminate\Support\Facades\Validator;
use stdClass;

class CheckoutController
{

    public function checkout(Request $request)
    {
        try {
            $validator = Validator::make(
                $request->all(),
                [
                    'payment_option' => 'required|in:Stripe,CashOnDelivery',
                ]
            );
            if ($validator->fails()) {
                //not validated input
                $error = $validator->errors()->first();
                return response()->json([
                    'success' => false,
                    'message' => $error
                ]);
            }
            if ($request->payment_option == "CashOnDelivery")
                return response()->json([
                    'success' => false,
                    'message' => translate('cash on delivery is not available now')
                ]);
            // Minumum order amount check
            if (get_setting('minimum_order_amount_check') == 1) {
                $subtotal = 0;
                foreach (Cart::where('user_id', auth()->user()->id)->get() as $key => $cartItem) {
                    $product = Product::find($cartItem['product_id']);
                    $subtotal += cart_product_price($cartItem, $product, false, false) * $cartItem['quantity'];
                }
                if ($subtotal < get_setting('minimum_order_amount')) {
                    return response()->json([
                        'success' => false,
                        'message' => translate('You order amount is less then the minimum order amount'),
                    ]);
                }
            }
            // Minumum order amount check end

            if ($request->payment_option != null) {
                $order = (new OrderController)->store($request);
                // \Log::info("Order log: " . print_r($order, true));
                if ($order->original['result'] == false)
                    return response()->json([
                        'combined_order_id' => 0,
                        'result' => false,
                        'message' => $order->original['message']
                    ]);

                session()->put('payment_type', 'cart_payment');

                $request->combined_order_id = $order->original['combined_order_id'];
                $request->payment_type = "cart_payment";
                $request->user_id = auth()->id();

                // if ($request->combined_order_id != null) {

                // If block for Online payment, wallet and cash on delivery. Else block for Offline payment
                $decorator = __NAMESPACE__ . '\\Payment\\' . str_replace(' ', '', ucwords(str_replace('_', ' ', $request->payment_option))) . "Controller";
                if (class_exists($decorator)) {
                    //                    dd($decorator);
                    return (new $decorator)->pay($request);
                    // resolve($decorator::class)->pay($request);
                } else {
                    return response()->json([
                        'success' => false,
                        'message' => translate('Select Valid Payment Option.'),
                    ]);
                }
            } else {
                return response()->json([
                    'success' => false,
                    'message' => translate('Select Payment Option.'),
                ]);
            }
        } catch (\Exception $e) {
            // \Log::info("Checkout Payment Error: " . print_r($e, true));
            return response()->json([
                'success' => false,
                'message' => translate('Something went wrong..'),
            ]);
        }
    }

    public function rePay(Request $request)
    {
        $validator = Validator::make(
            $request->all(),
            [
                'order_id' => 'required|exists:orders,id',
            ]
        );
        if ($validator->fails()) {
            //not validated input
            $error = $validator->errors()->first();
            return $this->failed($error);
            return response()->json([
                'success' => false,
                'message' => $error
            ]);
        }
        $order = Order::find($request->order_id);
        if (auth()->id() != $order->user_id)
            return response()->json([
                'success' => false,
                'message' => translate("You can't repay somebody's else order")
            ]);
        if (!in_array($order->payment_status, ['failed', 'unpaid']) || $order->payment_type != "stripe")
            return response()->json([
                'success' => false,
                'message' => translate('order is not re-payable')
            ]);
        $decorator = __NAMESPACE__ . "\Payment\StripeController";
        $request->combined_order_id = $order->combined_order_id;
        $request->payment_type = 'cart_payment';
        $request->user_id = $order->user_id;
        return (new $decorator)->pay($request);
    }

    public function get_shipping_types(Request $request)
    {
        $carts = Cart::where('user_id', auth()->id())->get();
        if (!count($carts))
            return response()->json([
                'success' => false,
                'message' => 'empty cart'
            ]);
        if ($carts[0]?->address?->country?->code == "DE")
            $available = [
                [
                    'name' => 'DHL',
                    'value' => 'dhl',
                    'logo' => static_asset('uploads/all/DHL.png')
                ]
            ];
        else
            $available = [
                [
                    'name' => 'DHL Express',
                    'value' => 'dhl_express',
                    'logo' => static_asset('uploads/all/DHL_express.png')
                ]
            ];
        return response()->json([
            'success' => true,
            'data' => $available
        ]);
    }

    public function store_shipping_info(Request $request)
    {
        if ($request->address_id == null) {
            return response()->json([
                'success' => false,
                'message' => translate('Please add shipping address'),
            ]);
        }

        $carts = Cart::where('user_id', auth()->id())->get();
        if ($carts->isEmpty()) {
            return response()->json([
                'success' => false,
                'message' => translate('Your cart is empty'),
            ]);
        }
        $dhl_shipping_price = 0;
        $dhl_express_shipping_price = 0;

        foreach ($carts as $key => $cartItem) {
            $dhl_shipping_price += getDhlShippingCost($cartItem, 'dhl');
            $dhl_express_shipping_price += getDhlShippingCost($cartItem, 'dhl_express');
            $cartItem->address_id = $request->address_id;
            $cartItem->save();
        }

        $carrier_list = array();
        if (get_setting('shipping_type') == 'carrier_wise_shipping') {
            $zone = \App\Models\Country::where('id', $carts[0]['address']['country_id'])->first()->zone_id;

            $carrier_query = Carrier::query();
            $carrier_query->whereIn('id', function ($query) use ($zone) {
                $query->select('carrier_id')->from('carrier_range_prices')
                    ->where('zone_id', $zone);
            })->orWhere('free_shipping', 1);
            $carrier_list = $carrier_query->get();
        }

        return response()->json([
            'success' => true,
            'carts' => $carts,
            'carrier_list' => $carrier_list,
            'shipping_cost' => [
                'dhl' => $dhl_shipping_price,
                'dhl_express' => $dhl_express_shipping_price
            ]
        ]);
    }

    public function store_delivery_info(Request $request)
    {
        $validator = Validator::make(
            $request->all(),
            [
                // 'delivery_datetime' => 'sometimes|nullable|date_format:Y-m-d H:i:s|after_or_equal:' . date(DATE_ATOM),
                'shipping_type' => 'required|in:dhl,dhl_express',
                'pickup_point_id' => 'sometimes|nullable|exists:pickup_points,id',
                // 'delivery_time' => 'sometimes|nullable|exists:times,id'
            ]
        );
        if ($validator->fails()) {
            //not validated input
            $error = $validator->errors()->first();
            return response()->json([
                'success' => false,
                'message' => $error
            ]);
        }
        $carts = Cart::where('user_id', auth()->id())
            ->get();

        if ($carts->isEmpty()) {
            return response()->json([
                'success' => false,
                'message' => "Your cart is empty"
            ]);
        }

        $shipping_info = Address::where('id', $carts[0]['address_id'])->first();
        $total = 0;
        $tax = 0;
        $shipping = 0;
        $subtotal = 0;

        if ($carts && !empty($carts)) {
            foreach ($carts as $key => $cartItem) {
                $product = Product::find($cartItem['product_id']);
                $tax += cart_product_tax($cartItem, $product, false) * $cartItem['quantity'];
                $subtotal += cart_product_price($cartItem, $product, false, false) * $cartItem['quantity'];

                //dhl
                if ($request->shipping_type == "dhl") {
                    $cartItem['shipping_type'] = 'dhl';
                    $cartItem['carrier_id'] = $request['carrier_id_' . $product->user_id];
                    // $cartItem['shipping_cost'] = getShippingCost($carts, $key, $cartItem['carrier_id']);
                    $cartItem['shipping_cost'] = getDhlShippingCost($cartItem, 'dhl');
                } else if ($request->shipping_type == "dhl_express") {
                    $cartItem['shipping_type'] = 'dhl_express';
                    $cartItem['carrier_id'] = $request['carrier_id_' . $product->user_id];
                    // $cartItem['shipping_cost'] = getShippingCost($carts, $key, $cartItem['carrier_id']);
                    $cartItem['shipping_cost'] = getDhlShippingCost($cartItem, 'dhl_express');
                }

                // if(get_setting('shipping_type') != 'carrier_wise_shipping' || $request['shipping_type'] == 'pickup_point'){
                //     if ($request['shipping_type'] == 'pickup_point') {
                //         $cartItem['shipping_type'] = 'pickup_point';
                //         $cartItem['pickup_point'] = $request['pickup_point_id'] ?? null;
                //     } else {
                //         $cartItem['shipping_type'] = 'home_delivery';
                //     }
                //     $cartItem['shipping_cost'] = 0;
                //     if ($cartItem['shipping_type'] == 'home_delivery') {
                //         $cartItem['shipping_cost'] = getShippingCost($carts, $key);
                //     }
                // }
                // else{
                //     $cartItem['shipping_type'] = 'carrier';
                //     $cartItem['carrier_id'] = $request['carrier_id'];
                //     $cartItem['shipping_cost'] = getShippingCost($carts, $key, $cartItem['carrier_id']);
                // }

                $shipping += $cartItem['shipping_cost'];
                $cartItem->save();
            }
            $total = $subtotal + $tax + $shipping;

            return response()->json([
                'success' => true,
                'message' => "Select Payment Method",
                'data' => [
                    'carts' => $carts,
                    'shipping_info' => $shipping_info,
                    'total' => $total
                ],
            ]);
        } else {
            return response()->json([
                'success' => false,
                'message' => "Your Cart was empty",
            ]);
        }
    }

    public function apply_coupon_code(Request $request)
    {

        $coupon = Coupon::where('code', $request->coupon_code)->first();
        $cart_items = Cart::where('user_id', auth()->user()->id)->get();
        // ->where('owner_id', auth()->user()->id)->get();
        // dd($cart_items);
        $coupon_discount = 0;
        if ($cart_items->isEmpty()) {
            return response()->json([
                'result' => false,
                'message' => translate('This coupon is not applicable to your cart products!')
            ]);
        }

        if ($coupon == null) {
            return response()->json([
                'result' => false,
                'message' => translate('Invalid coupon code!')
            ]);
        }

        $in_range = strtotime(date('d-m-Y')) >= $coupon->start_date && strtotime(date('d-m-Y')) <= $coupon->end_date;

        if (!$in_range) {
            return response()->json([
                'result' => false,
                'message' => translate('Coupon expired!')
            ]);
        }

        $is_used = CouponUsage::where('user_id', auth()->user()->id)->where('coupon_id', $coupon->id)->first() != null;

        if ($is_used) {
            return response()->json([
                'result' => false,
                'message' => translate('You already used this coupon!')
            ]);
        }
        if($coupon->usage_count && $coupon->usage_count <= CouponUsage::where('coupon_id', $coupon->id)->count())
        {
            return response()->json([
                'result' => false,
                'message' => translate('Coupon usage exceeded!')
            ]);
        }


        $coupon_details = json_decode($coupon->details);


        if ($coupon->type == 'cart_base') {
            $subtotal = 0;
            $tax = 0;
            $shipping = 0;
            foreach ($cart_items as $key => $cartItem) {
                $product = Product::find($cartItem['product_id']);
                $subtotal += cart_product_price($cartItem, $product, false, false) * $cartItem['quantity'];
                $tax += cart_product_tax($cartItem, $product, false) * $cartItem['quantity'];
                $shipping += $cartItem['shipping'] * $cartItem['quantity'];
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

            foreach ($cart_items as $key => $cartItem) {
                $product = Product::find($cartItem['product_id']);
                foreach ($coupon_details as $key => $coupon_detail) {
                    if ($coupon_detail->product_id == $cartItem['product_id']) {
                        if ($coupon->discount_type == 'percent') {
                            $coupon_discount += cart_product_price($cartItem, $product, false, false) * $coupon->discount / 100;
                        } elseif ($coupon->discount_type == 'amount') {
                            $coupon_discount += $coupon->discount;
                        }
                    }
                }
            }
        }

        if ($coupon_discount > 0) {
            Cart::where('user_id', auth()->user()->id)->update([
                'discount' => $coupon_discount / count($cart_items),
                'coupon_code' => $request->coupon_code,
                'coupon_applied' => 1
            ]);

            return response()->json([
                'result' => true,
                'message' => translate('Coupon Applied')
            ]);
        } else {
            return response()->json([
                'result' => false,
                'message' => translate('This coupon is not applicable to your cart products!')
            ]);
        }
    }


    public function remove_coupon_code(Request $request)
    {
        Cart::where('user_id', auth()->user()->id)->update([
            'discount' => 0.00,
            'coupon_code' => "",
            'coupon_applied' => 0
        ]);

        return response()->json([
            'result' => true,
            'message' => translate('Coupon Removed')
        ]);
    }

    public function get_coupons(Request $request)
    {
        $coupons = Coupon::where('start_date', '<=', strtotime(date('d-m-Y')))
            ->where('end_date', '>=', strtotime(date('d-m-Y')))
            ->where('in_home_page', true)
            ->paginate($request->perPage ?? 15);

        return response()->json([
            'result' => true,
            'data' => CouponResource::collection($coupons),
            'message' => translate('Coupon Removed')
        ]);
    }
}
