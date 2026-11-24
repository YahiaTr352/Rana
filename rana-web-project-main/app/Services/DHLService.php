<?php

namespace App\Services;

use App\Models\Country;
use App\Models\DhlShipment;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Mtc\Dhl\Datatype\AM\PieceType;


class DHLService
{
    private $apiKey;
    private $apiSecret;
    protected $productionUrl;
    protected $sandboxUrl;
    protected $productionAuth;
    protected $sandboxAuth;
    protected $productionBillingNumber;
    protected $sandboxBillingNumber;

    public function __construct()
    {
        $this->apiKey = env('DHL_API_KEY');
        $this->apiSecret = env('DHL_API_SECRET');
        $this->productionUrl = "https://api-eu.dhl.com/parcel/de/shipping/v2/orders";
        $this->sandboxUrl = "https://api-sandbox.dhl.com/parcel/de/shipping/v2/orders";
        $this->productionAuth = base64_encode(env('DHL_USER') . ':' . env('DHL_PASSWORD'));
        $this->sandboxAuth = base64_encode('sandy_sandbox:pass');
        $this->productionBillingNumber = "53000992750101";
        $this->sandboxBillingNumber = "33333333330102";
    }

    public function getShipment($number)
    {
        $endpoint = "https://api-eu.dhl.com/track/shipments?trackingNumber=$number";
        try {
            $response = Http::withHeaders([
                'Content-Type' => 'application/json',
                'Accept-Language' => 'en',
                'dhl-api-key' => $this->apiKey,
                'Authorization' => 'Basic ' . $this->productionAuth
                ])
            ->get($endpoint);
            return $response->json();
        } catch (\Exception $e) {
            return  $e->getMessage();
        }
    }

