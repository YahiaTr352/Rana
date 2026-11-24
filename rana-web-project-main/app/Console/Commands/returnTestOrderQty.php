<?php

namespace App\Console\Commands;

use App\Models\Order;
use App\Models\OrderDetail;
use DB;
use Illuminate\Console\Command;

class returnTestOrderQty extends Command
{
    /**
     * The name and signature of the console command.
     *
     * @var string
     */
    protected $signature = 'return_test_orders';

    /**
     * The console command description.
     *
     * @var string
     */
    protected $description = 'Command description';

    /**
     * Execute the console command.
     *
     * @return int
     */
    public function handle()
    {
        $orders = Order::get();
        foreach($orders as $order)
        {
            foreach($order->orderDetails as $detail)
            {
                $detail->product->stocks()->where('variant', $detail->variation)
                ->update(['qty' => DB::raw("qty + $detail->quantity")]);
            }
        }
        return 0;
    }
}
