<?php

namespace App\Console\Commands;

use App\Models\City;
use App\Models\Country;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class ImportCsvData extends Command
{
    protected $signature = 'import:csv';
    protected $description = 'Import data from CSV file to the database';

    public function handle()
    {
        $csvFilePath = public_path('csv/worldcities.csv');

        if (!file_exists($csvFilePath)) 
        {
            $this->error('CSV file not found.');
            return;
        }
        else
        {
            $this->info('CSV file found.');
        }

        $csvFile = fopen($csvFilePath, 'r');

        if (!$csvFile) 
        {
            $this->error('Failed to open CSV file.');
            return;
        }

        $this->info('Importing data from CSV file...');

        $lineNumber = 0;
        while (($data = fgetcsv($csvFile)) !== false) {
            $lineNumber++;
            // Skip the first line (header)
            if ($lineNumber === 1) {
                continue;
            }
            $cityName = $data[1];
            $country = $data[4];
            $country_code = $data[5];
            $country = Country::where('code', $country_code)
            ->orWhere('name', $country)
            ->firstOrCreate([], ['code' => $country_code, 'name' => $country]);
            $city = City::updateOrCreate(['name' => $cityName], [
                'country_id' => $country->id,
                'cost' => 0.0,
                'status' => 1
            ]);
            $this->info($country->name);
            $this->info($city->name);
            $this->info('---------------------');
        }
        $this->info('Data import completed.');
        fclose($csvFile);
        $cities = City::where('country_id', 0)->get();
        foreach($cities as $city)
        {
            // $country_id = $city->state?->country_id ?? 0;
            // $city->update(['country_id' => $country_id]);
            $this->info($city->name);
            $this->info('---------------------');
        }

        $this->info('Cities Update completed.');
    }
}
