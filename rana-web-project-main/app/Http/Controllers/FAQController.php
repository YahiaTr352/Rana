<?php

namespace App\Http\Controllers;

use App\Models\Faq;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class FAQController extends Controller
{
    /**
     * Display a listing of the resource.
     *
     * @return \Illuminate\Http\Response
     */
    public function index()
    {
        return view('backend.FAQ.index', ['faqs' => FAQ::get()]);
    }

    public function create()
    {
        return view('backend.FAQ.create');
    }

    /**
     * Store a newly created resource in storage.
     *
     * @param  \Illuminate\Http\Request  $request
     * @return \Illuminate\Http\Response
     */
    public function store(Request $request)
    {
        $validator = Validator::make(
            $request->all(),
            [
                'question' => 'required|string|max:100',
                'answer' => 'required|string|max:1000',
                'button' => 'required|string|in:publish,unpublish'
            ]
        );
        if ($validator->fails()) {
            $error = $validator->errors()->first();
            flash(translate($error))->error();
            return back();
        } 
        $faq = Faq::create([
            'question' => $request->question,
            'answer' => $request->answer,
            'published' => $request->button == 'publish' ? true : false
        ]);
        flash(translate('FAQ has been added successfully'))->success();
        return redirect()->route('faq_admin.index');
    }

    /**
     * Display the specified resource.
     *
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function show($id)
    {
        $faq = Faq::find($id);
        return view('backend.FAQ.show', ['faq' => $faq]);
    }

    public function edit($id)
    {
        $faq = Faq::find($id);
        return view('backend.FAQ.edit', ['faq' => $faq]);
    }

    /**
     * Update the specified resource in storage.
     *
     * @param  \Illuminate\Http\Request  $request
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function update(Request $request, $id)
    {
        $validator = Validator::make(
            $request->all(),
            [
                'question' => 'required|string|max:100',
                'answer' => 'required|string|max:1000',
                'button' => 'required|string|in:publish,unpublish'
            ]
        );
        if ($validator->fails()) {
            $error = $validator->errors()->first();
            flash(translate($error))->error();
            return back();
        }
        Faq::whereId($id)->update([
            'question' => $request->question,
            'answer' => $request->answer,
            'published' => $request->button == 'publish' ? true : false
        ]);
        flash(translate('FAQ has been updated successfully'))->success();
        return redirect()->route('faq_admin.index');
    }

    /**
     * Remove the specified resource from storage.
     *
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function destroy($id)
    {
        Faq::whereId($id)->delete();
        flash(translate('FAQ has been deleted'))->success();
        return redirect()->route('faq_admin.index');
    }

    public function publish(Request $request)
    {
        Faq::whereId($request->id)->update(['published' => $request->status]);
        return true;
    }

    public function getFaqsMobile()
    {
        $faqs = Faq::wherePublished(true)->select('question' ,'answer')->get();
        return response()->json([
            'success' => true,
            'data' => ['faqs' => $faqs]
        ]);
    }
}
