"
I round towards negative infinity.

	'0.129' asDecimal roundedTo: 2 mode: #floor.   ""0.12""
	'-0.121' asDecimal roundedTo: 2 mode: #floor.   ""-0.13""
"
Class {
	#name : 'DecimalRoundingFloor',
	#superclass : 'DecimalRounding',
	#category : 'Decimal-Context',
	#package : 'Decimal',
	#tag : 'Context'
}

{ #category : 'accessing' }
DecimalRoundingFloor class >> mode [

	^ #floor
]

{ #category : 'rounding' }
DecimalRoundingFloor >> isAwayFromZero: anInteger negative: aBoolean discarding: aRemainder of: aUnit [

	^ aBoolean
]

{ #category : 'rounding' }
DecimalRoundingFloor >> makesZeroNegative [

	^ true
]

{ #category : 'rounding' }
DecimalRoundingFloor >> overflowsToInfinity: aBoolean [

	^ aBoolean
]
