"
I round towards positive infinity.

	'0.121' asDecimal roundedTo: 2 mode: #ceiling.   ""0.13""
	'-0.129' asDecimal roundedTo: 2 mode: #ceiling.   ""-0.12""
"
Class {
	#name : 'DecimalRoundingCeiling',
	#superclass : 'DecimalRounding',
	#category : 'Decimal-Context',
	#package : 'Decimal',
	#tag : 'Context'
}

{ #category : 'accessing' }
DecimalRoundingCeiling class >> mode [

	^ #ceiling
]

{ #category : 'rounding' }
DecimalRoundingCeiling >> isAwayFromZero: anInteger negative: aBoolean discarding: aRemainder of: aUnit [

	^ aBoolean not
]

{ #category : 'rounding' }
DecimalRoundingCeiling >> overflowsToInfinity: aBoolean [

	^ aBoolean not
]
