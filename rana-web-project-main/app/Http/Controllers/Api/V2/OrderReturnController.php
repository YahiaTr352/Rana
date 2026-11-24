<?php

namespace App\Http\Controllers\Api\V2;

use App\Http\Controllers\Controller;
use App\Http\Resources\OrderReturnDetailResource;
use App\Http\Resources\OrderReturnResource;
use App\Mail\SupportMailManager;
use App\Models\Address;
use App\Models\DhlShipment;
use App\Models\Order;
use App\Models\OrderDetail;
use App\Models\OrderReturn;
use App\Models\OrderReturnProduct;
use App\Models\User;
use App\Services\DHLExpressService;
use App\Services\DHLService;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Mail;

class OrderReturnController extends Controller
{

    public function __construct(
        protected DHLService $dhlService,
        protected DHLExpressService $dhlExpressService
    ) {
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
        return new OrderReturnResource($orders);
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
                'reason' => 'nullable|string|max:1000',
            ]
        );
        if ($validator->fails()) {
            $errors = $validator->errors();
            return response()->json([
                'result' => false,
                'message' => translate("Validation error"),
                'errors' => $errors
            ]);
        }
        $order = Order::find($request->order_id);
        if ($order->user_id != auth()->id()) {
            return response()->json([
                'result' => false,
                'message' => translate("You don`t have permission"),
            ]);
        }
        if ($order->delivered_at == null || Carbon::parse($order->delivered_at)->diffInDays(Carbon::now(), false) > 14) {
            return response()->json([
                'result' => false,
                'message' => translate("You can`t return this order"),
            ]);
        }
        $total = 0;
        if (OrderReturn::where('order_id', $request->order_id)->exists()) {
            return response()->json([
                'result' => false,
                'message' => translate("Order return already exists"),
            ]);
        }
        $order_return = OrderReturn::create([
            'order_id' => $order->id,
            'status' => "pending",
            'total' => $total,
            'reason' => $request->reason ?? null
        ]);
        foreach ($request->products as $id) {
            $order_detail = OrderDetail::find($id);
            OrderReturnProduct::create([
                'order_return_id' => $order_return->id,
                'order_detail_id' => $order_detail->id,
                'price' => $order_detail->price,
                'quantity' => $order_detail->quantity
            ]);
            $total += $order_detail->price;
        }
        $order_return->update(['total' => $total]);
        $this->send_return_mail_to_admin($order_return, "Order return has been created");
        $order_address = json_decode($order->shipping_address);
        $address = Address::find($order_address->id);
        info("address json". $order->shipping_address);
        info("address decode". json_decode($order->shipping_address)->id);
        info("address ". $address?->id);
        if ($order->shipping_type == 'dhl') {
            $this->dhlService->createShipment($address, $order_return, true);
        } elseif ($order->shipping_type == 'dhl_express') {
            $this->dhlExpressService->createShipment($address, $order_return, true);
        }
        $dhl_shipment = DhlShipment::where('order_id', $order_return->order_id)->latest()->first();
        return response()->json([
            'result' => true,
            'message' => translate("Order return request has been submitted"),
            'order_return' => $order_return,
            'shipment_url' => url('/public/'.$dhl_shipment?->file),
            'dhl_shipment' => $dhl_shipment
        ]);
    }

    /**
     * Display the specified resource.
     *
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function show($id)
    {
        $orderReturn = OrderReturn::find($id);
        return new OrderReturnDetailResource($orderReturn);
    }

    public function send_return_mail_to_admin($order, $message)
    {
        $array['view'] = 'emails.support';
        $array['subject'] = translate('Order return id is').':- '.$order->id;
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
