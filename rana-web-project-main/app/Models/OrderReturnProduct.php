<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class OrderReturnProduct extends Model
{
    use HasFactory;
    protected $guarded = [];

    public function order_return()
    {
        return $this->belongsTo(OrderReturn::class);
    }

    public function order_detail()
    {
        return $this->belongsTo(OrderDetail::class);
    }

    public function product()
    {
        return $this->hasOneThrough(
            Product::class,
            OrderDetail::class,
            'id',
            'id',
            'order_detail_id',
            'product_id'
        );
    }

}
