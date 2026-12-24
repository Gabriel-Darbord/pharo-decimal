"
I round away from zero when the last digit kept is 0 or 5, else towards zero. The last digit then tells whether something was discarded, so a second rounding, to fewer digits, gives what one rounding of the exact number gives.

	'0.101' asDecimal roundedTo: 2 mode: #zeroFiveUp.   ""0.11""
	'0.129' asDecimal roundedTo: 2 mode: #zeroFiveUp.   ""0.12""
"
Class {
	#name : 'DecimalRoundingZeroFiveUp',
	#superclass : 'DecimalRounding',
	#category : 'Decimal-Context',
	#package : 'Decimal',
	#tag : 'Context'
}

{ #category : 'accessing' }
DecimalRoundingZeroFiveUp class >> mode [

	^ #zeroFiveUp
]

{ #category : 'rounding' }
DecimalRoundingZeroFiveUp >> isAwayFromZero: anInteger negative: aBoolean discarding: aRemainder of: aUnit [

	^ anInteger \\ 5 = 0
]

{ #category : 'rounding' }
DecimalRoundingZeroFiveUp >> overflowsToInfinity: aBoolean [

	^ false
]
