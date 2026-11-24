<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreUserNotificationRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     *
     * @return bool
     */
    public function authorize()
    {
        return true;
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array
     */
    public function rules()
    {
        return [
            'title' => ['required', 'string', 'max:255'],
            'text' => ['required', 'string', 'max:10000'],
            'item_type' => ['required', 'in:no_type,Category,Coupon,Product'],
            'category_id' => ['required_if:item_type,Category', 'exists:categories,id'],
            'coupon_id' => ['required_if:item_type,Coupon', 'exists:coupons,id'],
            'product_id' => ['required_if:item_type,Product', 'exists:products,id'],
        ];
    }
}
