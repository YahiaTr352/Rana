<?php

namespace App\Http\Resources;

use App\Http\Resources\V2\UploadedFileCollection;
use App\Models\DhlShipment;
use App\Models\Upload;
use Carbon\Carbon;
use Illuminate\Http\Resources\Json\JsonResource;

class OrderReturnDetailResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @param  \Illuminate\Http\Request  $request
     * @return array|\Illuminate\Contracts\Support\Arrayable|\JsonSerializable
     */
    public function toArray($request)
    {
        $dhl_shipment = DhlShipment::where('order_id', $this->order_id)->latest()->first();
        return [
            'id' => $this->id,
            'code' => $this->order->code,
            'status' => $this->status,
            'user_id' => intval($this->order->user_id),
            'total' => $this->total,
            'products_count' => $this->order_return_products()->count(),
            'date' => Carbon::parse($this->created_at)->format('d-m-Y'),
            'shipment_url' => url('/public/'.$dhl_shipment?->file),
            'order_items' => $this->order_return_products->map(function ($data) {
                return [
                    'id' => $data->id,
                    'product_id' => $data->product->id,
                    'price' => $data->price,
                    'quantity' => $data->quantity,
                    'name' => $data->product->name,
                    'description' => $data->product->description,
                    // "photos" => new UploadedFileCollection(Upload::whereIn("id", explode(",", $data->product->photos))->get()),
                    "thumbnail_img" => new UploadedFileCollection(Upload::whereIn("id", explode(",", $data->product->thumbnail_img))->get()),
                ];
            })
        ];
    }

    public function with($request)
    {
        return [
            'success' => true,
            'status' => 200
        ];
    }
}
