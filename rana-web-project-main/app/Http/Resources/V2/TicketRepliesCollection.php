<?php

namespace App\Http\Resources\V2;

use App\Models\Attribute;
use App\Models\Color;
use Carbon\Carbon;
use Illuminate\Http\Resources\Json\ResourceCollection;

class TicketRepliesCollection extends ResourceCollection
{
    public function toArray($request)
    {
        return [
            'data' => $this->collection->map(function($data) {
                return [
                    'id' => $data->id,
                    'name' => $data->user->name,
                    'user_id' => $data->user_id,
                    'image' => $data->user->avatar,
                    'reply' => $data->reply,
                    'date' => Carbon::parse($data->created_at)->format("Y-m-d H:i"),
                    'files' => $data->files ? $this->get_files($data->files) : []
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

    protected function get_files($files)
    {
        $links = [];
        foreach(explode(',', $files) as $file)
            $links[] = uploaded_asset($file);
        return $links;
    }
}
