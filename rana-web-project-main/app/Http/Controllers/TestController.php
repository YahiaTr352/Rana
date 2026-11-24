<?php

namespace App\Http\Controllers;

use App\Models\Order;
use App\Utility\NotificationUtility;
use Illuminate\Http\Request;

class TestController extends Controller
{
    public function test_mail()
    {
        $order = Order::latest()->first();
        $response = NotificationUtility::sendOrderPlacedNotification($order);
        dd($response);
    }
}
