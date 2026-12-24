"
I am a way to round a number that has too many digits. Each of my subclasses is one of the eight ways of the General Decimal Arithmetic, and has one instance. A context names it with a symbol:

	#halfEven   to the nearest, and to an even last digit when both are as near
	#halfUp   to the nearest, and away from zero when both are as near
	#halfDown   to the nearest, and towards zero when both are as near
	#up   away from zero
	#down   towards zero
	#ceiling   towards positive infinity
	#floor   towards negative infinity
	#zeroFiveUp   away from zero when the last digit kept is 0 or 5, else towards zero

	(DecimalRounding named: #halfEven) isAwayFromZero: 12 negative: false discarding: 5 of: 10.   ""false""
"
Class {
	#name : 'DecimalRounding',
	#superclass : 'Object',
	#classVars : [
		'Modes'
	],
	#category : 'Decimal-Context',
	#package : 'Decimal',
	#tag : 'Context'
}

{ #category : 'class initialization' }
DecimalRounding class >> initialize [

	self == DecimalRounding ifFalse: [ ^ self ].
	Modes := IdentityDictionary new.
	self subclassesDo: [ :each | Modes at: each mode put: each new ]
]

{ #category : 'accessing' }
DecimalRounding class >> mode [
	"Answer the symbol that names me."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
DecimalRounding class >> modes [
	"Answer the names of the eight ways to round."

	^ Modes keys sorted
]

{ #category : 'accessing' }
DecimalRounding class >> named: aSymbol [

	^ Modes at: aSymbol ifAbsent: [ self error: 'There is no rounding ' , aSymbol printString ]
]

{ #category : 'rounding' }
DecimalRounding >> isAwayFromZero: anInteger negative: aBoolean discarding: aRemainder of: aUnit [
	"Tell whether anInteger, the digits that are kept, must grow by one. aRemainder is what is discarded, more than zero and less than aUnit, where aUnit is worth one in the last digit kept. aBoolean tells whether the number is negative."

	^ self subclassResponsibility
]

{ #category : 'rounding' }
DecimalRounding >> makesZeroNegative [
	"Tell whether a sum that is zero, of a positive and a negative number, is minus zero."

	^ false
]

{ #category : 'accessing' }
DecimalRounding >> mode [

	^ self class mode
]

{ #category : 'rounding' }
DecimalRounding >> overflowsToInfinity: aBoolean [
	"Tell whether a number that is too large becomes an infinity, or else the largest finite number. aBoolean tells whether the number is negative."

	^ true
]
