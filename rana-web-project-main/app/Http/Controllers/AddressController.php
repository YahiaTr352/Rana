<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Address;
use App\Models\City;
use App\Models\Country;
use App\Models\State;
use Auth;
use Illuminate\Support\Facades\Http;
use Log;

class AddressController extends Controller
{
    /**
     * Display a listing of the resource.
     *
     * @return \Illuminate\Http\Response
     */
    public function index()
    {
        //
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
     * @param  \Illuminate\Http\Request  $request
     * @return \Illuminate\Http\Response
     */
    public function store(Request $request)
    {
        // dd($request);
        $address = new Address;
        if($request->has('customer_id')){
            $address->user_id   = $request->customer_id;
        }
        else{
            $address->user_id   = Auth::user()->id;
        }
        $address->address          = $request->address;
        $address->country_id       = $request->country_id;
        $address->state_id         = $request->state_id ?? State::first()->id;
        $address->city_id          = $request->city_id;
        $address->longitude        = $request->longitude;
        $address->latitude         = $request->latitude;
        $address->postal_code      = $request->postal_code;
        $address->phone            = $request->phone;
        $address->country_code     = $request->country_code ?? null;
        $address->street           = $request->street;
        $address->building         = $request->building;
        $address->additional       = $request->additional;
        $address->floor            = $request->floor ?? 1;
        $address->apartment_number = $request->apartment_number ?? null;

        $address->save();

        flash(translate('Address info Stored successfully'))->success();
        return back();
    }

    /**
     * Display the specified resource.
     *
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function show($id)
    {
        //
    }

    /**
     * Show the form for editing the specified resource.
     *
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function edit($id)
    {
        $data['address_data'] = Address::findOrFail($id);
        $data['states'] = State::where('status', 1)->where('country_id', $data['address_data']->country_id)->get();
        $data['cities'] = City::where('status', 1)->where('state_id', $data['address_data']->state_id)->get();

        $returnHTML = view('frontend.partials.address_edit_modal', $data)->render();
        return response()->json(array('data' => $data, 'html'=>$returnHTML));
//        return ;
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
        // dd($request);
        $address = Address::findOrFail($id);

        $address->address       = $request->address;
        $address->country_id    = $request->country_id;
        // $address->state_id      = $request->state_id;
        $address->city_id       = $request->city_id;
        $address->longitude     = $request->longitude;
        $address->latitude      = $request->latitude;
        $address->postal_code   = $request->postal_code;
        $address->phone         = $request->phone;
        $address->country_code         = $request->country_code;
        $address->street         = $request->street;
        $address->building         = $request->building;
        $address->additional         = $request->additional;
        $address->floor            = $request->floor ?? 1;
        $address->apartment_number = $request->apartment_number ?? null;

        $address->save();

        flash(translate('Address info updated successfully'))->success();
        return back();
    }

    /**
     * Remove the specified resource from storage.
     *
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function destroy($id)
    {
        $address = Address::findOrFail($id);
        if(!$address->set_default){
            $address->delete();
            return back();
        }
        flash(translate('Default address can not be deleted'))->warning();
        return back();
    }

    public function getStates(Request $request) {
        $states = State::where('status', 1)->where('country_id', $request->country_id)->get();
        $html = '<option value="">'.translate("Select State").'</option>';

        foreach ($states as $state) {
            $html .= '<option value="' . $state->id . '">' . $state->name . '</option>';
        }

        echo json_encode($html);
    }

    public function getCities(Request $request) {
        $cities = City::where('status', 1)->where('name', 'like', "%$request->search%")
        ->where('country_id', $request->country_id)->take(10)->get();
        $html = '<option value="">'.translate("Select City").'</option>';

        foreach ($cities as $row) {
            $html .= '<option value="' . $row->id . '">' . $row->getTranslation('name') . '</option>';
        }

        echo json_encode($html);
    }

    public function set_default($id){
        foreach (Auth::user()->addresses as $key => $address) {
            $address->set_default = 0;
            $address->save();
        }
        $address = Address::findOrFail($id);
        $address->set_default = 1;
        $address->save();

        return back();
    }

    public function getCitiesByState($stateName)
    {
        $response = Http::get('https://maps.googleapis.com/maps/api/place/textsearch/json', [
            'query' => $stateName . ' cities',
            'key' => 'YOUR_API_KEY',
        ]);

        $results = $response->json()['results'];
        return $results;
    }

    public function getStatesByCountry($countryName)
    {
        $response = Http::get('https://maps.googleapis.com/maps/api/place/textsearch/json', [
            'query' => $countryName . ' states',
            'key' => 'YOUR_API_KEY',
        ]);

        $results = $response->json()['results'];
        return $results;
    }

    public function getAllCities()
    {
        $response = Http::get('https://maps.googleapis.com/maps/api/place/textsearch/json', [
            'query' => 'cities',
            'key' => 'YOUR_API_KEY',
        ]);

        $results = $response->json()['results'];
        return $results;
    }

    public function getAddress(Request $request)
    {
        // Log::info("request....");
        if($request->country_id == null)
            return "Please select a country first";
        $addresses = [];
        if($request->searchStreet)
            $types = ['street_address', 'street_number', 'postal_code'];
        else
            $types = 'address';
        $country_code = Country::find($request->country_id)?->code;
        $searchQuery = $request->search ?? '';
        $tesKey = "AIzaSyBNCp2Ffuqh5ifYhOp-tlSPAOKinVodThs";
        $apiKey = env('GOOGLE_MAP_KEY') ?? $tesKey;

        $response = Http::get('https://maps.googleapis.com/maps/api/place/autocomplete/json', [
            'input' => $searchQuery,
            'types' => $types,
            'components' => 'country:' . $country_code,
            'key' => $apiKey,
        ]);
        $data = $response->json();
        log::info("street address". print_r($data, true));
        if(!empty($data))
            $addresses = $data['predictions'];
        return response()->json([
            'data' => $addresses,
            'success' => true
        ]);
    }



}
