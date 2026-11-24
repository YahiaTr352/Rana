@extends('backend.layouts.app')
@section('content')
<!-- Order id -->
<div class="aiz-titlebar mb-4">
    <div class="row align-items-center">
        <div class="col-md-6">
            <h1 class="fs-20 fw-700 text-dark">{{ translate('Order Return id') }}: {{ $order->id }}</h1>
        </div>
    </div>
</div>

<!-- Order Summary -->
<div class="card rounded-0 shadow-none border mb-4">
    <div class="card-header border-bottom-0">
        <h5 class="fs-16 fw-700 text-dark mb-0">{{ translate('Order Return Summary') }}</h5>
    </div>
    <div class="card-body">
        <div class="row">

            <div class="col-lg-6">
                <table class="table-borderless table">
                    <tr>
                        <td class="w-50 fw-600">{{ translate('Order Return ID') }}:</td>
                        <td>{{ $order->id }}</td>
                    </tr>
                    <tr>
                        <td class="w-50 fw-600">{{ translate('Email') }}:</td>
                        @if ($order->order->user_id != null)
                        <td>{{ $order->order->user->email }}</td>
                        @endif
                    </tr>
                    <tr>
                        <td class="w-50 fw-600">{{ translate('Order Code') }}:</td>
                        <td>{{ $order->order->code }}</td>
                    </tr>
                </table>
            </div>
            <div class="col-lg-6">
                <table class="table-borderless table">
                    <tr>
                        <td class="w-50 fw-600">{{ translate('Date') }}:</td>
                        <td>{{ Carbon\Carbon::parse($order->created_at)->format("Y-m-d") }}</td>
                    </tr>
                    <tr>
                        <td class="w-50 fw-600">{{ translate('Status') }}:</td>
                        <td>{{ translate(ucfirst(str_replace('_', ' ', $order->status))) }}</td>
                    </tr>
                    <tr>
                        <td class="w-50 fw-600">{{ translate('Total amount') }}:</td>
                        <td>{{ single_price($order->total) }}
                        </td>
                    </tr>
                </table>
            </div>
        </div>
    </div>
</div>

<!-- Order Details -->
<!-- <div class="card rounded-0 shadow-none border mb-4"> -->
<!-- <div class="col-md-9"> -->
<!-- <form class="form form-horizontal mar-top" action="{{route('order_return.store')}}" method="POST" enctype="multipart/form-data" id="choice_form"> -->
<!-- @csrf -->
<!-- <input type="hidden" value="{{$order->id}}" name="order_id" /> -->
<div class="card rounded-0 shadow-none border mt-2 mb-4">
    <div class="card-header border-bottom-0">
        <h5 class="fs-16 fw-700 text-dark mb-0">{{ translate('Order Return Details') }}</h5>
    </div>
    <div class="card-body table-responsive">
        <table class="aiz-table table">
            <thead class="text-gray fs-12">
                <tr>
                    <th class="pl-0">#</th>
                    <th width="30%">{{ translate('Product') }}</th>
                    <th data-breakpoints="md">{{ translate('Variation') }}</th>
                    <th>{{ translate('Quantity') }}</th>
                    <th>{{ translate('Price') }}</th>
                </tr>
            </thead>
            <tbody class="fs-14">
                @foreach ($order->order_return_products as $key => $orderDetail)
                <tr>
                    <td class="pl-0">{{ sprintf('%02d', $key+1) }}</td>
                    <td>
                        @if ($orderDetail->product != null && $orderDetail->product->auction_product == 0)
                        <a href="{{ route('product', $orderDetail->product->slug) }}" target="_blank">{{ $orderDetail->product->getTranslation('name') }}</a>
                        @elseif($orderDetail->product != null && $orderDetail->product->auction_product == 1)
                        <a href="{{ route('auction-product', $orderDetail->product->slug) }}" target="_blank">{{ $orderDetail->product->getTranslation('name') }}</a>
                        @else
                        <strong>{{ translate('Product Unavailable') }}</strong>
                        @endif
                    </td>
                    <td>
                        {{ $orderDetail->order_detail->variation }}
                    </td>
                    <td>
                        {{ $orderDetail->quantity }}
                    </td>
                    <td class="fw-700">{{ single_price($orderDetail->price) }}</td>
                </tr>
                @endforeach
            </tbody>
        </table>
    </div>

</div>
<div class="card rounded-0 shadow-none border">
        <div class="card-header pt-4 border-bottom-0">
            <h5 class="mb-0 fs-18 fw-700 text-dark">{{ translate('Reason')}}</h5>
        </div>
        <div class="card-body">
            <div class="form-group row">
                <div class="col-md-10">
                    <p>{{$order->reason}}</p>
                </div>
            </div>
        </div>
    </div>
<div class="card rounded-0 shadow-none border mb-4">
    <div class="card-header border-bottom-0">
        <h5 class="fs-16 fw-700 text-dark mb-0">{{ translate('Change Order Return Status') }}</h5>
    </div>
    <div class="card-body">
        <form class="form form-horizontal mar-top" action="{{route('order_return_admin.update', $order->id)}}" method="POST" enctype="multipart/form-data" id="choice_form">
            <input name="_method" type="hidden" value="PUT">
            @csrf
            <div class="row">
                @php
                $statuses = ['pending', 'approved', 'picked_up', 'received'];
                @endphp
                <div class="col-lg-6">
                    <select class="form-control rounded-0" data-placeholder="{{ translate('Status') }}" name="status" id="status" required>
                        @foreach ($statuses as $key => $status)
                        <option <?php if($status == $order->status) echo "selected";?> value="{{ $status }}">{{ $status }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-lg-6">
                    <button type="submit" name="button" value="update" class="btn btn-success action-btn">{{ translate('Update') }}</button>
                </div>
            </div>
        </form>
    </div>
</div>
@endsection

@section('modal')
<!-- Product Review Modal -->
<div class="modal fade" id="product-review-modal">
    <div class="modal-dialog">
        <div class="modal-content" id="product-review-modal-content">

        </div>
    </div>
</div>


@endsection


@section('script')
<script type="text/javascript">
    $(document).on("change", ".check-all", function() {
        if (this.checked) {
            // Iterate each checkbox
            $('.check-one:checkbox').each(function() {
                this.checked = true;
            });
        } else {
            $('.check-one:checkbox').each(function() {
                this.checked = false;
            });
        }

    });
</script>
@endsection