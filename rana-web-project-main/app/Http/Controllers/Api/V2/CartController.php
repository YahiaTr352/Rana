<?php

namespace App\Http\Controllers\Api\V2;

use App\Models\Cart;
use App\Models\Order;
use App\Models\Product;
use App\Models\Shop;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class CartController extends Controller
{
    public function summary()
    {
        //$user = User::where('id', auth()->user()->id)->first();
        $items = auth()->user()->carts;
        if ($items->isEmpty()) {
            return response()->json([
                'result' => true,
                'message' => "Success",
                'data' => [
                    'sub_total' => 0.00,
                    'tax' => 0.00,
                    'shipping_cost' => 0.00,
                    'discount' => 0.00,
                    'grand_total' => 0.00,
                    'grand_total_value' => 0.00,
                    'coupon_code' => "",
                    'coupon_applied' => false,
                ]
            ]);
        }

        $sum = 0.00;
        $subtotal = 0.00;
        $tax = 0.00;       
        foreach ($items as $cartItem) {
            $item_sum = 0.00;
            $item_sum += ($cartItem->price + $cartItem->tax) * $cartItem->quantity;
            $item_sum += $cartItem->shipping_cost - $cartItem->discount;
            $sum +=  $item_sum  ;   //// 'grand_total' => $request->g

            $subtotal += $cartItem->price * $cartItem->quantity;
            $tax += $cartItem->tax * $cartItem->quantity;
        }


        return response()->json([
            'result' => true,
            'message' => "Success",
            'data' => [
                'sub_total' => $subtotal,
                'tax' => $tax,
                'shipping_cost' => $items->sum('shipping_cost'),
                'discount' => $items->sum('discount'),
                'grand_total' => $sum,
                'grand_total_value' => convert_price($sum),
                'coupon_code' => $items[0]->coupon_code,
                'coupon_applied' => $items[0]->coupon_applied == 1,
            ]
        ]);


    }


    public function count()
    {
        $items = auth()->user()->carts;

        return response()->json([
            'count' => sizeof($items),
            'status' => true,
        ]);
    }



    public function getList()
    {
        $owner_ids = Cart::where('user_id', auth()->user()->id)->select('owner_id')->groupBy('owner_id')->pluck('owner_id')->toArray();
        $currency_symbol = currency_symbol();
        $shops = [];
        if (!empty($owner_ids)) {
            foreach ($owner_ids as $owner_id) {
                $shop = array();
                $shop_items_raw_data = Cart::where('user_id', auth()->user()->id)->where('owner_id', $owner_id)->get()->toArray();
                $shop_items_data = array();
                if (!empty($shop_items_raw_data)) {
                    foreach ($shop_items_raw_data as $shop_items_raw_data_item) {
                        $product = Product::where('id', $shop_items_raw_data_item["product_id"])->first();
                        if(!$product)
                            continue;
                        $shop_items_data_item["id"] = intval($shop_items_raw_data_item["id"]) ;
                        $shop_items_data_item["owner_id"] =intval($shop_items_raw_data_item["owner_id"]) ;
                        $shop_items_data_item["user_id"] =intval($shop_items_raw_data_item["user_id"]) ;
                        $shop_items_data_item["product_id"] =intval($shop_items_raw_data_item["product_id"]) ;
                        $shop_items_data_item["product_name"] = $product->getTranslation('name');
                        $shop_items_data_item["product_thumbnail_image"] = uploaded_asset($product->thumbnail_img);
                        $shop_items_data_item["variation"] = $shop_items_raw_data_item["variation"];
                        $shop_items_data_item["price"] =(double) cart_product_price($shop_items_raw_data_item, $product, false, false);
                        $shop_items_data_item["currency_symbol"] = $currency_symbol;
                        $shop_items_data_item["tax"] =(double) cart_product_tax($shop_items_raw_data_item, $product,false);
                        $shop_items_data_item["shipping_cost"] =(double) $shop_items_raw_data_item["shipping_cost"];
                        $shop_items_data_item["quantity"] =intval($shop_items_raw_data_item["quantity"]) ;
                        $shop_items_data_item["lower_limit"] = intval($product->min_qty) ;
                        $shop_items_data_item["upper_limit"] = intval($product->stocks->where('variant', $shop_items_raw_data_item['variation'])->first()->qty) ;
                        $shop_items_data_item["description"] = $product->description;
                        $shop_items_data_item['rate'] = $product->reviews()
                        ->selectRaw('avg(rating) as average')
                        ->selectRaw('count(rating) as total')->first()->average;
                        $shop_items_data_item['category'] = $product->category?->name;

                        $shop_items_data[] = $shop_items_data_item;

                    }
                }


                $shop_data = Shop::where('user_id', $owner_id)->first();
                if ($shop_data) {
                    $shop['name'] = $shop_data->name;
                    $shop['owner_id'] =(int) $owner_id;
                    $shop['cart_items'] = $shop_items_data;
                } else {
                    $shop['name'] = "Inhouse";
                    $shop['owner_id'] =(int) $owner_id;
                    $shop['cart_items'] = $shop_items_data;
                }
                $shops[] = $shop;
            }
        }

        //dd($shops);

        return response()->json([
            'result' => true,
            'message' => "Success",
            'data' => [$shops]
        ]
    );
    }


    public function add(Request $request)
    {
        $product = Product::findOrFail($request->id);

        $variant = $request->variant;
        $tax = 0;

        if ($variant == '')
            $price = $product->unit_price;
        else {
            $product_stock = $product->stocks->where('variant', $variant)->first();
            $price = $product_stock->price;
        }

        //discount calculation based on flash deal and regular discount
        //calculation of taxes
        $discount_applicable = false;

        if ($product->discount_start_date == null) {
            $discount_applicable = true;
        }
        elseif (strtotime(date('d-m-Y H:i:s')) >= $product->discount_start_date &&
            strtotime(date('d-m-Y H:i:s')) <= $product->discount_end_date) {
            $discount_applicable = true;
        }

        if ($discount_applicable) {
            if($product->discount_type == 'percent'){
                $price -= ($price*$product->discount)/100;
            }
            elseif($product->discount_type == 'amount'){
                $price -= $product->discount;
            }
        }

        foreach ($product->taxes as $product_tax) {
            if ($product_tax->tax_type == 'percent') {
                $tax += ($price * $product_tax->tax) / 100;
            } elseif ($product_tax->tax_type == 'amount') {
                $tax += $product_tax->tax;
            }
        }

        if ($product->min_qty > $request->quantity) {
            return response()->json(['result' => false, 'message' => translate("Minimum")." {$product->min_qty} ".translate("item(s) should be ordered")], 200);
        }

        $stock = $product->stocks->where('variant', $variant)->first()->qty;

        $variant_string = $variant != null && $variant != "" ? translate("for")." ($variant)" : "";
        if ($stock < $request->quantity && $product->digital == 0) {
            if ($stock == 0) {
                return response()->json(['result' => false, 'message' => translate("Stock out")], 200);
            } else {
                return response()->json(['result' => false, 'message' => translate("Only") ." {$stock} ".translate("item(s) are available")." {$variant_string}"], 200);
            }
        }

        $cart_item = Cart::where('product_id', $request->id)
        ->where("user_id",auth()->id())
        ->where('variation', $variant)
        ->first();
        // if($cart_item && $cart_item->product->digital == 1) {
        if($cart_item) {
            return response()->json(['result' => false, 'message' => translate('Already added this product') ]);
        }

        $cart = Cart::updateOrCreate([
            'user_id' => auth()->user()->id,
            'owner_id' => $product->user_id,
            'product_id' => $request->id,
            'variation' => $variant
        ], [
            'price' => $price,
            'tax' => $tax,
            'shipping_cost' => 0,
            'quantity' => DB::raw("quantity + $request->quantity")
        ]);

        // if(\App\Utility\NagadUtility::create_balance_reference($request->cost_matrix) == false){
        //     return response()->json(['result' => false, 'message' => translate('Cost matrix error') ]);
        // }

        return [
            'result' => true,
            'message' => '',
            'cart' => ['cart' => $cart]
        ];
    }

    public function changeQuantity(Request $request)
    {
        $cart = Cart::find($request->id);
        if ($cart != null) {

            if ($cart->product->stocks->where('variant', $cart->variation)->first()->qty >= $request->quantity) {
                $cart->update([
                    'quantity' => $request->quantity
                ]);

                return response()->json(['result' => true, 'message' => translate('Cart updated')], 200);
            } else {
                return response()->json(['result' => false, 'message' => translate('Maximum available quantity reached')], 200);
            }
        }

        return response()->json(['result' => false, 'message' => translate('Something went wrong')], 200);
    }

    public function process(Request $request)
    {
        $cart_ids = explode(",", $request->cart_ids);
        $cart_quantities = explode(",", $request->cart_quantities);

        if (!empty($cart_ids)) {
            $i = 0;
            foreach ($cart_ids as $cart_id) {
                $cart_item = Cart::where('id', $cart_id)->first();
                $product = Product::where('id', $cart_item->product_id)->first();

                if ($product->min_qty > $cart_quantities[$i]) {
                    return response()->json(['result' => false, 'message' => translate("Minimum")." {$product->min_qty} ".translate("item(s) should be ordered for")." {$product->name}"], 200);
                }

                $stock = $cart_item->product->stocks->where('variant', $cart_item->variation)->first()->qty;
                $variant_string = $cart_item->variation != null && $cart_item->variation != "" ? " ($cart_item->variation)" : "";
                if ($stock >= $cart_quantities[$i] || $product->digital == 1) {
                    $cart_item->update([
                        'quantity' => $cart_quantities[$i]
                    ]);

                } else {
                    if ($stock == 0 ) {
                        return response()->json(['result' => false, 'message' => translate("No item is available for")." {$product->name}{$variant_string},".translate("remove this from cart")], 200);
                    } else {
                        return response()->json(['result' => false, 'message' => translate("Only")." {$stock} ".translate("item(s) are available for")." {$product->name}{$variant_string}"], 200);
                    }

                }

                $i++;
            }

            return response()->json(['result' => true, 'message' => translate('Cart updated')], 200);

        } else {
            return response()->json(['result' => false, 'message' => translate('Cart is empty')], 200);
        }


    }

    public function destroy($id)
    {
        Cart::destroy($id);
        return response()->json(['result' => true, 'message' => translate('Product is successfully removed from your cart')], 200);
    }

    public function re_order(Request $request)
    {
        $validator = Validator::make(
            $request->all(), [
            // 'variant' => 'sometimes|exists:product_stocks,variant',
            // 'id' => 'required|exists:products,id',
            // 'quantity' => 'required|integer|min:1',
            'order_id' => 'required|exists:orders,id'
        ]);
        if ($validator->fails())
            return response()->json([
                'result' => false,
                'message' => $validator->errors()->first()
            ]);
        $order = Order::find($request->order_id);
        $carts = [];
        foreach($order->orderDetails as $detail)
        {
            $product = Product::find($detail->product_id);
            $data = $this->addToCart($product, $detail->variation, $detail->quantity, $detail->celebrity_id);
            if($data['result'] == false)
                continue;
            else
                $carts[] = $data['cart']['cart'];
        }
        $cart_count = count($carts);
        $order_detail_count = count($order->orderDetails);
        if($cart_count > 0 && $cart_count == $order_detail_count)
            return response()->json([
                'success' => true,
                'message' => translate('All order products has been added to your cart'),
                'data' => ['carts' => $carts]
            ]);
        else if($cart_count > 0 && $cart_count != $order_detail_count)
            return response()->json([
                'success' => true,
                'message' => translate('Only Available order products has been added to your cart'),
                'data' => ['carts' => $carts]
            ]);
        else
            return response()->json([
                'success' => false,
                'message' => translate('All products in your order are not available'),
            ]);
    }

    private function addToCart($product, $variant = null, $quantity, $cid = null)
    {
        $tax = 0;
        $price = 0.0;
        if ($variant == null)
            $price = $product->unit_price;
        else {
            $product_stock = $product->stocks->where('variant', $variant)->first();
            $price = $product_stock->price;
        }
        //discount calculation based on flash deal and regular discount
        //calculation of taxes
        $discount_applicable = false;

        if ($product->discount_start_date == null) {
            $discount_applicable = true;
        } elseif (strtotime(date('d-m-Y H:i:s')) >= $product->discount_start_date &&
            strtotime(date('d-m-Y H:i:s')) <= $product->discount_end_date) {
            $discount_applicable = true;
        }
        if ($discount_applicable) {
            if ($product->discount_type == 'percent') {
                $price -= ($price * $product->discount) / 100;
            } elseif ($product->discount_type == 'amount') {
                $price -= $product->discount;
            }
        }

        foreach ($product->taxes as $product_tax) {
            if ($product_tax->tax_type == 'percent') {
                $tax += ($price * $product_tax->tax) / 100;
            } elseif ($product_tax->tax_type == 'amount') {
                $tax += $product_tax->tax;
            }
        }

        if ($product->min_qty > $quantity) {
            return [
                'result' => false,
                'message' => translate("Minimum") . " {$product->min_qty} " . translate("item(s) should be ordered")
            ];
        }

        $stock = $product->stocks->where('variant', $variant)->first()->qty;

        $variant_string = $variant != null && $variant != "" ? translate("for") . " ($variant)" : "";
        if ($stock < $quantity && $product->digital == 0) {
            if ($stock == 0) {
                return [
                    'result' => false, 
                    'message' => translate("Stock out")
            ];
            } else {
                return [
                    'result' => false, 
                    'message' => translate("Only") . " {$stock} " . translate("item(s) are available") . " {$variant_string}"
                ];
            }
        }

        $cart_item = Cart::where('product_id', $product->id)->where("user_id", auth()->id())->first();
        if ($cart_item && $cart_item->product->digital == 1) {
            return [
                'result' => false, 
                'message' => translate('Already added this product')
            ];
        }
        
        $cart = Cart::updateOrCreate([
            'user_id' => auth()->user()->id,
            'owner_id' => $product->user_id,
            'product_id' => $product->id,
            'variation' => $variant
        ], [
            'price' => $price,
            'tax' => $tax,
            'shipping_cost' => 0,
            'quantity' => DB::raw("quantity + $quantity"),
            'celebrity_id' => $cid ?? null
        ]);
        return [
            'result' => true,
            'message' => '',
            'cart' => ['cart' => $cart]
        ];
    }
}
