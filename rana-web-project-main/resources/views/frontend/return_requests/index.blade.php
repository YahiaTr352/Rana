@extends('frontend.layouts.user_panel')

@section('panel_content')

    <div class="aiz-titlebar mt-2 mb-4">
        <div class="row align-items-center">
            <div class="col-md-6">
                <h1 class="h3">{{ translate('Return requests') }}</h1>
            </div>
        </div>
    </div>

    <div class="row gutters-10">
        <div class="col-md-6 mb-3 mr-auto">
            <div class="p-3 rounded mb-3 c-pointer text-center bg-white shadow-sm hov-shadow-lg has-transition"
                 onclick="show_request_modal()">
              <span
                  class="size-60px rounded-circle mx-auto bg-secondary d-flex align-items-center justify-content-center mb-3">
                  <i class="las la-plus la-3x text-white"></i>
              </span>
                <div class="fs-18 text-primary">{{ translate('Send Return Order Request') }}</div>
            </div>
        </div>
    </div>

    <div class="card">
        <div class="card-header">
            <h5 class="mb-0 h6">{{ translate('Return Request history')}}</h5>
        </div>
        <div class="card-body">
            <table class="table aiz-table mb-0">
                <thead>
                <tr>
                    <th>#</th>
                    <th>{{ translate('Date') }}</th>
                    <th>{{ translate('Order')}}</th>
                    <th>{{ translate('Address')}}</th>
                    <th data-breakpoints="lg">{{ translate('Status')}}</th>
                    <th data-breakpoints="lg" width="60%">{{ translate('Message')}}</th>
                </tr>
                </thead>
                <tbody>
                @foreach ($return_requests as $key => $return_request)
                    <tr>
                        <td>{{ $key+1 }}</td>
                        <td>{{ date('d-m-Y', strtotime($return_request->created_at)) }}</td>
                        <td>{{ $return_request->order_id }}</td>
                        <td>{{ \App\Models\Address::find($return_request->address_id)->address }}</td>
                        <td>
                            @if ($return_request->status == 1)
                                <span class="badge badge-inline badge-success" >{{ translate('Accepted')}}</span>
                            @elseif ($return_request->status == 2)
                                <span class="badge badge-inline badge-danger" >{{ translate('Rejected')}}</span>
                            @else
                                <span class="badge badge-inline badge-info" >{{ translate('Pending')}}</span>
                            @endif
                        </td>
                        <td>
                            {{ $return_request->message }}
                        </td>
                    </tr>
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
    <div class="modal fade" id="request_modal" tabindex="-1" role="dialog" aria-labelledby="exampleModalLabel"
         aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="exampleModalLabel">{{ translate('Send A Return Request') }}</h5>
                    <button type="button" class="close" data-dismiss="modal" aria-label="Close"></button>
                </div>
                <form class="" action="{{ route('return_requests.store') }}" method="post">
                    @csrf
                    <div class="modal-body gry-bg px-3 pt-3">
                        <div class="row">
                            <div class="col-md-3">
                                <label>{{ translate('Order #')}} <span class="text-danger">*</span></label>
                            </div>
                            <div class="col-md-9">
                                <select lang="en" class="form-control mb-3" name="order" required>
                                    @foreach($orders as $order)
                                        <option value="{{$order->id}}"> #{{$order->id}}</option>
                                    @endforeach
                                </select>

                            </div>
                        </div>
                        <div class="row">
                            <div class="col-md-3">
                                <label>{{ translate('Address')}} <span class="text-danger">*</span></label>
                            </div>
                            <div class="col-md-9">
                                <select lang="en" class="form-control mb-3" name="address" required>
                                    @foreach($addresses as $address)
                                        <option value="{{$address->id}}"> #{{$address->address}}</option>
                                    @endforeach
                                </select>

                            </div>
                        </div>
                        <div class="row">
                            <div class="col-md-3">
                                <label>{{ translate('Message')}}</label>
                            </div>
                            <div class="col-md-9">
                                <textarea name="message" rows="8" class="form-control mb-3"></textarea>
                            </div>
                        </div>
                        <div class="form-group text-right">
                            <button type="submit" class="btn btn-sm btn-primary">{{translate('Send')}}</button>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </div>
@endsection

@section('script')
    <script type="text/javascript">
        function show_request_modal() {
            $('#request_modal').modal('show');
        }

        function show_message_modal(id) {
            $.post('{{ route('withdraw_request.message_modal') }}', {
                _token: '{{ @csrf_token() }}',
                id: id
            }, function (data) {
                $('#message_modal .modal-content').html(data);
                $('#message_modal').modal('show', {backdrop: 'static'});
            });
        }
    </script>
@endsection
