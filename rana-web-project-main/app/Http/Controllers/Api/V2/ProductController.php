<?php

namespace App\Http\Controllers\Api\V2;

use App\Http\Resources\V2\ClassifiedProductDetailCollection;
use App\Http\Resources\V2\ClassifiedProductMiniCollection;
use Cache;
use App\Models\Shop;
use App\Models\Color;
use App\Models\Product;
use App\Models\FlashDeal;
use Illuminate\Http\Request;
use App\Utility\SearchUtility;
use App\Utility\CategoryUtility;
use App\Http\Resources\V2\ProductCollection;
use App\Http\Resources\V2\FlashDealCollection;
use App\Http\Resources\V2\ProductMiniCollection;
use App\Http\Resources\V2\ProductDetailCollection;
use App\Http\Resources\V2\DigitalProductDetailCollection;
use App\Models\CustomerProduct;
use App\Models\ProductStock;
use DB;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rule;

class ProductController extends Controller
{

    public function filterProducts(Request $request)
    {
        $validator = Validator::make(
            $request->all(),
            [
                'category_id' => 'sometimes|exists:categories,id',
                'brand_id' => 'sometimes|exists:brands,id',
                'flash_id' => 'sometimes|exists:flash_deals,id',
                'related_product_id' => 'sometimes|exists:products,id',
                'search' => 'sometimes|string',
                'rate' => 'sometimes|integer|min:1|max:5',
                'price_from' => 'sometimes|nullable|numeric',
                'price_to' => 'sometimes|nullable|numeric|min:'.($request->price_from ?? 0),
                'sort' => Rule::in(['ASC','DESC'])
            ]
        );
        if ($validator->fails()) {
            //not validated input
            $error = $validator->errors()->first();
            return $this->failed($error);
        }
        $query = Product::when(isset($request->category_id), function($query) use($request){
            $category_ids = CategoryUtility::children_ids($request->category_id);
            $category_ids ? array_push($category_ids, $request->category_id) : $category_ids[0] = $request->category_id;
            return $query->whereIn('category_id', $category_ids);
        })->when(isset($request->brand_id), function($query) use($request){
            return $query->where('brand_id', $request->brand_id);
        })->when(isset($request->flash_id), function($query) use($request){
            $product_ids = FlashDeal::whereId($request->flash_id)->first()
            ->flash_deal_products->pluck('product_id')->toArray();
            return $query->whereIn('id', $product_ids);
        })->when(isset($request->related_product_id), function($query) use($request){
            $product = Product::whereId($request->related_product_id)->select('category_id')->first();
            return $query->where('category_id', $product->category_id)
            ->where('id', '!=', $request->related_product_id)->physical();
        })->when(isset($request->search), function($query) use($request){
            return $query->where(function($q) use($request){
                return $q->where('name', 'like', "%$request->search%")
                ->orWhere('description', 'like', "%$request->search%")
                ->orWhere('tags', 'like', "%$request->search%")
                ->orWhere('meta_title', 'like', "%$request->search%")
                ->orWhere('meta_description', 'like', "%$request->search%")
                ->orWhere('slug', 'like', "%$request->search%");
            });
        })->when(isset($request->rate), function($query) use($request){
            return $query->whereHas('reviews', function($q) use($request){
                $q->selectRaw('avg(rating) as average_rating')
                ->havingRaw("average_rating >= $request->rate AND average_rating <= ".($request->rate + 0.9));
            });
        })->when(isset($request->price_from), function($query) use($request){
            return $query->where('unit_price', '>=', $request->price_from);
        })->when(isset($request->price_to), function($query) use($request){
            return $query->where('unit_price', '<=', $request->price_to);
        })->orderBy('created_at', $request->sort ?? 'DESC')
        ->physical()->where('published', 1);        
        return new ProductMiniCollection(filter_products($query)->paginate($request->perPage ?? 12));
    }
    public function index()
    {
        return new ProductMiniCollection(Product::latest()->paginate(10));
    }

    public function show($id)
    {
        return new ProductDetailCollection(Product::where('id', $id)->orWhere('slug', $id)->get());
        // if (Product::findOrFail($id)->digital==0) {
        //     return new ProductDetailCollection(Product::where('id', $id)->get());
        // }elseif (Product::findOrFail($id)->digital==1) {
        //     return new DigitalProductDetailCollection(Product::where('id', $id)->get());
        // }
    }


    // public function admin()
    // {
    //     return new ProductCollection(Product::where('added_by', 'admin')->latest()->paginate(10));
    // }

