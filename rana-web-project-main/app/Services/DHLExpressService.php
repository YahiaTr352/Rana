<?php

namespace App\Services;

use App\Models\Address;
use App\Models\Country;
use App\Models\DhlShipment;
use App\Models\Order;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Mtc\Dhl\Datatype\AM\PieceType;
use GuzzleHttp\Client;


class DHLExpressService
{
    protected $baseUrl = 'https://express.api.dhl.com/mydhlapi';

    protected $apiKey;
    protected $apiSecret;

    public function __construct()
    {
        $this->apiKey = config('Constants.dhl.express_api_key');
        $this->apiSecret = config('Constants.dhl.express_api_secret');
    }

    public function createShipment($address = null, $order = null, $return = false)
    {
        $data = $this->data($address, $order, $return);
        // info("DHL");
        // info(print_r($data, true));
        $endpoint = '/shipments';
        try {
            $response = Http::withHeaders($this->getHeaders())
                ->withBasicAuth($this->apiKey, $this->apiSecret)
                ->post($this->baseUrl . $endpoint, $data);
            if ($response->failed()) {
                logger("dhl express error: " . print_r($response->body(), true));
                return false;
            }
            if (!isset($response['documents']))
                return false;
            $documents = $response['documents'];
            $shipment = DhlShipment::firstOrCreate([
                'number' => $response['shipmentTrackingNumber'],
                'order_id' => $return ? $order->order_id : $order->id
            ], [
                'status' => 'Pending',
                'estimated_delivery' => $response['estimatedDeliveryDate']['estimatedDeliveryDate'],
                'package_tracking_number' => $response['packages'][0]['trackingNumber']
            ]);
            foreach ($documents as $document) {
                $content = base64_decode($document['content']);
                $filename = $document['typeCode'] . '_' . time() . rand() . '.pdf';
                Storage::disk('public')->put($filename, $content);
                $filePath = 'storage/' . $filename;
                if ($document['typeCode'] != 'invoice')
                    $shipment->update(['file' => $filePath]);
                else
                    $shipment->update(['invoice_file' => $filePath]);
            }
            return $response->json();
        } catch (\Exception $e) {
            \Log::info("dhl express error: " . print_r($e->getMessage(), true));
            return ['error' => $e->getMessage()];
        }
    }

    public function trackShipment(DhlShipment $shipment)
    {
        $endpoint = "/shipments/$shipment->number/tracking?pieceTrackingNumber=$shipment->package_tracking_number";
        try {
            $response = Http::withHeaders($this->getHeaders())
                ->withBasicAuth($this->apiKey, $this->apiSecret)
                ->get($this->baseUrl . $endpoint);
            $res = $response->json();
            return $res['shipments'][0]['status'];
        } catch (\Exception $e) {
            return $e->getMessage();
        }
    }
    public function testTrackShipment($number)
    {
        $endpoint = "https://express.api.dhl.com/mydhlapi/shipments/$number/proof-of-delivery";
        // $endpoint = "https://express.api.dhl.com/mydhlapi/shipments/$number/tracking";
        try {
            $response = Http::withHeaders($this->getHeaders())
                ->withBasicAuth($this->apiKey, $this->apiSecret)
                ->get($endpoint);
            return $response->json();
            $document = $response->json()['documents'][0];
            $content = base64_decode($document['content']);
            $filename = $document['typeCode'] . '_' . time() . rand() . '.pdf';
            Storage::disk('public')->put($filename, $content);
            $filePath = 'storage/' . $filename;
            return $filePath;
        } catch (\Exception $e) {
            return  $e->getMessage();
        }
    }

    public function getProducts($address = null, $weight = 0.5, $height = 1, $length = 1, $width = 1)
    {
        if ($address == null)
            $address = Address::latest()->first();
        $response = Http::withHeaders([
            'Message-Reference' => 'YOUR_MESSAGE_REFERENCE_123456',
            'Message-Reference-Date' => 'YOUR_MESSAGE_REFERENCE_DATE',
            'Plugin-Name' => 'YOUR_PLUGIN_NAME',
            'Plugin-Version' => 'YOUR_PLUGIN_VERSION',
            'Shipping-System-Platform-Name' => 'YOUR_SYSTEM_PLATFORM_NAME',
            'Shipping-System-Platform-Version' => 'YOUR_SYSTEM_PLATFORM_VERSION',
            'Webstore-Platform-Name' => 'YOUR_WEBSTORE_PLATFORM_NAME',
            'Webstore-Platform-Version' => 'YOUR_WEBSTORE_PLATFORM_VERSION',
        ])
            ->withBasicAuth($this->apiKey, $this->apiSecret)
            ->get($this->baseUrl . "/products", [
                'accountNumber' => config('Constants.dhl.shipperAccountNumber'),
                'originCountryCode' => 'DE',
                'originCityName' => 'Berlin',
                'destinationCountryCode' => $address->country->code,
                'destinationCityName' => $address->city?->name,
                'weight' => $weight,
                'length' => $length,
                'width' => $width,
                'height' => $height,
                'plannedShippingDate' => now()->addDay()->format('Y-m-d'),
                'isCustomsDeclarable' => 'true',
                'unitOfMeasurement' => 'metric',
            ]);
        if ($response->successful())
            return $response->json();
        else {
            $errorResponse = $response->json();
            // $errorMessage = isset($errorResponse['message']) ? $errorResponse['message'] : 'Unknown error';
            info(print_r($response, true));
            return false;
        }
    }

