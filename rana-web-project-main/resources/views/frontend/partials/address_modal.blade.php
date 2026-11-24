<!-- New Address Modal -->
<style type="text/css">
    #address-search.loading {
    background-image: url('data:image/svg+xml;charset=UTF-8,%3csvg%20width%3d%2214%22%20height%3d%2214%22%20viewBox%3d%220%200%2024%2024%22%20fill%3d%22none%22%20xmlns%3d%22http%3a%2f%2fwww.w3.org%2f2000%2fsvg%22%3e%3cpath%20d%3d%22M12%202c-5.523%200-10%204.477-10%2010s4.477%2010%2010%2010%2010-4.477%2010-10c0-5.523-4.477-10-10-10zm0%2018c-4.411%200-8-3.589-8-8s3.589-8%208-8%208%203.589%208%208-3.589%208-8%208zm-.5-14.5v7h1v-7h-1zm0%2010v1h1v-1h-1z%22%20fill%3d%22%23ffffff%22%2f%3e%3c%2fsvg%3e');
    background-repeat: no-repeat;
    background-position: right center;
}
</style>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/jquery-autocomplete/1.0.7/jquery.auto-complete.min.css">
<div class="modal fade" id="new-address-modal" tabindex="-1" role="dialog" aria-labelledby="exampleModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-md" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="exampleModalLabel">{{ translate('New Address') }}</h5>
                <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                    <span aria-hidden="true">&times;</span>
                </button>
            </div>
            <form class="form-default" role="form" action="{{ route('addresses.store') }}" method="POST">
                @csrf
                <div class="modal-body c-scrollbar-light">
                    <div class="p-3">
                        <!-- Address -->
                        <!-- <div class="row"> -->
                        <!-- <div class="col-md-2"> -->
                        <!-- <label>{{ translate('Address')}}</label> -->
                        <!-- </div> -->
                        <!-- <div class="col-md-10"> -->
                        <!-- <textarea class="form-control mb-3 rounded-0" placeholder="{{ translate('Your Address')}}" rows="2" name="address" required></textarea> -->
                        <!-- </div> -->
                        <!-- </div> -->

                        <!-- Country -->
                        <div class="row">
                            <div class="col-md-2">
                                <label>{{ translate('Country')}}</label>
                            </div>
                            <div class="col-md-10">
                                <div class="mb-3">
                                    <select class="form-control aiz-selectpicker rounded-0" data-live-search="true" data-placeholder="{{ translate('Select your country') }}" name="country_id" id="country_id" required>
                                        <option value="">{{ translate('Select your country') }}</option>
                                        @foreach (\App\Models\Country::where('status', 1)->get() as $key => $country)
                                        <option value="{{ $country->id }}">{{ $country->name }}</option>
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
                        <!-- <select class="form-control mb-3 aiz-selectpicker rounded-0" data-live-search="true" name="state_id" required> -->

                        <!-- </select> -->
                        <!-- </div> -->
                        <!-- </div> -->

                        <!-- City -->
                        <div class="row">
                            <div class="col-md-2">
                                <label>{{ translate('City')}}</label>
                            </div>
                            <div class="col-md-10">
                                <select id="city-live-search" class="form-control mb-3 aiz-selectpicker rounded-0" data-live-search="true" name="city_id" required>
                                </select>
                            </div>
                        </div>

                        <div class="row">
                            <div class="col-md-2">
                                <label>{{ translate('Address')}}</label>
                            </div>
                            <div class="col-md-10">
                                <input type="text" id="address-search" name="address" class="form-control" placeholder="Search for an address..."><br>
                            </div>
                            <!-- Error element to display error messages -->
                            <div id="error-message" class="alert alert-danger" style="display:none;"></div>
                        </div>
                    <!-- </div> -->

                    @if (get_setting('google_map') == 1)
                        <!-- Google Map -->
                        <div class="row mt-3 mb-3">
                            <input id="searchInput" class="controls" type="text" placeholder="{{translate('Enter a location')}}">
                            <div id="map"></div>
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
                                <input type="text" class="form-control mb-3 rounded-0" id="longitude" name="longitude" readonly="">
                            </div>
                        </div>
                        <!-- Latitude -->
                        <div class="row">
                            <div class="col-md-2" id="">
                                <label for="exampleInputuname">{{ translate('Latitude')}}</label>
                            </div>
                            <div class="col-md-10" id="">
                                <input type="text" class="form-control mb-3 rounded-0" id="latitude" name="latitude" readonly="">
                            </div>
                        </div>
                    @endif

                    <div class="row">
                        <div class="col-md-2">
                            <label>{{ translate('Street')}}</label>
                        </div>
                        <div class="col-md-10">
                            <input type="text" id="street-search" name="street" class="form-control" placeholder="Search for Street..."><br>
                            <!-- <input type="text" class="form-control mb-3" placeholder="{{ translate('Your street name')}}" name="street"  value="" required> -->
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-2">
                            <label>{{ translate('Building number')}}</label>
                        </div>
                        <div class="col-md-10">
                            <input type="text" class="form-control mb-3" placeholder="{{ translate('Your building number')}}" name="building" value="" required>
                        </div>
                    </div>
                    
                    <!-- floor number -->
                    <div class="row">
                        <div class="col-md-2">
                            <label>{{ translate('Floor number')}}</label>
                        </div>
                        <div class="col-md-10">
                            <input type="number" class="form-control mb-3" placeholder="{{ translate('Your floor number')}}" name="floor" value="1" required>
                        </div>
                    </div>

                    <!-- apartment number -->
                    <div class="row">
                        <div class="col-md-2">
                            <label>{{ translate('Apartment number')}}</label>
                        </div>
                        <div class="col-md-10">
                            <input type="text" class="form-control mb-3" placeholder="{{ translate('Your apartment number')}}" name="apartment_number" value="" required>
                        </div>
                    </div>
                    <!-- Postal code -->
                    <div class="row">
                        <div class="col-md-2">
                            <label>{{ translate('Postal code')}}</label>
                        </div>
                        <div class="col-md-10">
                            <input type="text" class="form-control mb-3 rounded-0" placeholder="{{ translate('Your Postal Code')}}" name="postal_code" value="" required>
                        </div>
                    </div>

                    <!-- <div class="row"> -->
                    <!-- <div class="col-md-2"> -->
                    <!-- <label>{{ translate('Additional info')}}</label> -->
                    <!-- </div> -->
                    <!-- <div class="col-md-10"> -->
                    <!-- <input type="text" class="form-control mb-3" placeholder="{{ translate('Any additional info')}}" name="additional" value=""> -->
                    <!-- </div> -->
                    <!-- </div> -->

                    <!-- Phone -->
                    <!-- <div class="row"> -->
                    <!-- <div class="col-md-2"> -->
                    <!-- <label>{{ translate('Phone')}}</label> -->
                    <!-- </div> -->
                    <!-- <div class="col-md-10"> -->
                    <!-- <input type="text" class="form-control mb-3 rounded-0" placeholder="{{ translate('+880')}}" name="phone" value="" required> -->
                    <!-- </div> -->
                    <!-- </div> -->
                    <!-- test phone -->
                    <!-- Phone -->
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
                                <input type="hidden" id="country-code" name="country_code">
                                <input type="tel" class="form-control" placeholder="{{ translate('Phone')}}" name="phone" id="phone" required>
                            </div>
                        </div>
                    </div>
                    <!-- Save button -->
                    <div class="form-group text-right">
                        <button type="submit" class="btn btn-primary rounded-0 w-150px">{{translate('Save')}}</button>
                    </div>
                </div>
        </div>
        </form>
    </div>
