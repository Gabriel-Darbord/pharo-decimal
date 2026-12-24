"
I round to the nearest number. When two are as near, I take the one whose last digit is even, so that the errors of many roundings do not add up. I am the rounding of a new context.

	'0.125' asDecimal roundedTo: 2 mode: #halfEven.   ""0.12""
	'0.135' asDecimal roundedTo: 2 mode: #halfEven.   ""0.14""
"
Class {
	#name : 'DecimalRoundingHalfEven',
	#superclass : 'DecimalRounding',
	#category : 'Decimal-Context',
	#package : 'Decimal',
	#tag : 'Context'
}

{ #category : 'accessing' }
DecimalRoundingHalfEven class >> mode [

	^ #halfEven
]

{ #category : 'rounding' }
DecimalRoundingHalfEven >> isAwayFromZero: anInteger negative: aBoolean discarding: aRemainder of: aUnit [

	| double |
	double := aRemainder + aRemainder.
	^ double > aUnit or: [ double = aUnit and: [ anInteger odd ] ]
]
