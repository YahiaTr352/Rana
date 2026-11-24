<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class AddPackageTrackingNumberToDhlShipmentsTable extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        Schema::table('dhl_shipments', function (Blueprint $table) {
            $table->string('package_tracking_number')->nullable();
            $table->string('invoice_file')->nullable();
            $table->date('estimated_delivery')->nullable();
        });
    }

    /**
     * Reverse the migrations.
     *
     * @return void
     */
    public function down()
    {
        Schema::table('dhl_shipments', function (Blueprint $table) {
            $table->dropColumn('package_tracking_number');
            $table->dropColumn('invoice_file');
            $table->dropColumn('estimated_delivery');
        });
    }
}
