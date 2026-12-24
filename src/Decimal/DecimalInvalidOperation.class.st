"
The operation has no result: an invalid text, a signaling NaN, zero divided by zero, the root of a negative number, a quantize with too many digits. My message says which one. When I am not trapped, the result is a NaN.

	'twelve' asDecimal.   ""raises me""
"
Class {
	#name : 'DecimalInvalidOperation',
	#superclass : 'DecimalError',
	#category : 'Decimal-Signals',
	#package : 'Decimal',
	#tag : 'Signals'
}

{ #category : 'accessing' }
DecimalInvalidOperation class >> signalName [

	^ #invalidOperation
]