    public function seller($id, Request $request)
    {
        $shop = Shop::findOrFail($id);
        $products = Product::where('added_by', 'seller')->where('user_id', $shop->user_id);
        if ($request->name != "" || $request->name != null) {
            $products = $products->where('name', 'like', '%' . $request->name . '%');
        }
        $products->where('published', 1);
        return new ProductMiniCollection($products->latest()->paginate(10));
    }

    public function category($id, Request $request)
    {
        $category_ids = CategoryUtility::children_ids($id);
        $category_ids[] = $id;

        $products = Product::whereIn('category_id', $category_ids)->physical();

        if ($request->name != "" || $request->name != null) {
            $products = $products->where('name', 'like', '%' . $request->name . '%');
        }
        $products->where('published', 1);
        return new ProductMiniCollection(filter_products($products)->latest()->paginate(10));
    }


    public function brand($id, Request $request)
    {
        $products = Product::where('brand_id', $id)->physical();
        if ($request->name != "" || $request->name != null) {
            $products = $products->where('name', 'like', '%' . $request->name . '%');
        }

        return new ProductMiniCollection(filter_products($products)->latest()->paginate(10));
    }

    public function todaysDeal()
    {
        return Cache::remember('app.todays_deal', 86400, function () {
            $products = Product::where('todays_deal', 1)->physical();
            return new ProductMiniCollection(filter_products($products)->limit(20)->latest()->get());
        });
    }

    public function flashDeal()
    {
        return Cache::remember('app.flash_deals', 86400, function () {
            $flash_deals = FlashDeal::where('status', 1)->where('featured', 1)->where('start_date', '<=', strtotime(date('d-m-Y')))->where('end_date', '>=', strtotime(date('d-m-Y')))->get();
            return new FlashDealCollection($flash_deals);
        });
    }

    public function featured()
    {
        $products = Product::where('featured', 1)->physical();
        return new ProductMiniCollection(filter_products($products)->latest()->paginate(10));
    }

    public function digital()
    {
        $products = Product::digital();
        return new ProductMiniCollection(filter_products($products)->latest()->paginate(10));
    }

    

    public function bestSeller()
    {
        return Cache::remember('app.best_selling_products', 86400, function () {
            $products = Product::where('published', 1)->physical()->orderBy('num_of_sale', 'desc');
            return new ProductMiniCollection(filter_products($products)->limit(20)->get());
        });
    }

    public function related($id)
    {
        // return Cache::remember("app.related_products-$id", 86400, function () use ($id) {
            $product = Product::whereId($id)->orWhere('slug', $id)->firstOrFail();
            $products = Product::where('category_id', $product->category_id)->where('id', '!=', $id)->physical();
            return new ProductMiniCollection(filter_products($products)->limit(10)->get());
        // });
    }

    public function topFromSeller($id)
    {
        return Cache::remember("app.top_from_this_seller_products-$id", 86400, function () use ($id) {
            $product = Product::find($id);
            $products = Product::where('user_id', $product->user_id)->orderBy('num_of_sale', 'desc')->physical();

            return new ProductMiniCollection(filter_products($products)->limit(10)->get());
        });
    }


    public function search(Request $request)
    {
        $category_ids = [];
        $brand_ids = [];

        if ($request->categories != null && $request->categories != "") {
            $category_ids = explode(',', $request->categories);
        }

        if ($request->brands != null && $request->brands != "") {
            $brand_ids = explode(',', $request->brands);
        }

        $sort_by = $request->sort_key;
        $name = $request->name;
        $min = $request->min;
        $max = $request->max;


        $products = Product::query();

        $products->where('published', 1)->physical();

        if (!empty($brand_ids)) {
            $products->whereIn('brand_id', $brand_ids);
        }

        if (!empty($category_ids)) {
            $n_cid = [];
            foreach ($category_ids as $cid) {
                $n_cid = array_merge($n_cid, CategoryUtility::children_ids($cid));
            }

            if (!empty($n_cid)) {
                $category_ids = array_merge($category_ids, $n_cid);
            }

            $products->whereIn('category_id', $category_ids);
        }

        if ($name != null && $name != "") {
            $products->where(function ($query) use ($name) {
                foreach (explode(' ', trim($name)) as $word) {
                    $query->where('name', 'like', '%' . $word . '%')->orWhere('tags', 'like', '%' . $word . '%')->orWhereHas('product_translations', function ($query) use ($word) {
                        $query->where('name', 'like', '%' . $word . '%');
                    });
                }
            });
            SearchUtility::store($name);
        }

        if ($min != null && $min != "" && is_numeric($min)) {
            $products->where('unit_price', '>=', $min);
        }

        if ($max != null && $max != "" && is_numeric($max)) {
            $products->where('unit_price', '<=', $max);
        }

        switch ($sort_by) {
            case 'price_low_to_high':
                $products->orderBy('unit_price', 'asc');
                break;

            case 'price_high_to_low':
                $products->orderBy('unit_price', 'desc');
                break;

            case 'new_arrival':
                $products->orderBy('created_at', 'desc');
                break;

            case 'popularity':
                $products->orderBy('num_of_sale', 'desc');
                break;

            case 'top_rated':
                $products->orderBy('rating', 'desc');
                break;

            default:
                $products->orderBy('created_at', 'desc');
                break;
        }

        return new ProductMiniCollection(filter_products($products)->paginate(10));
    }

