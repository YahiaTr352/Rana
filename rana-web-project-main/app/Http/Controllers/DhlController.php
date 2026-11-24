<?php

namespace App\Http\Controllers;

use App\Models\DhlShipment;
use App\Services\DHLExpressService;
use Illuminate\Http\Request;

class DhlController extends Controller
{


    public function __construct(protected DHLExpressService $dhlExpressService)
    {
    }


    public function changeOrderStatuses()
    {
        $pendingShipments = DhlShipment::whereStatus('Pending')->get();
        foreach($pendingShipments as $shipment)
        {
            $new_status = $this->dhlExpressService->trackShipment($shipment);
            if($new_status == 'Delivered')
            {
                $shipment->update(['status' => 'Delivered']);
                if($shipment->has('order', function($q){ return $q->has('order_return'); }))
                {
                    $shipment->order->order_return->update(['status' => 'picked_up']);
                }
                else
                {
                    $shipment->order->update(['delivery_status' => 'delivered']);
                    $shipment->order->orderDetails->update(['delivery_status' => 'delivered']);
                }
            }
        }
        return true;
    }
}
