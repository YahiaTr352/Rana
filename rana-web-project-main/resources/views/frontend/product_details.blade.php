@extends('frontend.layouts.app')

@section('meta_title'){{ $detailedProduct->meta_title }}@stop

@section('meta_description'){{ $detailedProduct->meta_description }}@stop

@section('meta_keywords'){{ $detailedProduct->tags }}@stop

@section('meta')
<!-- Schema.org markup for Google+ -->
<meta itemprop="name" content="{{ $detailedProduct->meta_title }}">
<meta itemprop="description" content="{{ $detailedProduct->meta_description }}">
<meta itemprop="image" content="{{ uploaded_asset($detailedProduct->meta_img) }}">

<!-- Twitter Card data -->
<meta name="twitter:card" content="product">
<meta name="twitter:site" content="@publisher_handle">
<meta name="twitter:title" content="{{ $detailedProduct->meta_title }}">
<meta name="twitter:description" content="{{ $detailedProduct->meta_description }}">
<meta name="twitter:creator" content="@author_handle">
<meta name="twitter:image" content="{{ uploaded_asset($detailedProduct->meta_img) }}">
<meta name="twitter:data1" content="{{ single_price($detailedProduct->unit_price) }}">
<meta name="twitter:label1" content="Price">

<!-- Open Graph data -->
<meta property="og:title" content="{{ $detailedProduct->meta_title }}" />
<meta property="og:type" content="og:product" />
<meta property="og:url" content="{{ route('product', $detailedProduct->slug) }}" />
<meta property="og:image" content="{{ uploaded_asset($detailedProduct->meta_img) }}" />
<meta property="og:description" content="{{ $detailedProduct->meta_description }}" />
<meta property="og:site_name" content="{{ get_setting('meta_title') }}" />
<meta property="og:price:amount" content="{{ single_price($detailedProduct->unit_price) }}" />
<meta property="product:price:currency" content="{{ \App\Models\Currency::findOrFail(get_setting('system_default_currency'))->code }}" />
<meta property="fb:app_id" content="{{ env('FACEBOOK_PIXEL_ID') }}">
@endsection

@section('content')
<section class="mb-4 pt-3">
    <div class="container">
        <div class="bg-white py-3">
            <div class="row">
                <!-- Product Image Gallery -->
                <div class="col-xl-5 col-lg-6 mb-4">
                    @include('frontend.product_details.image_gallery')
                </div>

                <!-- Product Details -->
                <div class="col-xl-7 col-lg-6">
                    @include('frontend.product_details.details')
                </div>
            </div>
        </div>
    </div>
</section>

<section class="mb-4">
    <div class="container">
        @if ($detailedProduct->auction_product)
        <!-- Reviews & Ratings -->
        @include('frontend.product_details.review_section')

        <!-- Description, Video, Downloads -->
        @include('frontend.product_details.description')

        <!-- Product Query -->
        @include('frontend.product_details.product_queries')
        @else
        <div class="row gutters-16">
            <!-- Left side -->
            <div class="col-lg-3">
                <!-- Seller Info -->
                @include('frontend.product_details.seller_info')

                <!-- Top Selling Products -->
                <div class="d-none d-lg-block">
                    @include('frontend.product_details.top_selling_products')
                </div>
            </div>

            <!-- Right side -->
            <div class="col-lg-9">

                <!-- Reviews & Ratings -->
                @include('frontend.product_details.review_section')

                <!-- Description, Video, Downloads -->
                @include('frontend.product_details.description')

                <!-- Related products -->
                @include('frontend.product_details.related_products')

                <!-- Product Query -->
                @include('frontend.product_details.product_queries')

                <!-- Top Selling Products -->
                <div class="d-lg-none">
                    @include('frontend.product_details.top_selling_products')
                </div>

            </div>
        </div>
        @endif
    </div>
</section>

@endsection