    public function variantPrice(Request $request)
    {
        $product = Product::findOrFail($request->id);
        $str = '';
        $tax = 0;

        if ($request->has('color') && $request->color != "") {
            $str = Color::where('code', '#' . $request->color)->first()->name;
        }

        $var_str = str_replace(',', '-', $request->variants);
        $var_str = str_replace(' ', '', $var_str);

        if ($var_str != "") {
            $temp_str = $str == "" ? $var_str : '-' . $var_str;
            $str .= $temp_str;
        }


        $product_stock = $product->stocks->where('variant', $str)->first();
        $price = $product_stock->price;
        $stockQuantity = $product_stock->qty;


        //discount calculation
        $discount_applicable = false;

        if ($product->discount_start_date == null) {
            $discount_applicable = true;
        } elseif (
            strtotime(date('d-m-Y H:i:s')) >= $product->discount_start_date &&
            strtotime(date('d-m-Y H:i:s')) <= $product->discount_end_date
        ) {
            $discount_applicable = true;
        }

        if ($discount_applicable) {
            if ($product->discount_type == 'percent') {
                $price -= ($price * $product->discount) / 100;
            } elseif ($product->discount_type == 'amount') {
                $price -= $product->discount;
            }
        }

        foreach ($product->taxes as $product_tax) {
            if ($product_tax->tax_type == 'percent') {
                $tax += ($price * $product_tax->tax) / 100;
            } elseif ($product_tax->tax_type == 'amount') {
                $tax += $product_tax->tax;
            }
        }
        $price += $tax;

        return response()->json([
            'product_id' => $product->id,
            'variant' => $str,
            'price' => (float)convert_price($price),
            'price_string' => format_price(convert_price($price)),
            'stock' => intval($stockQuantity),
            'image' => $product_stock->image == null ? "" : uploaded_asset($product_stock->image)
        ]);
    }

    public function get_variant_images(Request $request)
    {
        $variant = ProductStock::whereVariant($request->variant)
        ->whereProductId($request->product_id)->first();
        if($variant == null)
            return null;
        $data = collect(explode(',', $variant->image))->map(function ($data) use($variant){
            return[
                "url" => uploaded_asset($data),
                "placeholder" => $variant->variant
            ];
        });
        return $data;
    }

    public function newArrived(Request $request)
    {
        return Cache::remember('app.new_arrived_products', 86400, function ()use($request) {
            $products = Product::physical();
            return new ProductMiniCollection(filter_products($products)->latest()->paginate(12));
        });
    }

    public function get_product_rate($id)
    {
        $product = Product::findOrFail($id);
        $rate = $product->reviews()
        ->selectRaw('avg(rating) as average')
        ->selectRaw('count(rating) as total')->first();
        return response()->json([
            'result' => true,
            'message' => translate('Success'),
            'data' => $rate
        ]);
    }

    public function mostPurchasedProducts()
    {
        $products = Product::rightJoin('order_details', 'order_details.product_id', 'products.id')
        ->where('order_details.payment_status', 'like', 'paid')
        ->where('products.id', '!=', null)
        ->groupBy('order_details.product_id')
        ->orderByDesc('purchase_count')
        ->select(
            'products.id as id',
            'products.description as description',
            'products.thumbnail_img as thumbnail_img',
            'products.rating as rating',
            'products.choice_options as choice_options',
            'products.colors as colors',
            'products.num_of_sale as num_of_sale',
            'products.unit_price as unit_price',
            'products.discount_start_date as discount_start_date',
            'products.discount_end_date as discount_end_date',
            'products.discount_type as discount_type',
            'products.discount as discount',
            DB::raw('sum(order_details.quantity) as purchase_count')
        )
        ->with('taxes', 'category', 'stocks')
        ->take(10)->get();
        // return $products;
        return new ProductMiniCollection($products);
    }

    // public function home()
    // {
    //     return new ProductCollection(Product::inRandomOrder()->physical()->take(50)->get());
    // }
}
