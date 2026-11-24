<?php

namespace App\Http\Controllers;

use App\Models\Order;
use App\Models\OrderDetail;
use App\Models\OrderReturn;
use App\Models\OrderReturnProduct;
use Illuminate\Http\Request;
use Validator;
use App\Mail\SupportMailManager;
use App\Models\Address;
use App\Models\DhlShipment;
use App\Models\User;
use App\Services\DHLExpressService;
use App\Services\DHLService;
use Carbon\Carbon;
use Mail;

class OrderReturnController extends Controller
{

    public function __construct(protected DHLService $dhlService, protected DHLExpressService $dhlExpressService)
    {
    }
    /**
     * Display a listing of the resource.
     *
     * @return \Illuminate\Http\Response
     */
    public function index(Request $request)
    {
        $orders = OrderReturn::whereHas('order', function ($q) {
            return $q->where('user_id', auth()->id());
        })->paginate($request->perPage ?? 12);
        return view('frontend.user.order_return.index', ['orders' => $orders]);
    }

    public function create($id)
    {
        //TODO add not delivered yet check
        $order = Order::findOrFail(decrypt($id));
        if (OrderReturn::where('order_id', $order->id)->exists()) {
            flash(translate("Order return already exists"))->error();
            return back();
        }
        if ($order->user_id != auth()->id() || $order->delivery_status != "delivered") {
            flash(translate("You can`t return this order"))->error();
            return back();
        }
        if($order->delivered_at == null || Carbon::parse($order->delivered_at)->diffInDays(Carbon::now(), false) > 14)
        {
            flash(translate("You can`t return this order"))->error();
            return back();
        }
        $order->delivery_viewed = 1;
        $order->payment_status_viewed = 1;
        $order->save();
        return view('frontend.user.order_return.create', compact('order'));
    }

    public function download($id)
    {
        $dhl_shipment = DhlShipment::where('order_id', $id)->latest()->first();
        if(!$dhl_shipment){
            return redirect()->back()->with('error', 'Shipment not found');
        }
        return redirect(url("/public/".$dhl_shipment?->file));
    }

    /**
     * Store a newly created resource in storage.
     *
     * @param  \Illuminate\Http\Request  $request
     * @return \Illuminate\Http\Response
     */
    public function store(Request $request)
    {
        $validator = Validator::make(
            $request->all(),
            [
                'order_id' => 'required|exists:orders,id',
                'products' => 'required|array|min:1',
                'products.*' => 'integer|exists:order_details,id',
                'reason' => 'required|string|max:1000',
            ]
        );
        if ($validator->fails()) {
            $error = $validator->errors()->first();
            flash(translate($error))->error();
            return back();
        }
        $order = Order::find($request->order_id);
        if ($order->user_id != auth()->id()) {
            flash(translate("You don`t have permission"))->error();
            return back();
        }
        if($order->delivered_at == null || Carbon::parse($order->delivered_at)->diffInDays(Carbon::now(), false) > 14)
        {
            flash(translate("You can`t return this order"))->error();
            return back();
        }
        $total = 0;
        if (OrderReturn::where('order_id', $request->order_id)->exists()) {
            flash(translate("Order return already exists"))->error();
            return back();
        }
        $order_return = OrderReturn::create([
            'order_id' => $order->id,
            'status' => "pending",
            'total' => $total,
            'reason' => $request->reason ?? null
        ]);
        foreach ($request->products as $id) {
            $order_detail = OrderDetail::find($id);
            $qty = $request["quantity_$id"] ?? $order_detail->quantity;
            $price = ($order_detail->price / $order_detail->quantity) * $qty;
            OrderReturnProduct::create([
                'order_return_id' => $order_return->id,
                'order_detail_id' => $order_detail->id,
                'price' => $price,
                'quantity' => $qty
            ]);
            $total += $price;
        }
        $order_return->update(['total' => $total]);
        $this->send_return_mail_to_admin($order_return, "Order return has been created");
        $address = Address::find(json_decode($order->shipping_address)->id);
        
        if ($order->shipping_type == 'dhl') {
            $this->dhlService->createShipment($address, $order_return, true);
        } elseif ($order->shipping_type == 'dhl_express') {
            $this->dhlExpressService->createShipment($address, $order_return, true);
        }
        flash(translate("Order return request has been submitted"))->success();
        return redirect()->route('purchase_history.index');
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
        return view('frontend.user.order_return.show', ['order' => $orderReturn]);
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
        $user = auth()->user();
        $order = OrderReturn::find(decrypt($id));
        if ($order->order->user_id != $user->id) {
            flash(translate("You don`t have permission"))->error();
            return back();
        }
        $this->send_return_mail_to_admin($order, "Order return has been deleted");
        foreach ($order->order_return_products as $product)
            $product->delete();
        $order->delete();
        flash(translate("Order return request has been deleted"))->success();
        return redirect()->route('order_return.index');
    }

    public function send_return_mail_to_admin($order, $message)
    {
        $array['view'] = 'emails.support';
        $array['subject'] = translate('Order return id is') . ':- ' . $order->id;
        $array['from'] = env('MAIL_FROM_ADDRESS');
        $array['content'] = translate($message);
        $array['link'] = route('order_return_admin.show', encrypt($order->id));
        $array['sender'] = $order->order->user->name;
        $array['details'] = "";
        try {
            Mail::to('ranasecretgroup@gmail.com')->send(new SupportMailManager($array));
        } catch (\Exception $e) {
            // dd($e->getMessage());
        }
    }
}