@section('modal')
<!-- Image Modal -->
<div class="modal fade" id="image_modal" tabindex="-1" role="dialog" aria-labelledby="exampleModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-dialog-zoom product-modal" id="modal-size" role="document">
        <div class="modal-content position-relative">
            <div class="modal-header">
                <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                    <span aria-hidden="true">&times;</span>
                </button>
            </div>
            <div class="p-4">
                <div class="size-300px size-lg-450px">
                    <img class="img-fit h-100 lazyload" src="{{ static_asset('assets/img/placeholder.jpg') }}" data-src="" onerror="this.onerror=null;this.src='{{ static_asset('assets/img/placeholder.jpg') }}';">
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Chat Modal -->
<div class="modal fade" id="chat_modal" tabindex="-1" role="dialog" aria-labelledby="exampleModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-dialog-zoom product-modal" id="modal-size" role="document">
        <div class="modal-content position-relative">
            <div class="modal-header">
                <h5 class="modal-title fw-600 h5">{{ translate('Any query about this product') }}</h5>
                <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                    <span aria-hidden="true">&times;</span>
                </button>
            </div>
            <form class="" action="{{ route('conversations.store') }}" method="POST" enctype="multipart/form-data">
                @csrf
                <input type="hidden" name="product_id" value="{{ $detailedProduct->id }}">
                <div class="modal-body gry-bg px-3 pt-3">
                    <div class="form-group">
                        <input type="text" class="form-control mb-3 rounded-0" name="title" value="{{ $detailedProduct->name }}" placeholder="{{ translate('Product Name') }}" required>
                    </div>
                    <div class="form-group">
                        <textarea class="form-control rounded-0" rows="8" name="message" required placeholder="{{ translate('Your Question') }}">{{ route('product', $detailedProduct->slug) }}</textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline-primary fw-600 rounded-0" data-dismiss="modal">{{ translate('Cancel') }}</button>
                    <button type="submit" class="btn btn-primary fw-600 rounded-0 w-100px">{{ translate('Send') }}</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Bid Modal -->
@if($detailedProduct->auction_product == 1)
@php
$highest_bid = $detailedProduct->bids->max('amount');
$min_bid_amount = $highest_bid != null ? $highest_bid+1 : $detailedProduct->starting_bid;
@endphp
<div class="modal fade" id="bid_for_detail_product" tabindex="-1" role="dialog" aria-labelledby="exampleModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="exampleModalLabel">{{ translate('Bid For Product') }} <small>({{ translate('Min Bid Amount: ').$min_bid_amount }})</small> </h5>
                <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                </button>
            </div>
            <div class="modal-body">
                <form class="form-horizontal" action="{{ route('auction_product_bids.store') }}" method="POST" enctype="multipart/form-data">
                    @csrf
                    <input type="hidden" name="product_id" value="{{ $detailedProduct->id }}">
                    <div class="form-group">
                        <label class="form-label">
                            {{translate('Place Bid Price')}}
                            <span class="text-danger">*</span>
                        </label>
                        <div class="form-group">
                            <input type="number" step="0.01" class="form-control form-control-sm" name="amount" min="{{ $min_bid_amount }}" placeholder="{{ translate('Enter Amount') }}" required>
                        </div>
                    </div>
                    <div class="form-group text-right">
                        <button type="submit" class="btn btn-sm btn-primary transition-3d-hover mr-1">{{ translate('Submit') }}</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>
@endif

<!-- Product Review Modal -->
<div class="modal fade" id="product-review-modal">
    <div class="modal-dialog">
        <div class="modal-content" id="product-review-modal-content">

        </div>
    </div>
</div>
@endsection

