<?php

namespace App\Console;

use Illuminate\Console\Scheduling\Schedule;
use Illuminate\Foundation\Console\Kernel as ConsoleKernel;

class Kernel extends ConsoleKernel
{
    /**
     * The Artisan commands provided by your application.
     *
     * @var array
     */
    protected $commands = [
        //
    ];

    /**
     * Define the application's command schedule.
     *
     * @param \Illuminate\Console\Scheduling\Schedule $schedule
     * @return void
     */
    protected function schedule(Schedule $schedule)
    {
        // $schedule->command('inspire')->hourly();
        $schedule->call('App\Http\Controllers\OrderController@deleteOldOrders')->hourly();
        $schedule->call('App\Http\Controllers\DhlController@changeOrderStatuses')->hourly();
        $schedule->call('App\Http\Controllers\OrderController@checkOldCartItems')->hourly();
        $schedule->command('queue:work --max-time=55')->everyMinute();
        // ->at('01:00')->timezone('Asia/Qatar');
        // $schedule->call(function () {
        //     \Log::info("scheduler works");
        // })->everyMinute();
    }

    /**
     * Register the commands for the application.
     *
     * @return void
     */
    protected function commands()
    {
        $this->load(__DIR__ . '/Commands');

        require base_path('routes/console.php');
    }
}
