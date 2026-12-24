"
I round to the nearest number. When two are as near, I take the one closer to zero.

	'0.125' asDecimal roundedTo: 2 mode: #halfDown.   ""0.12""
"
Class {
	#name : 'DecimalRoundingHalfDown',
	#superclass : 'DecimalRounding',
	#category : 'Decimal-Context',
	#package : 'Decimal',
	#tag : 'Context'
}

{ #category : 'accessing' }
DecimalRoundingHalfDown class >> mode [

	^ #halfDown
]

{ #category : 'rounding' }
DecimalRoundingHalfDown >> isAwayFromZero: anInteger negative: aBoolean discarding: aRemainder of: aUnit [

	^ aRemainder + aRemainder > aUnit
]
