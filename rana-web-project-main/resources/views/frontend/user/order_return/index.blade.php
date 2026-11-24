@extends('frontend.layouts.user_panel')

@section('panel_content')
<div class="card shadow-none rounded-0 border">
    <div class="card-header border-bottom-0">
        <h5 class="mb-0 fs-20 fw-700 text-dark">{{ translate('Order Returns') }}</h5>
    </div>
    <div class="card-body">
        <table class="table aiz-table mb-0">
            <thead class="text-gray fs-12">
                <tr>
                    <th class="pl-0">{{ translate('ID')}}</th>
                    <th data-breakpoints="md">{{ translate('Date')}}</th>
                    <th>{{ translate('Amount')}}</th>
                    <th data-breakpoints="md">{{ translate('Status')}}</th>
                    <!-- <th data-breakpoints="md">{{ translate('Qr')}}</th> -->
                    <th class="text-right pr-0">{{ translate('Options')}}</th>
                </tr>
            </thead>
            <tbody class="fs-14">
                @foreach ($orders as $key => $order)
                @if (count($order->order_return_products) > 0)
                <tr>
                    <!-- Code -->
                    <td class="pl-0">
                        {{ $order->id }}
                    </td>
                    <!-- Date -->
                    <td class="text-secondary">{{ Carbon\Carbon::parse($order->created_at)->format("Y-m-d") }}</td>
                    <!-- Amount -->
                    <td class="fw-700">
                        {{ single_price($order->total) }}
                    </td>
                    <!-- Delivery Status -->
                    <td class="fw-700">
                        {{ translate(ucfirst(str_replace('_', ' ', $order->status))) }}
                        @if($order->status != 'pending')
                        <span class="ml-2" style="color:green"><strong>*</strong></span>
                        @endif
                    </td>
                    <!-- qr -->
                    <!-- Options -->
                    <!-- <td> -->
                        <!-- <a href="{{route('generateOrderQr', $order->id)}}" class="btn btn-soft-info btn-icon btn-circle btn-sm hov-svg-white" title="{{ translate('QR Code') }}" target="_blank"> -->
                            <!-- <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" fill="currentColor" class="bi bi-qr-code" viewBox="0 0 16 16"> -->
                                <!-- <path d="M2 2h2v2H2V2Z" /> -->
                                <!-- <path d="M6 0v6H0V0h6ZM5 1H1v4h4V1ZM4 12H2v2h2v-2Z" /> -->
                                <!-- <path d="M6 10v6H0v-6h6Zm-5 1v4h4v-4H1Zm11-9h2v2h-2V2Z" /> -->
                                <!-- <path d="M10 0v6h6V0h-6Zm5 1v4h-4V1h4ZM8 1V0h1v2H8v2H7V1h1Zm0 5V4h1v2H8ZM6 8V7h1V6h1v2h1V7h5v1h-4v1H7V8H6Zm0 0v1H2V8H1v1H0V7h3v1h3Zm10 1h-1V7h1v2Zm-1 0h-1v2h2v-1h-1V9Zm-4 0h2v1h-1v1h-1V9Zm2 3v-1h-1v1h-1v1H9v1h3v-2h1Zm0 0h3v1h-2v1h-1v-2Zm-4-1v1h1v-2H7v1h2Z" /> -->
                                <!-- <path d="M7 12h1v3h4v1H7v-4Zm9 2v2h-3v-1h2v-1h1Z" /> -->
                            <!-- </svg> -->
                        <!-- </a> -->
                    <!-- </td> -->
                    <td class="text-right pr-0">
                       {{-- @if ($order->status == 'pending')
                        <form action="{{route('order_return.destroy', encrypt($order->id))}}" method="POST" id="{{$order->id}}" enctype="multipart/form-data">
                        <input name="_method" type="hidden" value="DELETE">
                        @csrf
                        <a onclick="deleteOrderReturn({{$order->id}})" class="btn btn-soft-danger btn-icon btn-circle btn-sm hov-svg-white" title="{{ translate('Cancel') }}">
                            <svg xmlns="http://www.w3.org/2000/svg" width="9.202" height="12" viewBox="0 0 9.202 12">
                                <path id="Path_28714" data-name="Path 28714" d="M15.041,7.608l-.193,5.85a1.927,1.927,0,0,1-1.933,1.864H9.243A1.927,1.927,0,0,1,7.31,13.46L7.117,7.608a.483.483,0,0,1,.966-.032l.193,5.851a.966.966,0,0,0,.966.929h3.672a.966.966,0,0,0,.966-.931l.193-5.849a.483.483,0,1,1,.966.032Zm.639-1.947a.483.483,0,0,1-.483.483H6.961a.483.483,0,1,1,0-.966h1.5a.617.617,0,0,0,.615-.555,1.445,1.445,0,0,1,1.442-1.3h1.126a1.445,1.445,0,0,1,1.442,1.3.617.617,0,0,0,.615.555h1.5a.483.483,0,0,1,.483.483ZM9.913,5.178h2.333a1.6,1.6,0,0,1-.123-.456.483.483,0,0,0-.48-.435H10.516a.483.483,0,0,0-.48.435,1.6,1.6,0,0,1-.124.456ZM10.4,12.5V8.385a.483.483,0,0,0-.966,0V12.5a.483.483,0,1,0,.966,0Zm2.326,0V8.385a.483.483,0,0,0-.966,0V12.5a.483.483,0,1,0,.966,0Z" transform="translate(-6.478 -3.322)" fill="#d43533" />
                            </svg>
                        </a>
                        </form> 
                        <!-- <a class="btn btn-soft-primary btn-icon btn-circle btn-sm" href="{{route('order_return.edit',encrypt($order->id))}}" title="{{ translate('Edit') }}"> -->
                            <!-- <i class="las la-edit"></i> -->
                        <!-- </a> -->
                        @endif--}}
                        <a href="{{route('order_return.show', encrypt($order->id))}}" class="btn btn-soft-info btn-icon btn-circle btn-sm hov-svg-white" title="{{ translate('Order Details') }}">
                            <svg xmlns="http://www.w3.org/2000/svg" width="12" height="10" viewBox="0 0 12 10">
                                <g id="Group_24807" data-name="Group 24807" transform="translate(-1339 -422)">
                                    <rect id="Rectangle_18658" data-name="Rectangle 18658" width="12" height="1" transform="translate(1339 422)" fill="#3490f3" />
                                    <rect id="Rectangle_18659" data-name="Rectangle 18659" width="12" height="1" transform="translate(1339 425)" fill="#3490f3" />
                                    <rect id="Rectangle_18660" data-name="Rectangle 18660" width="12" height="1" transform="translate(1339 428)" fill="#3490f3" />
                                    <rect id="Rectangle_18661" data-name="Rectangle 18661" width="12" height="1" transform="translate(1339 431)" fill="#3490f3" />
                                </g>
                            </svg>
                        </a>
                        <a class="btn btn-soft-warning btn-icon btn-circle btn-sm hov-svg-white" href="{{ route('order_return.download', $order->order_id) }}" target="_blank" title="{{ translate('Download DHL Label') }}">
                            <svg xmlns="http://www.w3.org/2000/svg" width="12" height="12.001" viewBox="0 0 12 12.001">
                                <g id="Group_24807" data-name="Group 24807" transform="translate(-1341 -424.999)">
                                    <path id="Union_17" data-name="Union 17" d="M13936.389,851.5l.707-.707,2.355,2.355V846h1v7.1l2.306-2.306.707.707-3.538,3.538Z" transform="translate(-12592.95 -421)" fill="#f3af3d"/>
                                    <rect id="Rectangle_18661" data-name="Rectangle 18661" width="12" height="1" transform="translate(1341 436)" fill="#f3af3d"/>
                                </g>
                            </svg>
                        </a>
                    </td>
                </tr>
                @endif
                @endforeach
            </tbody>
        </table>
        <!-- Pagination -->
        <div class="aiz-pagination mt-2">
            {{ $orders->links() }}
        </div>
    </div>
</div>
@endsection

@section('modal')
<!-- Delete modal -->
@include('modals.delete_modal')

<!-- Order details modal -->
<div class="modal fade" id="order_details" tabindex="-1" role="dialog" aria-labelledby="exampleModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-xl" role="document">
        <div class="modal-content">
            <div id="order-details-modal-body">

            </div>
        </div>
    </div>
</div>

@endsection

@section('script')
<script type="text/javascript">
    function deleteOrderReturn(id){
        console.log(id);
        if(confirm('Are you sure?')){
            document.getElementById(id).submit();
        } 
    }
    $('#order_details').on('hidden.bs.modal', function() {
        location.reload();
    })
</script>
@endsection