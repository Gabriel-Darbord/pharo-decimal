"
The exponent of the result was changed to fit the limits of the context. The value is the same.

	(DecimalContext new maximumExponent: 9; trap: #clamped) during: [ '0E+20' asDecimal plus ].   ""raises me""
"
Class {
	#name : 'DecimalClamped',
	#superclass : 'DecimalError',
	#category : 'Decimal-Signals',
	#package : 'Decimal',
	#tag : 'Signals'
}

{ #category : 'accessing' }
DecimalClamped class >> signalName [

	^ #clamped
]
