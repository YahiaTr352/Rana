<?php

namespace App\Http\Resources\V2;

use App\Models\Attribute;
use App\Models\Color;
use Illuminate\Http\Resources\Json\ResourceCollection;

class TicketCollection extends ResourceCollection
{
    public function toArray($request)
    {
        return [
            'data' => [
                'tickets' =>  $this->collection->map(function ($data) {
                    return [
                        'id' => $data->id,
                        'code' => $data->code,
                        'user_id' => $data->user_id,
                        'subject' => $data->subject,
                        'details' => $data->details,
                        'status' => $data->status,
                        'client_viewed' => $data->client_viewed,
                        'viewed' => $data->viewed,
                        'files' => $data->files ? $this->get_files($data->files) : []
                    ];
                })
            ]
        ];
    }

    public function with($request)
    {
        return [
            'success' => true,
            'status' => 200
        ];
    }

    protected function get_files($files)
    {
        $links = [];
        foreach (explode(',', $files) as $file)
            $links[] = uploaded_asset($file);
        return $links;
    }
}
