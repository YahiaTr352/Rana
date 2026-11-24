<?php

namespace App\Http\Resources\V2;

use App\Models\Attribute;
use App\Models\Color;
use Illuminate\Http\Resources\Json\ResourceCollection;

class ProductMiniCollection extends ResourceCollection
{
    public function toArray($request)
    {
        return [
            'data' => $this->collection->map(function($data) {
                    

                return [
                    'id' => $data->id,
                    'name' => $data->getTranslation('name'),
                    'description' => $data->getTranslation('description'),
                    'thumbnail_image' => uploaded_asset($data->thumbnail_img),
                    'has_discount' => home_base_price($data, false) != home_discounted_base_price($data, false) ,
                    'discount'=>"-".discount_in_percentage($data)."%",
                    'stroked_price' => home_base_price($data, false),
                    'main_price' => home_discounted_base_price($data, false),
                    'rating' => (double) $data->rating,
                    'sales' => (integer) $data->num_of_sale,
                    'links' => [
                        'details' => route('products.show', $data->id),
                    ],
                    'variants' => $data->stocks->map(function ($data) {
                        return [
                            'variant' => $data->variant,
                            'sku' => $data->sku,
                            'qty' => $data->qty,
                            'price' => $data->price,
                            'thumbnail_image' => $data->image ? uploaded_asset($data->thumbnail_img) : null,
                        ];
                    }),
                    'choice_options' => $this->convertToChoiceOptions(json_decode($data->choice_options)),
                    'colors' => collect(json_decode($data->colors))->map(function ($data){
                        return [
                        'code' => $data,
                        'name' => Color::where('code', $data)->first()->name,
                        ];
                    }),
                    'rate' => $data->reviews()
                    ->selectRaw('avg(rating) as average')
                    ->selectRaw('count(rating) as total')
                    ->where('rating', '!=', 0.00)->first()->average,
                    'category' => $data?->category?->name,
                    // 'purchase_count' => $data->purchase_count ?? 0,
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

    protected function convertToChoiceOptions($data)
    {
        $result = array();
       if($data) {
        foreach ($data as $key => $choice) {
            $item['name'] = $choice->attribute_id;
            $item['title'] = Attribute::find($choice->attribute_id)->getTranslation('name');
            $item['options'] = $choice->values;
            array_push($result, $item);
        }
       }
        return $result;
    }
}
