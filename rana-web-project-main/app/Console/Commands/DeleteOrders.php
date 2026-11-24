<?php

namespace App\Console\Commands;

use App\Models\Order;
use App\Models\Product;
use App\Models\ProductStock;
use Carbon\Carbon;
use Illuminate\Console\Command;

class DeleteOrders extends Command
{
    /**
     * The name and signature of the console command.
     *
     * @var string
     */
    protected $signature = 'orders:delete';

    /**
     * The console command description.
     *
     * @var string
     */
    protected $description = 'Delete orders and return product qty';

    /**
     * Create a new command instance.
     *
     * @return void
     */
    public function __construct()
    {
        parent::__construct();
    }

    /**
     * Execute the console command.
     *
     * @return int
     */
    public function handle()
    {
        $this->info("Start of order delete");
        $orders = Order::get();
        foreach($orders as $order)
        {
            try{
                $this->info("Order $order->id start");
                foreach($order->orderDetails as $orderDetail)
                {
                    try{
                        // ProductStock::whereProductId($orderDetail->product_id)
                        // ->whereSku($orderDetail->variation)->increment('qty', $orderDetail->quantity ,['updated_at' => Carbon::now()]);
                        // Product::whereId($orderDetail->product_id)->increment('current_stock', $orderDetail->quantity ,['updated_at' => Carbon::now()]);
                        $orderDetail->delete();
                    }catch(\Exception $d){
                        $this->info("Error Product $orderDetail->product_id");
                        continue;
                    }
                }
                $order->delete();
                $this->info("Order Done");
            }catch(\Exception $e){
                $this->info("Order $order->id error");
                continue;
            }
        }   
    }
}