    // You may add more methods based on the DHL Express MyDHL API documentation.

    protected function getHeaders()
    {
        return [
            'Content-Type' => 'application/json',
        ];
    }


    protected function data($address, $order, $return = false)
    {
        info("address in data : " . $address?->id);
        $weight = 0;
        $height = 0;
        $length = 0;
        $width = 0;
        $line_items = [];
        foreach ($order->orderDetails as $index => $orderDetail) {
            if ($return) {
                $quantity = $orderDetail->quantity;
                $orderDetail = $orderDetail->order_detail;
            } else {
                $quantity = $orderDetail->quantity;
            }
            $weight += $orderDetail->product?->weight ?? 0.1;
            $height += 1;
            $length += 1;
            $width += 1;
            $line_items[] = [
                "number" => $index + 1,
                "description" => $orderDetail->product->name,
                "price" => $orderDetail->price,
                "quantity" => [
                    "value" => $quantity,
                    "unitOfMeasurement" => "GM",
                ],
                "exportReasonType" => "permanent",
                "manufacturerCountry" => "DE",
                "exportControlClassificationNumber" => "US123456789",
                "weight" => [
                    "netValue" => $orderDetail->product->weight,
                    "grossValue" => $orderDetail->product->weight,
                ],
                "isTaxesPaid" => true,
                "additionalInformation" => [
                    "450pages",
                ],
                "customerReferences" => [
                    [
                        "typeCode" => "AFE",
                        "value" => "1299210",
                    ],
                ],
            ];
        }
        $shipperDetails = [
            "postalAddress" => [
                "postalCode" => "10247",
                "cityName" => "Berlin",
                "countryCode" => "DE",
                "addressLine1" => "jessner Strasse. 25. 0EG , Right side",
                "addressLine2" => "Bezirk Friedrichshain-Kreuzberg",
                "addressLine3" => "jessner Strasse. 25. 0EG",
                "countyName" => "Berlin",
                "countryName" => "Germany",
            ],
            "contactInformation" => [
                "email" => config('Constants.dhl.Email'),
                "phone" => config('Constants.dhl.PhoneNumber'),
                "mobilePhone" => config('Constants.dhl.PhoneNumber'),
                "companyName" => config('Constants.dhl.CompanyName'),
                "fullName" => config('Constants.dhl.PersonName'),
            ],
            "typeCode" => "business",
        ];
        $receiverDetails = [
            "postalAddress" => [
                "cityName" => $address->city?->name,
                "countryCode" => $address->country->code,
                "postalCode" => $address->postal_code,
                "addressLine1" => $address->address,
                "countryName" => $address->country->name,
            ],
            "contactInformation" => [
                "email" => $address->user->email,
                "phone" => $address->phone,
                "mobilePhone" => $address->phone,
                "companyName" => $address->user->name,
                "fullName" => $address->user->name,
            ],
            "typeCode" => "business",
        ];
        $products = $this->getProducts($address, $weight, $height, $length, $width);
        // info("DHL products");
        // info(print_r($products, true));
        if (!$products)
            return false;
        $productCode = $products['products'][0]['productCode'];
        $localProductCode = $products['products'][0]['localProductCode'];
        foreach ($products['products'] as $product) {
            if ($product['productName'] == "EXPRESS WORLDWIDE NONDOC") {
                $productCode = $product['productCode'];
                $localProductCode = $product['localProductCode'];
            }
        }
        $data = [
            // "plannedShippingDateAndTime" => "2024-01-10T19:19:40 GMT+00:00",
            "plannedShippingDateAndTime" => now()->addDay()->format('Y-m-d\TH:i:s \G\M\TP'),
            "pickup" => [
                "isRequested" => false,
            ],
            "productCode" => $productCode,
            "localProductCode" => $localProductCode,
            "getRateEstimates" => false,
            "accounts" => [
                [
                    "typeCode" => "shipper",
                    "number" => config('Constants.dhl.shipperAccountNumber'),
                ],
            ],
            "outputImageProperties" => [
                "printerDPI" => 300,
                "encodingFormat" => "pdf",
                "imageOptions" => [
                    [
                        "typeCode" => "invoice",
                        "templateName" => "COMMERCIAL_INVOICE_P_10",
                        "isRequested" => true,
                        "invoiceType" => "commercial",
                        "languageCode" => "eng",
                        "languageCountryCode" => "US",
                    ],
                    [
                        "typeCode" => "waybillDoc",
                        "templateName" => "ARCH_8x4",
                        "isRequested" => true,
                        "hideAccountNumber" => false,
                        "numberOfCopies" => 1,
                    ],
                    [
                        "typeCode" => "label",
                        "templateName" => "ECOM26_84_001",
                        "renderDHLLogo" => true,
                        "fitLabelsToA4" => false,
                    ],
                ],
                "splitTransportAndWaybillDocLabels" => true,
                "allDocumentsInOneImage" => false,
                "splitDocumentsByPages" => false,
                "splitInvoiceAndReceipt" => true,
                "receiptAndLabelsInOneImage" => false,
            ],
            "customerDetails" => [
                "shipperDetails" => $return ? $receiverDetails : $shipperDetails,
                "receiverDetails" => $return ? $shipperDetails : $receiverDetails,
            ],
            "content" => [
                "packages" => [
                    [
                        "typeCode" => "2BP",
                        "weight" => $weight,
                        "dimensions" => [
                            "length" => $length,
                            "width" => $width,
                            "height" => $height,
                        ],
                        "customerReferences" => [
                            [
                                "value" => "3654673",
                                "typeCode" => "CU",
                            ],
                        ],
                        "description" => "Piece content description",
                        "labelDescription" => "bespoke label description",
                    ],
                ],
                "isCustomsDeclarable" => true,
                "declaredValue" => 120,
                "declaredValueCurrency" => "USD",
                "exportDeclaration" => [
                    "lineItems" => $line_items,
                    "invoice" => [
                        "number" => "2667168671",
                        "date" => "2022-10-22",
                        "instructions" => [
                            "Handle with care",
                        ],
                        "totalNetWeight" => 0.4,
                        "totalGrossWeight" => 0.5,
                        "customerReferences" => [
                            [
                                "typeCode" => "UCN",
                                "value" => "UCN-783974937",
                            ],
                            [
                                "typeCode" => "CN",
                                "value" => "CUN-76498376498",
                            ],
                            [
                                "typeCode" => "RMA",
                                "value" => "MyDHLAPI-TESTREF-001",
                            ],
                        ],
                        "termsOfPayment" => "100 days",
                    ],
                    "packageMarks" => "Clothing",
                    "declarationNotes" => [
                        [
                            "value" => "up to three declaration notes",
                        ],
                    ],
                    "shipmentType" => "personal",
                ],
                "description" => "Shipment",
                "incoterm" => "DAP",
                "unitOfMeasurement" => "metric",
            ],
            "shipmentNotification" => [
                [
                    "typeCode" => "email",
                    "receiverId" => config('Constants.dhl.Email'),
                    "languageCode" => "eng",
                    "languageCountryCode" => "UK",
                    "bespokeMessage" => "message to be included in the notification",
                ],
            ],
            "getTransliteratedResponse" => false,
            "estimatedDeliveryDate" => [
                "isRequested" => true,
                "typeCode" => "QDDC",
            ],
            "getAdditionalInformation" => [
                [
                    "typeCode" => "pickupDetails",
                    "isRequested" => true,
                ],
            ],
        ];
        return $data;
    }

    public function proofOfDelivery($shipment)
    {
        $response = Http::withHeaders([
            'Message-Reference' => 'YOUR_MESSAGE_REFERENCE_123456',
            'Message-Reference-Date' => 'YOUR_MESSAGE_REFERENCE_DATE',
            'Plugin-Name' => 'YOUR_PLUGIN_NAME',
            'Plugin-Version' => 'YOUR_PLUGIN_VERSION',
            'Shipping-System-Platform-Name' => 'YOUR_SYSTEM_PLATFORM_NAME',
            'Shipping-System-Platform-Version' => 'YOUR_SYSTEM_PLATFORM_VERSION',
            'Webstore-Platform-Name' => 'YOUR_WEBSTORE_PLATFORM_NAME',
            'Webstore-Platform-Version' => 'YOUR_WEBSTORE_PLATFORM_VERSION',
        ])
            ->withBasicAuth($this->apiKey, $this->apiSecret)
            ->get($this->baseUrl . "/shipments/$shipment/proof-of-delivery");
        return $response->json();
    }
}