</div>
</div>

<!-- Edit Address Modal -->
<div class="modal fade" id="edit-address-modal" tabindex="-1" role="dialog" aria-labelledby="exampleModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-md" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="exampleModalLabel">{{ translate('New Address') }}</h5>
                <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                    <span aria-hidden="true">&times;</span>
                </button>
            </div>

            <div class="modal-body c-scrollbar-light" id="edit_modal_body">

            </div>
        </div>
    </div>
</div>

@section('script')
<script>
    $(document).ready(function() {
        var searchTimeout;

        $('select[name="city_id"]').on('shown.bs.select', function() {
            console.log("select");
            // Get the search input inside the select picker
            var $searchInput = $(this).parent().find('.form-control');

            // Listen for keyup events in the search input
            $searchInput.on('keyup', function() {
                // Get the search term entered by the user
                var searchTerm = $(this).val();
                var country_id = $('#country_id').val();
                get_city(country_id, searchTerm);
            });
        });
    });
</script>
<!-- <script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-beta.1/dist/js/select2.min.js"></script> -->
<script src="https://cdnjs.cloudflare.com/ajax/libs/jquery-autocomplete/1.0.7/jquery.auto-complete.min.js"></script>
<script>
    $(document).ready(function() {
        $('#address-search').autoComplete({
            minLength: 3,
            source: function(term, suggest) {
                $.ajax({
                    headers: {
                        'X-CSRF-TOKEN': $('meta[name="csrf-token"]').attr('content')
                    },
                    url: "{{route('get-addresses-web')}}",
                    type: 'POST',
                    data: {
                        search: term,
                        country_id: $('#country_id').find(":selected").val() ?? null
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
                    },
                    error: function() {
                        //
                    }
                });
            }
        });
        $('#street-search').autoComplete({
            minLength: 3,
            source: function(term, suggest) {
                // $('.spinner').show();
                $.ajax({
                    headers: {
                        'X-CSRF-TOKEN': $('meta[name="csrf-token"]').attr('content')
                    },
                    url: "{{route('get-addresses-web')}}",
                    type: 'POST',
                    data: {
                        search: term,
                        country_id: $('#country_id').find(":selected").val() ?? null,
                        searchStreet: true
                    },
                    success: function(data) {
                        // $('.spinner').hide();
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
    // $(document).ready(function () {
    //     console.log("ready");
    //     $('#address-select').select2({
    //         placeholder: 'Search for address',
    //         ajax: {
    //             headers: {
    //                 'X-CSRF-TOKEN': $('meta[name="csrf-token"]').attr('content')
    //             },
    //             url: "{{route('get-city')}}",
    //             type: 'POST',
    //             data: {
    //                 country_id: 1
    //             },
    //             dataType: 'json',
    //             delay: 250,
    //             processResults: function (data) {
    //                 return {
    //                     results: $.map(data, function (item) {
    //                         return {
    //                             text: item.description,
    //                             id: item.description
    //                         }
    //                     })
    //                 };
    //             },
    //             cache: true
    //         }
    //     });
    // });
</script>
<script>
    // // Initialize intlTelInput
    // var input = document.querySelector("#phone");
    // var iti = window.intlTelInput(input, {
    //     initialCountry: 'auto',
    //     separateDialCode: true,
    //     utilsScript: "https://cdnjs.cloudflare.com/ajax/libs/intl-tel-input/17.0.8/js/utils.js",
    // });

    // // Set flag based on selected country
    // input.addEventListener('change', function() {
    //     var countryData = iti.getSelectedCountryData();
    //     var flag = "https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/" + countryData.iso2.toLowerCase() + ".svg";
    //     document.getElementById('selected-flag').src = flag;
    // });
</script>
<script>
    // Initialize intlTelInput
    var input = document.querySelector("#phone");
    var iti = window.intlTelInput(input, {
        initialCountry: 'auto',
        separateDialCode: true,
        utilsScript: "https://cdnjs.cloudflare.com/ajax/libs/intl-tel-input/17.0.8/js/utils.js",
    });

    // Change the selected country based on a specific country code
    var targetCountryCode = '963'; // Replace with your desired country code

    input.addEventListener('countrychange', function(event) {
            var countryData = iti.getSelectedCountryData();
            var countryCode = countryData.dialCode;
            document.getElementById('country-code').value = countryCode;
        });

    // Set flag and update hidden input value with country code
    input.addEventListener('change', function() {
        var countryData = iti.getSelectedCountryData();
        console.log("country");
            console.log(countryData);
        // var flag = "https://cdnjs.cloudflare.com/ajax/libs/flag-icon-css/3.5.0/flags/4x3/" + countryData.iso2.toLowerCase() + ".svg";
        // document.getElementById('selected-flag').src = flag;

        var countryCode = iti.getSelectedCountryData().dialCode;
        document.getElementById('country-code').value = countryCode;
    });
</script>
<script type="text/javascript">
    function add_new_address() {
        $('#new-address-modal').modal('show');
    }

    function edit_address(address) {
        var url = '{{ route("addresses.edit", ":id") }}';
        url = url.replace(':id', address);

        $.ajax({
            headers: {
                'X-CSRF-TOKEN': $('meta[name="csrf-token"]').attr('content')
            },
            url: url,
            type: 'GET',
            success: function(response) {
                $('#edit_modal_body').html(response.html);
                $('#edit-address-modal').modal('show');
                AIZ.plugins.bootstrapSelect('refresh');

                @if(get_setting('google_map') == 1)
                var lat = -33.8688;
                var long = 151.2195;

                if (response.data.address_data.latitude && response.data.address_data.longitude) {
                    lat = parseFloat(response.data.address_data.latitude);
                    long = parseFloat(response.data.address_data.longitude);
                }

                initialize(lat, long, 'edit_');
                @endif
            }
        });
    }

    // $(document).on('change', '[name=country_id]', function() {
    //     var country_id = $(this).val();
    //     $('#address_search').val("");
    //     // get_states(country_id);
    // });

    // $(document).on('change', '[name=country_id]', function() {
    //     var country_id = $('#country_id').val();
    //     get_city(country_id);
    // });

    function get_states(country_id) {
        $('[name="state"]').html("");
        $.ajax({
            headers: {
                'X-CSRF-TOKEN': $('meta[name="csrf-token"]').attr('content')
            },
            url: "{{route('get-state')}}",
            type: 'POST',
            data: {
                country_id: country_id
            },
            success: function(response) {
                var obj = JSON.parse(response);
                if (obj != '') {
                    $('[name="state_id"]').html(obj);
                    AIZ.plugins.bootstrapSelect('refresh');
                }
            }
        });
    }

    function get_city(country_id, searchTerm) {
        $('[name="city"]').html("");
        $.ajax({
            headers: {
                'X-CSRF-TOKEN': $('meta[name="csrf-token"]').attr('content')
            },
            url: "{{route('get-city')}}",
            type: 'POST',
            data: {
                country_id: country_id,
                search: searchTerm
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
</script>


@if (get_setting('google_map') == 1)
@include('frontend.partials.google_map')
@endif
@endsection