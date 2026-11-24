<!-- <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/jquery-autocomplete/1.0.7/jquery.auto-complete.min.css"> -->
<form class="form-default" role="form" action="{{ route('addresses.update', $address_data->id) }}" method="POST">
    @csrf
    <div class="p-3">
        <!-- Address -->
        <!-- <div class="row"> -->
            <!-- <div class="col-md-2"> -->
                <!-- <label>{{ translate('Address')}}</label> -->
            <!-- </div> -->
            <!-- <div class="col-md-10"> -->
                <!-- <textarea class="form-control mb-3 rounded-0" placeholder="{{ translate('Your Address')}}" rows="2" name="address" required>{{ $address_data->address }}</textarea> -->
            <!-- </div> -->
        <!-- </div> -->

        <!-- Country -->
        <div class="row">
            <div class="col-md-2">
                <label>{{ translate('Country')}}</label>
            </div>
            <div class="col-md-10">
                <div class="mb-3">
                    <select class="form-control aiz-selectpicker rounded-0" data-live-search="true" data-placeholder="{{ translate('Select your country')}}" name="country_id" id="edit_country" required>
                        <option value="">{{ translate('Select your country') }}</option>
                        @foreach (\App\Models\Country::where('status', 1)->get() as $key => $country)
                        <option value="{{ $country->id }}" @if($address_data->country_id == $country->id) selected @endif>
                            {{ $country->name }}
                        </option>
                        @endforeach
                    </select>
                </div>
            </div>
        </div>

        <!-- State -->
        <!-- <div class="row"> -->
            <!-- <div class="col-md-2"> -->
                <!-- <label>{{ translate('State')}}</label> -->
            <!-- </div> -->
            <!-- <div class="col-md-10"> -->
                <!-- <select class="form-control mb-3 aiz-selectpicker rounded-0" name="state_id" id="edit_state"  data-live-search="true" required> -->
                    <!-- @foreach ($states as $key => $state) -->
                        <!-- <option value="{{ $state->id }}" @if($address_data->state_id == $state->id) selected @endif> -->
                            <!-- {{ $state->name }} -->
                        <!-- </option> -->
                    <!-- @endforeach -->
                <!-- </select> -->
            <!-- </div> -->
        <!-- </div> -->

        <!-- City -->
        <div class="row">
            <div class="col-md-2">
                <label>{{ translate('City')}}</label>
            </div>
            <div class="col-md-10">
                <select class="form-control mb-3 aiz-selectpicker rounded-0" data-live-search="true" name="city_id" required>
                    @foreach ($cities as $key => $city)
                        <option value="{{ $city->id }}" @if($address_data->city_id == $city->id) selected @endif>
                            {{ $city->name }}
                        </option>
                    @endforeach
                </select>
            </div>
        </div>
        
        <div class="row">
            <div class="col-md-2">
                <label>{{ translate('Address')}}</label>
            </div>
            <div class="col-md-10">
                <input type="text" id="address-search-edit" name="address" class="form-control"  value="{{ $address_data->address }}" placeholder="Search for an address..."><br>
                <!-- Error element to display error messages -->
                <div id="error-message" class="alert alert-danger" style="display:none;"></div>
            </div>
        </div>

        @if (get_setting('google_map') == 1)
            <!-- Google Map -->
            <div class="row mt-3 mb-3">
                <input id="edit_searchInput" class="controls" type="text" placeholder="Enter a location">
                <div id="edit_map"></div>
                <ul id="geoData">
                    <li style="display: none;">Full Address: <span id="location"></span></li>
                    <li style="display: none;">Postal Code: <span id="postal_code"></span></li>
                    <li style="display: none;">Country: <span id="country"></span></li>
                    <li style="display: none;">Latitude: <span id="lat"></span></li>
                    <li style="display: none;">Longitude: <span id="lon"></span></li>
                </ul>
            </div>
            <!-- Longitude -->
            <div class="row">
                <div class="col-md-2" id="">
                    <label for="exampleInputuname">{{ translate('Longitude')}}</label>
                </div>
                <div class="col-md-10" id="">
                    <input type="text" class="form-control mb-3 rounded-0" id="edit_longitude" name="longitude" value="{{ $address_data->longitude }}" readonly="">
                </div>
            </div>
            <!-- Latitude -->
            <div class="row">
                <div class="col-md-2" id="">
                    <label for="exampleInputuname">{{ translate('Latitude')}}</label>
                </div>
                <div class="col-md-10" id="">
                    <input type="text" class="form-control mb-3 rounded-0" id="edit_latitude" name="latitude" value="{{ $address_data->latitude }}" readonly="">
                </div>
            </div>
        @endif

        <div class="row">
            <div class="col-md-2">
                <label>{{ translate('Street')}}</label>
            </div>
            <div class="col-md-10">
                <input type="text" id="street-search-edit" name="street" class="form-control" value="{{ $address_data->street }}" placeholder="Search for Street..."><br>
                <!-- <input type="text" class="form-control mb-3" placeholder="{{ translate('Your street name')}}" name="street"  value="" required> -->
            </div>
        </div>

        <div class="row">
            <div class="col-md-2">
                <label>{{ translate('Building number')}}</label>
            </div>
            <div class="col-md-10">
                <input type="text" class="form-control mb-3" placeholder="{{ translate('Your building number')}}" name="building"  value="{{ $address_data->building }}" required>
            </div>
        </div>
        <div class="row">
        <div class="col-md-2">
            <label>{{ translate('Floor number')}}</label>
        </div>
        <div class="col-md-10">
            <input type="number" class="form-control mb-3" placeholder="{{ translate('Your floor number')}}" name="floor" value="{{ $address_data->floor }}" required>
        </div>
    </div>
    <div class="row">
        <div class="col-md-2">
            <label>{{ translate('Apartment number')}}</label>
        </div>
        <div class="col-md-10">
            <input type="text" class="form-control mb-3" placeholder="{{ translate('Your apartment number')}}" name="apartment_number" value="{{ $address_data->apartment_number }}" required>
        </div>
    </div>
        <!-- Postal code -->
        <div class="row">
            <div class="col-md-2">
                <label>{{ translate('Postal code')}}</label>
            </div>
            <div class="col-md-10">
                <input type="text" class="form-control mb-3 rounded-0" placeholder="{{ translate('Your Postal Code')}}" value="{{ $address_data->postal_code }}" name="postal_code" required>
            </div>
        </div>

        <!-- <div class="row"> -->
            <!-- <div class="col-md-2"> -->
                <!-- <label>{{ translate('Additional info')}}</label> -->
            <!-- </div> -->
            <!-- <div class="col-md-10"> -->
                <!-- <input type="text" class="form-control mb-3" placeholder="{{ translate('Any additional info')}}" name="additional" value="{{ $address_data->additional }}"> -->
            <!-- </div> -->
        <!-- </div> -->

        <!-- Phone -->
        <!-- <div class="row"> -->
            <!-- <div class="col-md-2"> -->
                <!-- <label>{{ translate('Phone')}}</label> -->
            <!-- </div> -->
            <!-- <div class="col-md-10"> -->
                <!-- <input type="text" class="form-control mb-3 rounded-0" placeholder="{{ translate('+880')}}" value="{{ $address_data->phone }}" name="phone" value="" required> -->
            <!-- </div> -->
        <!-- </div> -->
        <!-- <div class="row"> -->
        <!-- <div class="col-md-2"> -->
            <!-- <label>{{ translate('Phone')}}</label> -->
        <!-- </div> -->
        <!-- <div class="col-md-10"> -->
            <!-- <div class="input-group mb-3 rounded-0"> -->
                <!-- <div class="input-group-prepend"> -->
                    <!-- <span class="input-group-text"> -->
                        <!-- <img src="{{ asset('flags/placeholder.png') }}" alt="Flag" id="selected-flag"> -->
                    <!-- </span> -->
                <!-- </div> -->
                <!-- <input type="hidden" id="country-code" name="country_code"> -->
                <!-- <input type="tel" class="form-control" placeholder="{{ translate('Phone')}}" value="{{ $address_data->phone }}" name="phone" id="phone" required> -->
            <!-- </div> -->
        <!-- </div> -->
        <div class="row">
                        <div class="col-md-2">
                            <label>{{ translate('Phone')}}</label>
                        </div>
                        <div class="col-md-10">
                            <div class="input-group mb-3 rounded-0">
                                <div class="input-group-prepend">
                                    <!-- <span class="input-group-text"> -->
                                    <!-- <img src="{{ asset('flags/placeholder.png') }}" alt="Flag" id="selected-flag"> -->
                                    <!-- </span> -->
                                </div>
                                <input type="hidden" id="country-code-edit" name="country_code" value="{{ $address_data->country_code }}">
                                <input type="tel" class="form-control" placeholder="{{ translate('Phone')}}" value="{{ $address_data->phone }}" name="phone" id="phone-edit" required>
                            </div>
                        </div>
                    </div>
        

        <!-- Save button -->
        <div class="form-group text-right">
            <button type="submit" class="btn btn-primary rounded-0 w-150px">{{translate('Save')}}</button>
        </div>
    </div>
