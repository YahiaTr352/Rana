<!DOCTYPE html>
<html>

<head>
    <title>QR Code Generator</title>
    <script src="https://cdn.rawgit.com/davidshimjs/qrcodejs/gh-pages/qrcode.min.js"></script>

    <style>
        #logo {
            position: absolute;
            top: 10px;
            left: 10px;
            height: 50px;
        }

        #orderId {
            position: revert;
            top: 10px;
            left: 10px;
            height: 50px;
        }

        #container {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            height: 100vh;
        }
    </style>
</head>

<body>
    <div id="container">
        @php
        $header_logo = get_setting('header_logo');
        @endphp
        <img id="logo" src="{{ uploaded_asset($header_logo) }}" alt="Logo">
        <div id="orderId">Order #{{ $order_id }}</div>
        <input type="text" id="text" placeholder="Enter the text" value="{{ $order_id }}" hidden>

        <div id="qrcode"></div>
    </div>

    <script>
        var text = document.getElementById("text").value;
        new QRCode(document.getElementById("qrcode"), text);
    </script>
</body>

</html>