@section('script')
<script src="https://cdn.jsdelivr.net/npm/axios/dist/axios.min.js"></script>
<script type="text/javascript">
    raiseProductViews({{$detailedProduct->id}});
    // Declare a global variable to store the variant name
    // reRenderImages1();
    var selectedVariant = ['', ''];
    var selectedOption = $('input[name^="attribute_id_"]:checked').val() ?? '';
    var selectedColor = $('input[name="color"]:checked').val() ?? '';
    selectedVariant[0] = selectedColor ?? '';
    selectedVariant[1] = selectedOption ?? '';
    $(document).ready(function() {
        // Event listener for option change
        $('input[name^="attribute_id_"]').on('click', function() {
            // console.log("Changing Option");
            var selectedOption = $(this).val();
            // console.log(selectedOption);
            selectedVariant[1] = selectedOption;
            // console.log("selectedVariant");
            // console.log(selectedVariant);
            updateImages();
        });

        // Event listener for color change
        $('input[name="color"]').on('click', function() {
            // console.log("Changing Color");
            var selectedOption = $(this).val();
            // console.log(selectedOption);
            selectedVariant[0] = selectedOption;
            // console.log("selectedVariant");
            // console.log(selectedVariant);
            updateImages();
            // $('.carousel-box').hide();
            // $('.carousel-box[data-variation="DarkRed"]').show();
        });

        getVariantPrice();
    });
    // $('[data-fancybox="gallery"]').on('click', function() {
    //     var text = '';
    //     selectedVariant[0] != '' ? text = selectedVariant[0] : null;
    //     selectedVariant[1] != '' ? text = selectedVariant[1] : null;
    //     if(selectedVariant[0] != '' && selectedVariant[1] != '')
    //         text = selectedVariant[0]+'-'+selectedVariant[1];
    //     console.log("onClick image");
    //     console.log(text);
    //     if (text != '') {
    //     $('.slick-prev.slick-arrow').hide();
    //     $('.slick-next.slick-arrow').hide();
    //     $('[data-fancybox-prev]').css('display', 'none');
    //     $('[data-fancybox-next]').css('display', 'none');
    //     }
    // });
    function bindClickEvent() {
        $('.aiz-carousel.product-gallery-thumb').off('click', '.carousel-box').on('click', '.carousel-box', function() {
            // Retrieve the data-slick-index attribute value of the clicked element
            var imageIndex = $(this).index();
            // var imageIndex = $(this).data('image-index');
            var slickIndex = event.target.closest('.slick-slide').getAttribute('data-slick-index');
            console.log('imageIndex1');
            console.log(imageIndex);
            console.log(slickIndex);
            // Make the carousel go to the desired image
            $('.aiz-carousel').slick('slickGoTo', slickIndex);
        });
    }

    // function reRenderImages1(variant) {
    //     var url = window.location.origin;
    //     var product_id = {
    //         {
    //             $detailedProduct - > id ?? null
    //         }
    //     }; //get the product_id from the php variable
    //     console.log("product_id");
    //     console.log(product_id);
    //     if (url == "http://localhost")
    //         url = url + "/rana-web-project";
    //     console.log(url);
    //     if (url != null && product_id != null && variant != null)
    //         axios.get(`${url}/api/get-variant-images?variant=${variant}&product_id=${product_id}`)
    //         .then(function(response) {
    //             console.log(response.data);
    //             var newPhotos = response.data; // Assuming the response contains the new set of photos
    //             if (newPhotos == null)
    //                 return;

    //             // Update the HTML with the new photos
    //             var mainGalleryContainer = document.querySelector('.aiz-carousel.product-gallery');
    //             var thumbnailGalleryContainer = document.querySelector('.aiz-carousel.product-gallery-thumb');
    //             var mainGalleryHtml = '';
    //             var thumbnailGalleryHtml = '';
    //             // Select all the old photos and remove them from the DOM
    //             // var oldPhotos = document.querySelectorAll('.carousel-box[data-id]');
    //             // oldPhotos.forEach(function (photo) {
    //             //     photo.remove();
    //             // });

    //             newPhotos.forEach(function(photo, index) {
    //                 mainGalleryHtml += '<div class="carousel-box rounded-0" data-variation="' + index + '" data-slick-index="' + index + '">';
    //                 mainGalleryHtml += '<a href="' + photo.url + '" data-fancybox="gallery" data-caption="Single image">';
    //                 mainGalleryHtml += '<img class="img-fluid h-auto lazyload mx-auto" src="' + photo.placeholder + '" data-src="' + photo.url + '" onerror="this.onerror=null;this.src=\'' + photo.placeholder + '\';">';
    //                 mainGalleryHtml += '</a>';
    //                 mainGalleryHtml += '</div>';

    //                 thumbnailGalleryHtml += '<div class="carousel-box c-pointer rounded-0" data-image-index="' + index + '" data-variation="' + index + '" data-slick-index="' + index + '">';
    //                 thumbnailGalleryHtml += '<img class="lazyload mw-100 size-60px mx-auto border p-1" src="' + photo.placeholder + '" data-src="' + photo.url + '" onerror="this.onerror=null;this.src=\'' + photo.placeholder + '\';">';
    //                 thumbnailGalleryHtml += '</div>';
    //             });

    //             mainGalleryContainer.innerHTML = mainGalleryHtml;
    //             thumbnailGalleryContainer.innerHTML = thumbnailGalleryHtml;

    //             // Reinitialize the carousels
    //             $('.aiz-carousel').slick('unslick'); // Destroy the existing carousels

    //             // Wait for the HTML to be updated before initializing the carousel
    //             setTimeout(function() {
    //                 $('.aiz-carousel').slick({
    //                     arrows: true,
    //                     fade: true,
    //                     infinite: false,
    //                     centerMode: true,
    //                     focusOnSelect: true,
    //                     autoplay: true,
    //                     prevArrow: '<button type="button" class="slick-prev"><i class="las la-angle-left"></i></button>',
    //                     nextArrow: '<button type="button" class="slick-next"><i class="las la-angle-right"></i></button>',
    //                 }); // Reinitialize the carousels
    //                 bindClickEvent(); // Re-bind the click event
    //             }, 100);
    //         })
    //         .catch(function(error) {
    //             console.error(error);
    //         });
    // }

    function goToSlideByDataId(dataId) {
        var swiper = $(".mySwiper2")[0].swiper; // Get the existing swiper instance

        // Find the slide index based on data-id
        var slideIndex = -1;
        var slides = swiper.el.getElementsByClassName('swiper-slide');
        for (var i = 0; i < slides.length; i++) {
            var slide = slides[i];
            if ($(slide).data('id') === dataId) {
                slideIndex = i;
                break; // Exit the loop if a match is found
            }
        }

        if (slideIndex !== -1) {
            swiper.slideTo(slideIndex); // Go to the slide by index
        }
    }

    function updateImages() {
        var text = '';
        selectedVariant[0] != '' ? text = selectedVariant[0] : null;
        selectedVariant[1] != '' ? text = selectedVariant[1] : null;
        if (selectedVariant[0] != '' && selectedVariant[1] != '')
            text = selectedVariant[0] + '-' + selectedVariant[1];
        console.log('updateImagesXCX');
        if (text != '') {
            getVariantImages(text);
            // $('.swiper-slide').hide();
            // $('.swiper-slide[data-id="'+text+'"]').show();
            
        }

        function getVariantImages(variant) {
            var url = window.location.origin;
            var product_id = {{$detailedProduct->id ?? null}}; //get the product_id from the php variable
            if (url == "http://localhost")
                url = url + "/rana-web-project";
            if (url != null && product_id != null && variant != null)
                axios.get(`${url}/api/get-variant-images?variant=${variant}&product_id=${product_id}`)
                .then(function(response) {
                    var images = response.data;
                    if (images != null) {
                        var newSun = `
                        <div style="--swiper-navigation-color: #fff; --swiper-pagination-color: #fff" class="swiper mySwiper2">
                            <div class="swiper-wrapper">
                            ${images.map((image, index) => `
                                <div class="swiper-slide" data-id="slide1" id="${index + 1}">
                                <a href="${image.url}" data-fancybox="gallery">
                                    <img src="${image.url}" />
                                </a>
                                </div>
                            `).join('')}
                            </div>
                            <div class="swiper-button-next"></div>
                            <div class="swiper-button-prev"></div>
                        </div>
                        <div thumbsSlider="" class="swiper mySwiper">
                            <div class="swiper-wrapper">
                            ${images.map((image, index) => `
                                <div class="swiper-slide" data-id="slide2" id="${index + 1}">
                                <img src="${image.url}" class="mw-100 size-60px mx-auto border p-1" style="width: 50px;" />
                                </div>
                            `).join('')}
                            </div>
                        </div>
                        `;
                        console.log('newSun');
                        console.log(newSun);
                        $('#product-gallery-container').empty().html(newSun);
                        initializeSwipers();
                    }
                })
                .catch(function(error) {
                    console.error(error);
                    return null;
                });
        }
        function initializeSwipers() {
            Fancybox.bind('[data-fancybox="gallery"]', {
            compact: false,
            contentClick: "iterateZoom",
            Images: {
            Panzoom: {
                maxScale: 4,
            },
            },
            Toolbar: {
            display: {
                left: [
                "infobar",
                ],
                middle : [],
                right: [
                "iterateZoom",
                "close",
                ],
            }
            }
        });
            var swiper = new Swiper(".mySwiper", {
                spaceBetween: 5,
                slidesPerView: 4,
                freeMode: true,
                watchSlidesProgress: true,
                enabled: true,
                loop: true,
                zoom: {
                    enabled: true, // Enable zoom functionality
                    maxRatio: 5, // Maximum zoom ratio
                    minRatio: 1, // Minimum zoom ratio
                },
            });

            var swiper2 = new Swiper(".mySwiper2", {
                loop: true,
                enabled: true,
                spaceBetween: 5,
                navigation: {
                nextEl: ".swiper-button-next",
                prevEl: ".swiper-button-prev",
                },
                thumbs: {
                swiper: swiper,
                },
                zoom: {
                    enabled: true, // Enable zoom functionality
                    maxRatio: 5, // Maximum zoom ratio
                    minRatio: 1, // Minimum zoom ratio
                },
            });
            }
    }

    function CopyToClipboard(e) {
        var url = $(e).data('url');
        var $temp = $("<input>");
        $("body").append($temp);
        $temp.val(url).select();
        try {
            document.execCommand("copy");
            AIZ.plugins.notify('success', '{{ translate('
                Link copied to clipboard ') }}');
        } catch (err) {
            AIZ.plugins.notify('danger', '{{ translate('
                Oops, unable to copy ') }}');
        }
        $temp.remove();
        // if (document.selection) {
        //     var range = document.body.createTextRange();
        //     range.moveToElementText(document.getElementById(containerid));
        //     range.select().createTextRange();
        //     document.execCommand("Copy");

        // } else if (window.getSelection) {
        //     var range = document.createRange();
        //     document.getElementById(containerid).style.display = "block";
        //     range.selectNode(document.getElementById(containerid));
        //     window.getSelection().addRange(range);
        //     document.execCommand("Copy");
        //     document.getElementById(containerid).style.display = "none";

        // }
        // AIZ.plugins.notify('success', 'Copied');
    }

    function show_chat_modal() {
        @if(Auth::check())
        $('#chat_modal').modal('show');
        @else
        $('#login_modal').modal('show');
        @endif
    }

    // Pagination using ajax
    $(window).on('hashchange', function() {
        if (window.history.pushState) {
            window.history.pushState('', '/', window.location.pathname);
        } else {
            window.location.hash = '';
        }
    });

    $(document).ready(function() {
        $(document).on('click', '.product-queries-pagination .pagination a', function(e) {
            getPaginateData($(this).attr('href').split('page=')[1], 'query', 'queries-area');
            e.preventDefault();
        });
    });

    $(document).ready(function() {
        $(document).on('click', '.product-reviews-pagination .pagination a', function(e) {
            getPaginateData($(this).attr('href').split('page=')[1], 'review', 'reviews-area');
            e.preventDefault();
        });
    });

    function getPaginateData(page, type, section) {
        $.ajax({
            url: '?page=' + page,
            dataType: 'json',
            data: {
                type: type
            },
        }).done(function(data) {
            $('.' + section).html(data);
            location.hash = page;
        }).fail(function() {
            alert('Something went worng! Data could not be loaded.');
        });
    }
    // Pagination end

    function showImage(photo) {
        $('#image_modal img').attr('src', photo);
        $('#image_modal img').attr('data-src', photo);
        $('#image_modal').modal('show');
    }

    function bid_modal() {
        @if(Auth::check() && (isCustomer() || isSeller()))
        $('#bid_for_detail_product').modal('show');
        @elseif(Auth::check() && isAdmin())
        AIZ.plugins.notify('warning', '{{ translate("Sorry, Only customers & Sellers can Bid.") }}');
        @else
        $('#login_modal').modal('show');
        @endif
    }

    function product_review(product_id) {
        @if(Auth::check() && isCustomer())
        @if($review_status == 1)
        $.post('{{ route('product_review_modal') }}', {
                _token: '{{ @csrf_token() }}',
                product_id: product_id
            },
            function(data) {
                $('#product-review-modal-content').html(data);
                $('#product-review-modal').modal('show', {
                    backdrop: 'static'
                });
                AIZ.extra.inputRating();
            });
        @else
        AIZ.plugins.notify('warning', '{{ translate("Sorry, You need to buy this product to give review.") }}');
        @endif
        @elseif(Auth::check() && !isCustomer())
        AIZ.plugins.notify('warning', '{{ translate("Sorry, Only customers can give review.") }}');
        @else
        $('#login_modal').modal('show');
        @endif
    }
</script>
@endsection