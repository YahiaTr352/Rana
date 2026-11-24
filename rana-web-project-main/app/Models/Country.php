<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

class Country extends Model
{
    protected $guarded = [];
        /**
         * Get the Zone that owns the Country
         *
         * @return \Illuminate\Database\Eloquent\Relations\BelongsTo
         */
        public function zone()
        {
            return $this->belongsTo(Zone::class);
        }

        public function cities()
        {
            return $this->hasMany(City::class);
        }

        static function isEU($countrycode)
        {
            $countrycode = Str::upper($countrycode);
            $eu_countrycodes = array(
                'AT', 'BE', 'BG', 'CY', 'CZ', 'DE', 'DK', 'EE', 'EL',
                'ES', 'FI', 'FR', 'GR', 'HR', 'HU', 'IE', 'IT', 'LT', 'LU', 'LV',
                'MT', 'NL', 'PL', 'PT', 'RO', 'SE', 'SI', 'SK'
            );
            return (in_array($countrycode, $eu_countrycodes));
        }
    
}
