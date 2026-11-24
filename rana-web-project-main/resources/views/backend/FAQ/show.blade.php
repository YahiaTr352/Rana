@extends('backend.layouts.app')

@section('content')
<div>
    <form class="form form-horizontal mar-top" action="{{route('faq_admin.update', $faq->id)}}" method="POST" enctype="multipart/form-data" id="choice_form">
    <input name="_method" type="hidden" value="PUT">
        <div class="row gutters-5">
            <div class="col-lg-8">
                @csrf
                <input type="hidden" name="added_by" value="admin">
                <div class="card">
                    <div class="card-header">
                        <h5 class="mb-0 h6">{{translate('FAQ')}}</h5>
                    </div>
                    <div class="card-body">
                        <div class="form-group row">
                            <label class="col-md-3 col-from-label">{{translate('Question')}} <span class="text-danger">*</span></label>
                            <div class="col-md-8">
                                <input disabled type="text" value="{{$faq->question}}" maxlength="100" class="form-control" name="question" placeholder="{{ translate('Question') }}" required>
                            </div>
                        </div>
                        <div class="form-group row">
                            <label class="col-md-3 col-from-label">{{translate('Answer')}} <span class="text-danger">*</span></label>
                            <div class="col-md-8">
                                <textarea disabled maxlength="1000" name="answer" placeholder="{{translate('Answer')}}" rows="8" class="form-control">{{$faq->answer}}</textarea>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- <div class="col-12"> -->
            <!-- <div class="btn-toolbar float-right mb-3" role="toolbar" aria-label="Toolbar with button groups"> -->
                <!-- <div class="btn-group mr-2" role="group" aria-label="Third group"> -->
                    <!-- <button type="submit" name="button" value="unpublish" class="btn btn-primary action-btn">{{ translate('Update & Unpublish') }}</button> -->
                <!-- </div> -->
                <!-- <div class="btn-group" role="group" aria-label="Second group"> -->
                    <!-- <button type="submit" name="button" value="publish" class="btn btn-success action-btn">{{ translate('Update & Publish') }}</button> -->
                <!-- </div> -->
            <!-- </div> -->
        <!-- </div> -->
    </form>
</div>
@endsection