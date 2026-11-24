<?php

namespace App\Models\Shipping;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use DHL\Datatype\Base;

class PieceType extends Base
{
    /**
     * Is this object a subobject
     * @var boolean
     */
    protected $_isSubobject = true;

    /**
     * Parent node name of the object
     * @var string
     */
    protected $_xmlNodeName = 'Piece';

    /**
     * Parameters of the datatype
     * @var array
     */
    protected $_params = array(
        'PieceID' => array(
            'type' => '',
            'required' => true,
            'subobject' => false,
        ),
        'PackageTypeCode' => array(
            'type' => '',
            'required' => false,
            'subobject' => false,
        ),
        'Height' => array(
            'type' => '',
            'required' => false,
            'subobject' => false,
        ),
        'Depth' => array(
            'type' => '',
            'required' => false,
            'subobject' => false,
        ),
        'Width' => array(
            'type' => '',
            'required' => false,
            'subobject' => false,
        ),
        'Weight' => array(
            'type' => '',
            'required' => true,
            'subobject' => false,
        ),
    );
}
