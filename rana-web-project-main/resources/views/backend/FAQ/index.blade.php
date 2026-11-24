@extends('backend.layouts.app')
@section('content')
<div class="aiz-titlebar text-left mt-2 mb-3">
    <div class="row align-items-center">
        <div class="col-auto">
            <h1 class="h3">{{translate('All FAQ')}}</h1>
        </div>
        <div class="col text-right">
            <a href="{{ route('faq_admin.create') }}" class="btn btn-circle btn-info">
                <span>{{translate('Add New FAQ')}}</span>
            </a>
        </div>
    </div>
</div>
<br>
<div class="card">
    <table class="table aiz-table mb-0">
        <thead>
            <tr>
                <th>#</th>
                <th data-breakpoints="lg">{{ translate('Question') }}</th>
                <th data-breakpoints="lg">{{ translate('Answer') }}</th>
                <th data-breakpoints="lg">{{translate('Published')}}</th>
                <th data-breakpoints="sm" class="text-right">{{translate('Options')}}</th>
            </tr>
        </thead>
        <tbody>
            @foreach($faqs as $index => $faq)
            <tr>
                <td>{{ $index + 1 }}</td>
                <td>{{ $faq->question }}</td>
                <td>{{ $faq->answer }}</td>
                <td>
                    <label class="aiz-switch aiz-switch-success mb-0">
                        <input onchange="update_published(this)" value="{{ $faq->id }}" type="checkbox" <?php if ($faq->published == 1) echo "checked"; ?>>
                        <span class="slider round"></span>
                    </label>
                </td>
                <td class="text-right">
                    <a class="btn btn-soft-success btn-icon btn-circle btn-sm" href="{{ route('faq_admin.show', $faq->id) }}" title="{{ translate('View') }}">
                        <i class="las la-eye"></i>
                    </a>
                    <a class="btn btn-soft-primary btn-icon btn-circle btn-sm" href="{{route('faq_admin.edit', $faq->id)}}" title="{{ translate('Edit') }}">
                        <i class="las la-edit"></i>
                    </a>
                    <form action="{{route('faq_admin.destroy', $faq->id)}}" method="POST" id="{{$faq->id}}" enctype="multipart/form-data">
                    <input name="_method" type="hidden" value="DELETE">
                    @csrf
                    <a class="btn btn-soft-danger btn-icon btn-circle btn-sm" title="{{ translate('Delete') }}" onclick="deleteFaq({{$faq->id}})">
                        <i class="las la-trash"></i>
                    </a>
                    </form>
                </td>
            </tr>
            @endforeach
        </tbody>
    </table>
</div>
@endsection
@section('script')
<script>
    function deleteFaq(id){
        console.log(id);
        if(confirm('Are you sure?')){
            document.getElementById(id).submit();
        } 
    }
    function update_published(el) {
        if (el.checked) {
            var status = 1;
        } else {
            var status = 0;
        }
        $.post('{{ route('faq_admin.published') }}', {
                _token: '{{ csrf_token() }}',
                id: el.value,
                status: status
            },
            function(data) {
                if (data == 1) {
                    AIZ.plugins.notify('success', '{{ translate('
                        Published question successfully ') }}');
                } else {
                    AIZ.plugins.notify('danger', '{{ translate('
                        Something went wrong ') }}');
                }
            });
    }
</script>
@endsection