"
I round away from zero as soon as something is discarded.

	'0.121' asDecimal roundedTo: 2 mode: #up.   ""0.13""
	'-0.121' asDecimal roundedTo: 2 mode: #up.   ""-0.13""
"
Class {
	#name : 'DecimalRoundingUp',
	#superclass : 'DecimalRounding',
	#category : 'Decimal-Context',
	#package : 'Decimal',
	#tag : 'Context'
}

{ #category : 'accessing' }
DecimalRoundingUp class >> mode [

	^ #up
]

{ #category : 'rounding' }
DecimalRoundingUp >> isAwayFromZero: anInteger negative: aBoolean discarding: aRemainder of: aUnit [

	^ true
]
