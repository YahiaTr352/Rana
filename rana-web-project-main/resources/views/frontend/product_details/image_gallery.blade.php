<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/swiper@10/swiper-bundle.min.css" />
<!-- <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/fancybox/3.5.7/jquery.fancybox.min.css" /> -->
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/@fancyapps/ui@5.0/dist/fancybox/fancybox.css" />
<!-- Demo styles -->
<style>
    html,
    body {
        position: relative;
        height: 100%;
    }

    body {
        background: #eee;
        font-family: Helvetica Neue, Helvetica, Arial, sans-serif;
        font-size: 14px;
        color: #000;
        margin: 0;
        padding: 0;
    }

    .swiper {
        width: 100%;
        height: 100%;
    }

    .swiper-slide {
        text-align: center;
        font-size: 18px;
        background: #fff;
        display: flex;
        justify-content: center;
        align-items: center;
    }

    .swiper-slide img {
        display: block;
        width: 100%;
        height: 100%;
        object-fit: cover;
    }

    body {
        background: #000;
        color: #000;
    }

    .swiper {
        width: 100%;
        height: 300px;
        margin-left: auto;
        margin-right: auto;
    }

    .swiper-slide {
        background-size: cover;
        background-position: center;
    }

    .mySwiper2 {
        height: 80%;
        width: 100%;
    }

    .mySwiper {
        height: 20%;
        box-sizing: border-box;
        padding: 10px 0;
    }

    .mySwiper .swiper-slide {
        width: 25%;
        height: 100%;
        opacity: 0.4;
    }

    .mySwiper .swiper-slide-thumb-active {
        opacity: 1;
    }

    .swiper-slide img {
        display: block;
        width: 100%;
        height: 100%;
        object-fit: cover;
    }

    .hide-dev {
        display: none;
    }

    .swiper-zoom-container {
        position: relative;
    }

    .swiper-zoom-container img {
        cursor: zoom-in;
        /* Set the cursor to zoom-in */
    }

    .swiper-zoom-container::after {
        content: "Double Click to zoom in";
        /* Text to display on hover */
        position: absolute;
        top: 50%;
        left: 50%;
        transform: translate(-50%, -50%);
        font-size: 14px;
        color: #fff;
        background-color: rgba(0, 0, 0, 0.7);
        padding: 4px 8px;
        border-radius: 4px;
        pointer-events: none;
        /* Ignore the hover event on this element */
        opacity: 0;
        /* Hide the text by default */
        transition: opacity 0.2s ease;
    }

    .swiper-zoom-container:hover img {
        cursor: zoom-in;
    }

    .swiper-zoom-container:hover::after {
        opacity: 1;
        /* Show the text on hover */
    }
    .swiper-button-container {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 20px;
  box-sizing: border-box;
}

.swiper-button-prev, .swiper-button-next {
  transform: scale(1.5);
  width: 40px;
  height: 40px;
}
</style>
<div class="sticky-top z-3 row gutters-10" id="product-gallery-container">
    @if($detailedProduct->photos != null)
    @php
    $photos = explode(',', $detailedProduct->photos);
    @endphp
    <div style="--swiper-navigation-color: #fff; --swiper-pagination-color: #fff" class="swiper mySwiper2">
        <div class="swiper-wrapper">
            @foreach ($photos as $key => $photo)
            <div class="swiper-slide" data-id="slide1" id="1">
                <!-- <div class="swiper-zoom-container"> -->
                    <a href="{{ uploaded_asset($photo) }}" data-fancybox="gallery">
                    <img src="{{ uploaded_asset($photo) }}" />
                    </a>
                <!-- </div> -->
            </div>
            @endforeach
            @if ($detailedProduct->digital == 0)
            @foreach ($detailedProduct->stocks as $key => $stock)
            @if ($stock->image != null)
            @php
            $stockImages = explode(',', $stock->image);
            @endphp
            @foreach ($stockImages as $index => $stockImage)
            <div class="swiper-slide" data-id="{{$stock->variant}}" id="{{'img-'.$stock->variant}}">
                <!-- <div class="swiper-zoom-container"> -->
                    <a href="{{ uploaded_asset($stockImage) }}" data-fancybox="gallery">
                    <img src="{{ uploaded_asset($stockImage) }}" />
                    </a>
                <!-- </div> -->
            </div>
            @endforeach
            @endif
            @endforeach
            @endif
        </div>
        <div class="swiper-button-next"></div>
        <div class="swiper-button-prev"></div>
    </div>
    <div thumbsSlider="" class="swiper mySwiper">
        <div class="swiper-wrapper">
            @foreach ($photos as $key => $photo)
            <div class="swiper-slide" data-id="slide2" id="2">
                <img src="{{ uploaded_asset($photo) }}" class="mw-100 size-60px mx-auto border p-1" style="width: 50px;" />
            </div>
            @endforeach
            @if ($detailedProduct->digital == 0)
            @foreach ($detailedProduct->stocks as $key => $stock)
            @if ($stock->image != null)
            @php
            $stockImages = explode(',', $stock->image);
            @endphp
            @foreach ($stockImages as $index => $stockImage)
            <div class="swiper-slide" data-id="{{$stock->variant}}" id="{{'thumb-'.$stock->variant}}">
                <img src="{{ uploaded_asset($stockImage) }}" class="mw-100 size-60px mx-auto border p-1" style="width: 50px;" />
            </div>
            @endforeach
            @endif
            @endforeach
            @endif
        </div>
    </div>
    @endif
</div>

<script src="https://cdn.jsdelivr.net/npm/swiper@10/swiper-bundle.min.js"></script>
<!-- <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script> -->
<!-- <script src="https://cdnjs.cloudflare.com/ajax/libs/fancybox/3.5.7/jquery.fancybox.min.js"></script> -->
<script src="https://cdn.jsdelivr.net/npm/@fancyapps/ui@5.0/dist/fancybox/fancybox.umd.js"></script>

<!-- Initialize Swiper -->
<script>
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
        enabled: true,
        spaceBetween: 5,
        navigation: {
            nextEl: ".swiper-button-next",
            prevEl: ".swiper-button-prev",
        },
        thumbs: {
            swiper: swiper,
        },
        loop: true,
        zoom: {
            enabled: true, // Enable zoom functionality
            maxRatio: 5, // Maximum zoom ratio
            minRatio: 1, // Minimum zoom ratio
        },
    });
</script>