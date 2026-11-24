<?php

namespace App\Http\Controllers;

use App\Models\Order;
use App\Models\ReturnRequest;
use Auth;
use Illuminate\Http\Request;

class ReturnRequestController extends Controller
{
    /**
     * Display a listing of the resource.
     *
     * @return \Illuminate\Http\Response
     */

    public function index()
    {
        $return_requests = ReturnRequest::latest()->paginate(15);

        $orders = Order::where('user_id', Auth::user()->id)->orderBy('code', 'desc')->get();
        $addresses = Auth::user()->addresses;

        return view('frontend.return_requests.index', compact('return_requests', 'addresses', 'orders'));
    }

    public function index_backend()
    {
        $return_requests = ReturnRequest::latest()->paginate(15);
        return view('backend.customer.return_requests.index', compact('return_requests'));
    }

    /**
     * Show the form for creating a new resource.
     *
     * @return \Illuminate\Http\Response
     */
    public function create()
    {
        //
    }

    /**
     * Store a newly created resource in storage.
     *
     * @param \Illuminate\Http\Request $request
     * @return \Illuminate\Http\Response
     */
    public function store(Request $request)
    {
        $return_request = new ReturnRequest();
        $return_request->user_id = Auth::user()->id;
        $return_request->order_id = $request->order;
        $return_request->address_id = $request->address;
        $return_request->message = $request->message;
        $return_request->status = '0';
        $return_request->viewed = '0';
        if ($return_request->save()) {
            flash(translate('Request has been sent successfully'))->success();
            return redirect()->route('return_requests');
        } else {
            flash(translate('Something went wrong'))->error();
            return back();
        }
    }

    /**
     * Display the specified resource.
     *
     * @param int $id
     * @return \Illuminate\Http\Response
     */
    public function show($id)
    {
        //
    }

    /**
     * Show the form for editing the specified resource.
     *
     * @param int $id
     * @return \Illuminate\Http\Response
     */
    public function edit($id)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     *
     * @param \Illuminate\Http\Request $request
     * @param int $id
     * @return \Illuminate\Http\Response
     */
    public function update(Request $request, $id)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     *
     * @param int $id
     * @return \Illuminate\Http\Response
     */
    public function destroy($id)
    {
        //
    }
}
