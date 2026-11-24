@extends('backend.layouts.app')

@section('content')

    <div class="row">
        <div class="col-lg-8 mx-auto">
            <div class="card">
                <div class="card-header">
                    <h1 class="mb-0 h6">{{translate('Shipping cost per KG')}}</h1>
                </div>
                <div class="card-body">
                    <form class="form-horizontal" action="{{ route('shipping_cost.update') }}" method="POST"
                          enctype="multipart/form-data">
                        @csrf
                        <div class="form-group row">
                            <label class="col-sm-3 col-from-label">{{translate('DHL')}}</label>
                            <div class="col-sm-9">
                                <input type="number" name="dhl_shipping_cost" class="form-control" value="{{ get_setting('dhl_shipping_cost') ?? old('dhl_shipping_cost') ?? 0 }}">
                            </div>
                            @error('dhl_shipping_cost')
                            <span class="text-danger">{{$message }}</span>
                            @enderror
                        </div>
                        <div class="form-group row">
                            <label class="col-sm-3 col-from-label">{{translate('DHL Express')}}</label>
                            <div class="col-sm-9">
                                <input type="number" name="dhl_express_shipping_cost" class="form-control" value="{{ get_setting('dhl_express_shipping_cost') ?? old('dhl_express_shipping_cost') ?? 0 }}">
                            </div>
                            @error('dhl_express_shipping_cost')
                            <span class="text-danger">{{$message }}</span>
                            @enderror
                        </div>
                        <div class="text-right">
    						<button type="submit" class="btn btn-primary">{{ translate('Update') }}</button>
    					</div>
                    </form>
                </div>
            </div>
        </div>
    </div>

@endsection
