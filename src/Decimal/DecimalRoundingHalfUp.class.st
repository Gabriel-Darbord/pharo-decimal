"
I round to the nearest number. When two are as near, I take the one farther from zero, as is taught at school and asked for by many tax rules.

	'0.125' asDecimal roundedTo: 2 mode: #halfUp.   ""0.13""
	'-0.125' asDecimal roundedTo: 2 mode: #halfUp.   ""-0.13""
"
Class {
	#name : 'DecimalRoundingHalfUp',
	#superclass : 'DecimalRounding',
	#category : 'Decimal-Context',
	#package : 'Decimal',
	#tag : 'Context'
}

{ #category : 'accessing' }
DecimalRoundingHalfUp class >> mode [

	^ #halfUp
]

{ #category : 'rounding' }
DecimalRoundingHalfUp >> isAwayFromZero: anInteger negative: aBoolean discarding: aRemainder of: aUnit [

	^ aRemainder + aRemainder >= aUnit
]
