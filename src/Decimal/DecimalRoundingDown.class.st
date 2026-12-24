"
I round towards zero: I only cut the digits.

	'0.129' asDecimal roundedTo: 2 mode: #down.   ""0.12""
	'-0.129' asDecimal roundedTo: 2 mode: #down.   ""-0.12""
"
Class {
	#name : 'DecimalRoundingDown',
	#superclass : 'DecimalRounding',
	#category : 'Decimal-Context',
	#package : 'Decimal',
	#tag : 'Context'
}

{ #category : 'accessing' }
DecimalRoundingDown class >> mode [

	^ #down
]

{ #category : 'rounding' }
DecimalRoundingDown >> isAwayFromZero: anInteger negative: aBoolean discarding: aRemainder of: aUnit [

	^ false
]

{ #category : 'rounding' }
DecimalRoundingDown >> overflowsToInfinity: aBoolean [

	^ false
]