    public function createShipment($address, $order, $return = false) //DHL Parcel
    {
        try {
            $weight = 0;
            $height = 0;
            $length = 0;
            $width = 0;
            foreach ($order->orderDetails as $orderDetail) {
                if($return){
                    $orderDetail = $orderDetail->order_detail;
                }
                $weight += $orderDetail->product?->weight ?? 0.1;
                $height += 100;
                $length += 100;
                $width += 100;
            }
            $order_code = $return ? $order->order->code : $order->code;
            // in germany: V01PAK, in EU: V54EPAK, worldwide: V53WPAK
            if($address->country->code == 'DE')
                $product_code = 'V01PAK';
            else
                return false;
            $weight = (int)($weight * 1000);
            $additional = $address->additional ?? $address->address;
            $consignee = ''; $shipper = '';
            $return ? null : $shipper = '{
                "name1": "Rana Secret",
                "addressStreet": " jessner Strasse. 25",
                "addressHouse": "25",
                "additionalAddressInformation1": "0EG , Right side",
                "postalCode": "10247",
                "city": "Berlin",
                "country": "DEU",
                "email": "ranasecretgroup@gmail.com",
                "phone": "+4915754392521"
            }';
            $return ? null : $consignee = '{
                "name1": "' . $address->user->name . '",
                "addressStreet": "' . $address->address . '",
                "addressHouse": "' . $address->floor . '",
                "additionalAddressInformation1": "' . $additional . '",
                "postalCode": "' . $address->postal_code . '",
                "city": "' . $address->city->name . '",
                "country": "' . getIso3CountryCode($address->country->code) . '",
                "email": "' . $address->user->email . '",
                "phone": "' . $address->phone . '"
            }';
            $curl = curl_init();
            curl_setopt_array($curl, array(
                CURLOPT_URL => $this->productionUrl,
                CURLOPT_RETURNTRANSFER => true,
                CURLOPT_ENCODING => '',
                CURLOPT_MAXREDIRS => 10,
                CURLOPT_TIMEOUT => 0,
                CURLOPT_FOLLOWLOCATION => true,
                CURLOPT_HTTP_VERSION => CURL_HTTP_VERSION_1_1,
                CURLOPT_CUSTOMREQUEST => 'POST',
                CURLOPT_POSTFIELDS => '{
        "profile": "STANDARD_GRUPPENPROFIL",
        "shipments": [
            {
                "product": "V01PAK",
                "billingNumber": "' . $this->productionBillingNumber . '",
                "refNo": "Order No. ' . $order_code . '",
                "shipper": ' . $shipper . ',
                "consignee": ' . $consignee . ',
                "details": {
                    "dim": {
                        "uom": "mm",
                        "height": ' . $height . ',
                        "length": ' . $length . ',
                        "width": ' . $width . '
                    },
                    "weight": {
                        "uom": "g",
                        "value": ' . $weight . '
                    }
                }
            }
        ]
    }',
                CURLOPT_HTTPHEADER => array(
                    // 'dhl-api-key: add your specific dhl-api-key',
                    'Content-Type: application/json',
                    'Accept-Language: en',
                    "Authorization: Basic " . $this->productionAuth,
                    "dhl-api-key: " . $this->apiKey
                ),
            ));

            $curlResponse = curl_exec($curl);
            $response = json_decode($curlResponse);
            \Log::info("dhl controller response: " . print_r($response, true));
            curl_close($curl);
            if ($response?->status?->statusCode == 200 && isset($response?->items)) {
                $pdfData = base64_decode($response->items[0]->label->b64);
                $fileName = strtotime(now()) . '-' . $response->items[0]->shipmentNo . '.pdf';
                $dir = public_path('uploads/all');
                $full_path = "$dir/$fileName";
                file_put_contents($full_path, $pdfData);
                $order_id = $return ? $order->order_id : $order->id;
                return DhlShipment::firstOrCreate([
                    'number' => $response->items[0]->shipmentNo, 'order_id' => $order_id
                ], [
                    'status' => 'Pending',
                    'file' => "uploads/all/$fileName"
                ]);
            } else {
                return false;
            }
        } catch (\Exception $e) {
            \Log::info("dhl controller error: " . print_r($e, true));
            return false;
        }
    }

    public function productQuote($order, $address) //DHL Express
    {
        $reference = config('Constants.dhl.reference');
        $sample = new \Mtc\Dhl\Entity\AM\GetQuote();
        $sample->SiteID = config('Constants.dhl.api_key');
        $sample->Password = config('Constants.dhl.api_secret');
        $sample->MessageTime = Carbon::now()->format(Carbon::ATOM);
        $sample->MessageReference = substr($reference, 0, 30);

        $sample->BkgDetails->Date = date('Y-m-d');
        $sample->BkgDetails->PaymentCountryCode = config('Constants.dhl.CountryCode'); //the currency code it must in 2 digit from iso
        $sample->BkgDetails->DimensionUnit = 'CM'; //the dimension of the Products
        $sample->BkgDetails->WeightUnit = 'KG'; //the Weight symbol of the Products
        $sample->BkgDetails->ReadyTime = 'PT10H21M'; // ??
        $sample->BkgDetails->ReadyTimeGMTOffset = '+01:00'; // ??
        $sample->BkgDetails->PaymentAccountNumber = config('Constants.dhl.BillingAccountNumber');
        $sample->BkgDetails->NumberOfPieces = sizeof($order->orderDetails);

        $dimensions = [
            "Weight" => 0,
            "Width" => 0,
            "Depth" => 0,
            "Height" => 0,
            "TotalWeight" => 0
        ];

        foreach ($order->orderDetails as $index => $orderDetail) {


            $piece = new PieceType();
            $piece->PieceID = $index + 1;
            $piece->Height = $orderDetail?->product?->shipping_length ?? 100.0;
            $piece->Depth = $orderDetail?->product?->shipping_depth ?? 100.0;
            $piece->Width = $orderDetail?->product?->shipping_width ?? 100.0;
            $piece->Weight = ($orderDetail?->product?->weight) ?? 1.0; //Convert from G to KG
            $dimensions['Height'] = $piece->Height > $dimensions['Height'] ? $piece->Height : $dimensions['Height'];
            $dimensions['Depth'] = $piece->Depth > $dimensions['Depth'] ? $piece->Depth : $dimensions['Depth'];
            $dimensions['Width'] = $piece->Width > $dimensions['Width'] ? $piece->Width : $dimensions['Width'];
            $dimensions['Weight'] = $piece->Weight > $dimensions['Weight'] ? $piece->Weight : $dimensions['Weight'];
            $dimensions['TotalWeight'] += $dimensions['Weight'];
            $sample->BkgDetails->addPiece($piece);
        }

        $sample->BkgDetails->MaxPieceHeight = $dimensions['Height'];
        $sample->BkgDetails->MaxPieceDepth = $dimensions['Depth'];
        $sample->BkgDetails->MaxPieceWidth = $dimensions['Width'];
        $sample->BkgDetails->MaxPieceWeight = $dimensions['Weight'];
        $sample->BkgDetails->ShipmentWeight = $dimensions['TotalWeight'];

        $sample->From->CountryCode = config('Constants.dhl.CountryCode');
        $sample->From->Postalcode = config('Constants.dhl.postalCode');

        $sample->To->City = $address->city->name;
        $sample->To->Postalcode = $address->postal_code;
        $sample->To->CountryCode = \Illuminate\Support\Str::upper($address->country->code);
        $sample->BkgDetails->IsDutiable = Country::isEu($address->country->code) ? 'N' : 'Y';

        if (!Country::isEu($address->country->code)) {
            $sample->Dutiable->DeclaredValue = $order->grand_total;
            // calculatePriceExchange(getBasketBooksTotalDiscount($books), config('Constants.dhl.CurrencyCode'));
            $sample->Dutiable->DeclaredCurrency = config('Constants.dhl.CurrencyCode');
        }

        $client = new \Mtc\Dhl\Client\Web('production');

        $xml = $client->call($sample);

        $resultRequest = simplexml_load_string($xml);
        return $resultRequest;

        // dd($resultRequest);
        if (isset($resultRequest->Response->Status->Condition->ConditionCode) && $resultRequest->Response->Status->Condition->ConditionCode  == 111) {
            return 'error';
        }
        if (!empty($resultRequest->Response)) {
            return null;
        }

        if (empty($resultRequest->GetQuoteResponse)) {
            return null;
        }

        if (empty($resultRequest->GetQuoteResponse->BkgDetails)) {
            return null;
        }

        if (empty($resultRequest->GetQuoteResponse->BkgDetails->QtdShp)) {
            return null;
        }


        $qtdShp = json_decode(json_encode((array)$resultRequest->GetQuoteResponse->BkgDetails), TRUE);


        if (count($qtdShp['QtdShp']) > 6) {
            $arrayData = array();
            $arrayData[0] = $qtdShp['QtdShp'];
            $qtdShp = $arrayData;
        }


        $result = (new QuoteCollection($qtdShp['QtdShp']))->toArray(null);

        $result['quotes'] = $result['quotes']->filter();
        $result['quotes'] = array_values($result['quotes']->toArray());

        return $result;
    }

    public function productShipment($order, $address) //DHL Express
    {

        //    try {
        $reference = config('Constants.dhl.reference');
        $shipment = new \Mtc\Dhl\Entity\GB\ShipmentRequest();
        $shipment->SiteID = config('Constants.dhl.id_test');
        $shipment->Password = config('Constants.dhl.pass_test');
        $shipment->MessageTime = Carbon::now()->format(Carbon::ATOM);
        $shipment->MessageReference = substr($reference, 0, 30);
        $shipment->LanguageCode = 'en';
        $shipment->PiecesEnabled = 'Y';

        $shipment->Reference->ReferenceID = $address->user->id . '-' . $order->id;

        //    $shipment->Billing->PaymentAccountNumber = config('Constants.dhl.shipperAccountNumber');

        $shipment->Billing->ShipperAccountNumber = config('Constants.dhl.shipperAccountNumber');
        $shipment->Billing->ShippingPaymentType = 'S'; //S:Shipper, R:Recipient and T:Third Party
        $shipment->Billing->BillingAccountNumber = config('Constants.dhl.BillingAccountNumber');


        if (!Country::isEu($address->country->code)) {
            $shipment->Billing->DutyPaymentType = 'R';
        }

        $shipment->Consignee->CompanyName = $address->address ?? '--';
        $shipment->Consignee->Contact->PersonName = $address->user->name;
        $shipment->Consignee->addAddressLine(substr($address->street . '-' . $address->floor . '-' . $address->apartment_number, 0, 35));

        $shipment->Consignee->City = $address->city->name;
        $shipment->Consignee->PostalCode = $address->postal_code;
        $shipment->Consignee->Division = $address->city->name;
        $shipment->Consignee->CountryCode = \Illuminate\Support\Str::upper($address->country->code);
        $shipment->Consignee->CountryName = $address->country->name;
        $shipment->Consignee->Contact->PhoneNumber = $address->phone;
        $shipment->Consignee->Contact->Email = $order->user->email;
        $shipment->Consignee->Contact->PhoneExtension = '+49';
        $shipment->Consignee->Contact->FaxNumber = '';
        $shipment->Consignee->Contact->Telex = '';

        $shipment->RegionCode = $address->country->code ?? 'DE'; //TODO:dont forget

        $order_value = $order->grand_total;
        $shipment->Dutiable->DeclaredValue = $order_value;
        $shipment->Dutiable->DeclaredCurrency = 'EUR';
        $shipment->Dutiable->TermsOfTrade = 'DDP';

        $shipment->Shipper->ShipperID = config('Constants.dhl.id');
        $shipment->Shipper->RegisteredAccount = config('Constants.dhl.shipperAccountNumber');
        $shipment->Shipper->CompanyName = config('Constants.dhl.CompanyName');
        $shipment->Shipper->addAddressLine(config('Constants.dhl.CountryNameEn') . '-' . config('Constants.dhl.State') . '-' . config('Constants.dhl.PhoneNumber'));
        $shipment->Shipper->City = config('Constants.dhl.CityCode');
        $shipment->Shipper->PostalCode = config('Constants.dhl.postalCode');
        $shipment->Shipper->CountryCode = config('Constants.dhl.CountryCode');
        $shipment->Shipper->CountryName = config('Constants.dhl.CountryNameEn');

        $shipment->Shipper->Contact->PersonName = config('Constants.dhl.PersonName');
        $shipment->Shipper->Contact->PhoneNumber = config('Constants.dhl.PhoneNumber');
        $shipment->Shipper->Contact->Email = config('Constants.dhl.Email');
        $shipment->Shipper->Contact->PhoneExtension = '+90';
        $shipment->Shipper->Contact->FaxNumber = '';
        $shipment->Shipper->Contact->Telex = '';

        $shipment->ShipmentDetails->GlobalProductCode = $order->global_product_code ?? 'C'; // P: DHL Express Worldwide, D: DHL Same Day, 
        $shipment->ShipmentDetails->LocalProductCode = $order->local_product_code ?? 'C'; // DPD: DHL Parcel Delivery, D2D: DHL Door-to-Door, SAMEDAY: DHL Same-Day Service
        if (Country::isEu($address->country->code) === false) {
            $shipment->ShipmentDetails->DoorTo = 'DD';
        }

        $shipment->ShipmentDetails->Contents = 'Products Shipment for Rana Secrets';
        $shipment->ShipmentDetails->CurrencyCode = config('Constants.dhl.CurrencyCode');
        $shipment->ShipmentDetails->WeightUnit = 'K'; //TODO: I put KG but it not work
        $totalWeight = $order->orderDetails->sum(function ($orderDetail) {
            return $orderDetail->product->weight;
        });
        $shipment->ShipmentDetails->Weight = $totalWeight; //TODO
        $shipment->ShipmentDetails->Date = Carbon::now()->format('Y-m-d');
        $shipment->ShipmentDetails->DimensionUnit = 'C';  //TODO: I put KG but it did not work
        $shipment->ShipmentDetails->InsuredAmount = $order->insurance_total ?? 0;
        $shipment->ShipmentDetails->PackageType = $order->package_type ?? 'PA'; //YP-Your packaging
        $shipment->ShipmentDetails->IsDutiable = Country::isEu($address->country->code) ? 'Y' : 'N';


        $shipment->ShipmentDetails->AdditionalProtection = new \Mtc\Dhl\Datatype\GB\AdditionalProtection();
        $shipment->ShipmentDetails->DOSFlag = 'N';
        $shipment->ShipmentDetails->CustData = config('Constants.dhl.PersonName');
        // $shipment->ShipmentDetails->ShipmentCharges = $order->shipment_cost;

        // Information about Packages in shipment
        $shipment->ShipmentDetails->NumberOfPieces = count($order->orderDetails);
        foreach ($order->orderDetails as $package_id => $orderDetail) {
            $piece = new \Mtc\Dhl\Datatype\GB\Piece();
            $piece->PieceID = $order->user->id . $order->id . $package_id;
            $piece->PackageType = $order->package_type ?? 'CP';
            $piece->Weight = $orderDetail->product->weight / 1000;
            $piece->DimWeight = $orderDetail->product->weight / 1000;
            $shipment->ShipmentDetails->addPiece($piece);
        }
        $shipment->EProcShip = 'N';
        $shipment->LabelImageFormat = 'Dresses';
        $shipment->Label->LabelTemplate = '8X4_PDF';

        $shipment->SoftwareName = 'XMLPI';
        $shipment->SoftwareVersion = '3.0';

        $client = new \Mtc\Dhl\Client\Web('production');

        $xml = $client->call($shipment);

        $resultRequest = simplexml_load_string($xml);

        if (!isset($resultRequest->Note)) {
            return null;
        }

        $result = json_decode(json_encode((array)$resultRequest), TRUE);

        return $result;

        //    } catch (Exception $exception) {
        //        return false;
        //    }
    }
}
