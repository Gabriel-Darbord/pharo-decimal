"
The result is too large for the exponents of the context. When I am not trapped, it is an infinity or the largest finite number, as the rounding says.

	(DecimalContext new maximumExponent: 9) during: [ '9E+9' asDecimal * 2 ].   ""raises me""
"
Class {
	#name : 'DecimalOverflow',
	#superclass : 'DecimalError',
	#category : 'Decimal-Signals',
	#package : 'Decimal',
	#tag : 'Signals'
}

{ #category : 'accessing' }
DecimalOverflow class >> signalName [

	^ #overflow
]
