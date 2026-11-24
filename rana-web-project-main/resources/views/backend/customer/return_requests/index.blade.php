@extends('backend.layouts.app')
@section('content')
    <div class="card">
        <div class="card-header">
            <h5 class="mb-0 h6">{{translate('Return Request')}}</h5>
        </div>
        <div class="card-body">
            <table class="table aiz-table mb-0">
                <thead>
                    <tr>
                        <th data-breakpoints="lg">#</th>
                        <th data-breakpoints="lg">{{translate('Date')}}</th>
                        <th>{{translate('User')}}</th>
                        <th>{{translate('Order #')}}</th>
                        <th>{{translate('Address')}}</th>
                        <th data-breakpoints="lg" width="40%">{{ translate('Message') }}</th>
                        <th data-breakpoints="lg">{{ translate('Status') }}</th>
                        <th data-breakpoints="lg" width="15%" class="text-right">{{translate('Options')}}</th>
                    </tr>
                </thead>
                <tbody>
                    @foreach($return_requests as $key => $return_request)
                        @php $user = \App\Models\User::find($return_request->user_id); @endphp
                        @if ($user && $user->shop)
                            <tr>
                                <td>{{ ($key+1) + ($return_requests->currentPage() - 1)*$return_requests->perPage() }}</td>
                                <td>{{ $return_request->created_at }}</td>
                                <td>{{ $user->name }}</td>
                                <td>{{ $return_request->order_id }}</td>
                                <td>{{ \App\Models\Address::find($return_request->address_id)->address }}</td>
                                <td>
                                    {{ $return_request->message }}
                                </td>
                                <td>
                                    @if ($return_request->status == 1)
                                    <span class="badge badge-inline badge-success">{{translate('Accepted')}}</span>
                                    @elseif ($return_request->status == 2)
                                        <span class="badge badge-inline badge-danger" >{{ translate('Rejected')}}</span>
                                    @else
                                    <span class="badge badge-inline badge-info">{{translate('Pending')}}</span>
                                    @endif
                                </td>
                                <td class="text-right">
                                    <a onclick="show_seller_payment_modal('{{$return_request->user_id}}','{{ $return_request->id }}');" class="btn btn-soft-warning btn-icon btn-circle btn-sm" href="javascript:void(0);" title="{{ translate('Accept Now') }}">
                                        <i class="las la-money-bill"></i>
                                    </a>
                                    @can('return_to_user')
                                        <a onclick="show_message_modal('{{ $return_request->id }}');" class="btn btn-soft-success btn-icon btn-circle btn-sm" href="javascript:void(0);" title="{{ translate('Message View') }}">
                                            <i class="las la-eye"></i>
                                        </a>
                                    @endcan
                                    @can('return_history')
                                        <a href="{{route('sellers.payment_history', encrypt($return_request->user_id))}}" class="btn btn-soft-primary btn-icon btn-circle btn-sm"  title="{{ translate('Payment History') }}">
                                            <i class="las la-history"></i>
                                        </a>
                                    @endcan
                                </td>
                            </tr>
                        @endif
                    @endforeach
                </tbody>
            </table>
            <div class="aiz-pagination">
                {{ $return_requests->links() }}
            </div>
        </div>
    </div>

@endsection

@section('modal')
<!-- payment Modal -->
<div class="modal fade" id="payment_modal">
  <div class="modal-dialog">
    <div class="modal-content" id="payment-modal-content">

    </div>
  </div>
</div>


<!-- Message View Modal -->
<div class="modal fade" id="message_modal">
  <div class="modal-dialog">
    <div class="modal-content" id="message-modal-content">

    </div>
  </div>
</div>


@endsection



@section('script')
  <script type="text/javascript">
      function show_seller_payment_modal(id, return_request_id){
          $.post('{{ route('withdraw_request.payment_modal') }}',{_token:'{{ @csrf_token() }}', id:id, return_request_id:return_request_id}, function(data){
              $('#payment-modal-content').html(data);
              $('#payment_modal').modal('show', {backdrop: 'static'});
              $('.demo-select2-placeholder').select2();
          });
      }

      function show_message_modal(id){
          $.post('{{ route('withdraw_request.message_modal') }}',{_token:'{{ @csrf_token() }}', id:id}, function(data){
              $('#message-modal-content').html(data);
              $('#message_modal').modal('show', {backdrop: 'static'});
          });
      }
  </script>

@endsection