</form>
<script>
    // Initialize intlTelInput
    $(document).ready(function() {
        var input = document.querySelector("#phone-edit");
        var iti = window.intlTelInput(input, {
            initialCountry: 'auto',
            separateDialCode: true,
            utilsScript: "https://cdnjs.cloudflare.com/ajax/libs/intl-tel-input/17.0.8/js/utils.js",
        });
        input.addEventListener('countrychange', function(event) {
            var countryData = iti.getSelectedCountryData();
            var countryCode = countryData.dialCode;
            document.getElementById('country-code-edit').value = countryCode;
        });

        // input.addEventListener('change', function() {
        //     var countryData = iti.getSelectedCountryData();
        //     console.log("country");
        //     console.log(countryData);
        //     // var flag = "https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/" + countryData.iso2.toLowerCase() + ".svg";
        //     // document.getElementById('selected-flag').src = flag;

        //     var countryCode = iti.getSelectedCountryData().dialCode;
        //     document.getElementById('country-code-edit').value = countryCode;
        // });
    });


</script>
<!-- <script src="https://cdnjs.cloudflare.com/ajax/libs/jquery-autocomplete/1.0.7/jquery.auto-complete.min.js"></script> -->
<script>
    // $(document).on('keyup', '.bs-searchbox input', function() {
        // // Perform your desired action here when the search input changes
        // var searchQuery = $(this).val();
        // var country_id = $('#edit_country').val() ?? null;
        // if(country_id != null)
        //     get_city(country_id, searchQuery);
        // console.log('Search Query country:');
        // console.log(searchQuery);
        // // You can perform additional actions here, like making an AJAX call to fetch filtered results, etc.
    // });
    $(document).on('change', '[name=country_id]', function() {
        var country_id = $('#edit_country').val();
        get_city(country_id);
    });
    function get_city(country_id, search = null) {
        $('[name="city"]').html("");
        $.ajax({
            headers: {
                'X-CSRF-TOKEN': $('meta[name="csrf-token"]').attr('content')
            },
            url: "{{route('get-city')}}",
            type: 'POST',
            data: {
                country_id: country_id,
                search : search
            },
            success: function(response) {
                var obj = JSON.parse(response);
                if (obj != '') {
                    $('[name="city_id"]').html(obj);
                    AIZ.plugins.bootstrapSelect('refresh');
                }
            }
        });
    }
    $(document).ready(function() {
        console.log('created');
        console.log($('#edit_country').find(":selected").val());
        $('#address-search-edit').autoComplete({
            minLength: 3,
            source: function(term, suggest) {
                $.ajax({
                    headers: {
                        'X-CSRF-TOKEN': $('meta[name="csrf-token"]').attr('content')
                    },
                    url: "{{route('get-addresses')}}",
                    type: 'POST',
                    data: {
                        search: term,
                        country_id: $('#edit_country').find(":selected").val() ?? null
                    },
                    success: function(data) {
                        if (data.data == "Please select a country first") {
                            $('#error-message').text('Please select a country first.').show();
                        } else {
                            var suggestions = [];
                            $.each(data.data, function(index, address) {
                                suggestions.push(address.description);
                            });
                            suggest(suggestions);
                            $('#error-message').hide();
                        }
                    }
                });
            }
        });
        $('#street-search-edit').autoComplete({
            minLength: 3,
            source: function(term, suggest) {
                $.ajax({
                    headers: {
                        'X-CSRF-TOKEN': $('meta[name="csrf-token"]').attr('content')
                    },
                    url: "{{route('get-addresses')}}",
                    type: 'POST',
                    data: {
                        search: term,
                        country_id: $('#edit_country').find(":selected").val() ?? null,
                        searchStreet: true
                    },
                    success: function(data) {
                        if (data == "Please select a country first") {
                            $('#error-message').text('Please select a country first.').show();
                        } else {
                            var suggestions = [];
                            $.each(data, function(index, address) {
                                suggestions.push(address.description);
                            });
                            suggest(suggestions);
                            $('#error-message').hide();
                        }
                    }
                });
            }
        });
    });
</script>
@section('script')
<script>
    // Initialize intlTelInput
    var input = document.querySelector("#phone");
    var iti = window.intlTelInput(input, {
        initialCountry: 'auto',
        separateDialCode: true,
        utilsScript: "https://cdnjs.cloudflare.com/ajax/libs/intl-tel-input/17.0.8/js/utils.js",
    });

    // Set flag and update hidden input value with country code
    input.addEventListener('change', function() {
        var countryData = iti.getSelectedCountryData();
        var flag = "https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/" + countryData.iso2.toLowerCase() + ".svg";
        document.getElementById('selected-flag').src = flag;

        var countryCode = iti.getSelectedCountryData().dialCode;
        document.getElementById('country-code').value = countryCode;
    });
</script>
@endsection