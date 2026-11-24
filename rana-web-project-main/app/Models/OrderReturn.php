<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class OrderReturn extends Model
{
    protected $guarded = ['id'];
    use HasFactory;

    public function order()
    {
        return $this->belongsTo(Order::class);
    }

    public function order_return_products()
    {
        return $this->hasMany(OrderReturnProduct::class);
    }

    public function orderDetails()
    {
        return $this->hasMany(OrderReturnProduct::class);
    }
}
