@extends('backend.layouts.app')

@section('content')


<div class="row">
    <div class="col-lg-8 mx-auto">
        <div class="card">
            <div class="card-header">
                <h5 class="mb-0 h6">{{translate('Notification Information')}}</h5>
            </div>
            <div class="card-body">
                <form class="form-horizontal" action="{{ route('notification.store') }}" method="POST" enctype="multipart/form-data">
                	@csrf
                    <div class="form-group row">
                        <label class="col-md-3 col-form-label">{{translate('Title')}}</label>
                        <div class="col-md-9">
                            <input type="text" placeholder="{{translate('Title')}}" id="title" name="title" class="form-control" required>
                        </div>
                        @error('title')
                        <span class="text-danger">{{$message }}</span>
                        @enderror
                    </div>
                    <div class="form-group row">
                        <label class="col-md-3 col-form-label">{{translate('Text')}}</label>
                        <div class="col-md-9">
                            <textarea type="text" placeholder="{{translate('Text')}}" id="text" name="text" class="form-control" rows="3"></textarea>
                        </div>
                        @error('text')
                        <span class="text-danger">{{$message }}</span>
                        @enderror
                    </div>
                    <div class="form-group row">
                        <label class="col-md-3 col-form-label">{{translate('Type')}}</label>
                        <div class="col-md-9">
                            <select class="select2 type-select form-control aiz-selectpicker" name="item_type" data-toggle="select2" data-placeholder="Choose ..." data-live-search="true">
                                <option value="no_type">{{ translate('No Type') }}</option>
                                <option value="Product">{{ translate('Product') }}</option>
                                <option value="Category">{{ translate('Category') }}</option>
                                <option value="Coupon">{{ translate('Coupon') }}</option>
                            </select>
                        </div>
                        @error('item_type')
                        <span class="text-danger">{{$message }}</span>
                        @enderror
                    </div>
                    <div class="form-group row Category-div" style="display: none;">
                        <label class="col-md-3 col-form-label">{{translate('Category')}}</label>
                        <div class="col-md-9">
                            <select class="select2 form-control aiz-selectpicker" name="category_id" data-toggle="select2" data-placeholder="Choose ..." data-live-search="true">
                                @foreach($categories as $category)
                                <option value="{{$category->id}}">{{ $category->name }}</option>
                                @endforeach
                            </select>
                        </div>
                        @error('category_id')
                        <span class="text-danger">{{$message }}</span>
                        @enderror
                    </div>
                    <div class="form-group row Product-div" style="display: none;">
                        <label class="col-md-3 col-form-label">{{translate('Product')}}</label>
                        <div class="col-md-9">
                            <select class="select2 form-control aiz-selectpicker" name="product_id" data-toggle="select2" data-placeholder="Choose ..." data-live-search="true">
                                @foreach($products as $product)
                                <option value="{{$product->id}}">{{ $product->name }}</option>
                                @endforeach
                            </select>
                        </div>
                        @error('product_id')
                        <span class="text-danger">{{$message }}</span>
                        @enderror
                    </div>
                    <div class="form-group row Coupon-div" style="display: none;">
                        <label class="col-md-3 col-form-label">{{translate('Coupon')}}</label>
                        <div class="col-md-9">
                            <select class="select2 form-control aiz-selectpicker" name="coupon_id" data-toggle="select2" data-placeholder="Choose ..." data-live-search="true">
                                @foreach($coupons as $coupon)
                                <option value="{{$coupon->id}}">{{ $coupon->code }}</option>
                                @endforeach
                            </select>
                        </div>
                        @error('coupon_id')
                        <span class="text-danger">{{$message }}</span>
                        @enderror
                    </div>
                    <div class="form-group mb-0 text-right">
                        <button type="submit" class="btn btn-primary">{{translate('Save')}}</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>
@endsection
@section('script')
<script type="text/javascript"> 
$('.type-select').on('change', function(event) {
    if(this.value && this.value !== 'no_type'){
        $(`.Category-div`).hide();
        $(`.Product-div`).hide();
        $(`.Coupon-div`).hide();
        $(`.${this.value}-div`).show();
    } else if (this.value && this.value === 'no_type') {
        $(`.Category-div`).hide();
        $(`.Product-div`).hide();
        $(`.Coupon-div`).hide();
    }
    console.log('value ', this.value);
});
</script>
@endsection
