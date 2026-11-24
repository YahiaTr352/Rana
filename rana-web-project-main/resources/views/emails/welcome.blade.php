<!DOCTYPE html>
<html>

<head>
    <title>Welcome to Rana Secret</title>
    <style>
        #logo {
            position: absolute;
            top: 10px;
            left: 10px;
            height: 50px;
        }
    </style>
</head>

<body>
    @php
    $header_logo = get_setting('header_logo');
    @endphp
    <img id="logo" src="{{ uploaded_asset($header_logo) }}" alt="Rana Secret Logo">
    <h1>Welcome to Rana Secret!</h1>
    <p>Dear {{ $array['username'] }},</p>
    <p>Thank you for signing up on Rana Secret Ecommerce website. We are delighted to have you as a new customer!</p>
    <p>At Rana Secret, we strive to provide you with a seamless shopping experience and a wide range of high-quality products. Feel free to explore our website and discover our latest offerings.</p>
    <p>If you have any questions or need assistance, our dedicated support team is here to help you. Don't hesitate to reach out to us.</p>
    <p>Once again, welcome to Rana Secret!</p>
    <p>Best regards,</p>
    <p>The Rana Secret Team</p>
</body>

</html>