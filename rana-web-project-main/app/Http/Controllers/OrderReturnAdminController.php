<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Payment\StripeController;
use Illuminate\Http\Request;
use App\Models\Order;
use App\Models\OrderDetail;
use App\Models\OrderReturn;
use App\Models\OrderReturnProduct;
use Validator;

class OrderReturnAdminController extends Controller
{
    /**
     * Display a listing of the resource.
     *
     * @return \Illuminate\Http\Response
     */
    public function index(Request $request)
    {
        $orders = OrderReturn::paginate($request->perPage ?? 12);
        return view('backend.order_return.index', ['orders' => $orders]);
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
        $orderReturn = OrderReturn::find(decrypt($id));
        return view('backend.order_return.show', ['order' => $orderReturn]);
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
        $validator = Validator::make(
            $request->all(),
            [
                'status' => 'required|in:pending,approved,picked_up,received',
            ]
        );
        if ($validator->fails())
        {
            $error = $validator->errors()->first();
            flash(translate($error))->error();
            return back();
        }
        $order = OrderReturn::find($id);
        $order->update(['status' => $request->status]);
        if($request->status == "received")
        {
            $order->order()->update(['delivery_status' => "returned"]);
            $order->order->orderDetails()->update(['delivery_status' => "returned"]);
            $total = $order->total - getReturnDhlShippingCost($order, $order->order->shipping_type);
            if($order->order->payment_type == 'stripe' && $total > 0)
            {
                resolve(StripeController::class)->processRefund($order->order, $order->total);
            }
        }
        flash(translate("Order return request status has been updated"))->success();
        return back();
    }

    /**
     * Remove the specified resource from storage.
     *
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function destroy($id)
    {
        $order = OrderReturn::find(decrypt($id));
        foreach($order->order_return_products as $product)
        {
            $product->delete();
        }
        $order->delete();
        flash(translate("Order return request has been deleted"))->success();
        return redirect()->route('order_return_admin.index');
    }
}
