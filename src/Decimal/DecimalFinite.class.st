"
I am a finite decimal number. My value is my coefficient times ten to the power of my exponent, with a minus sign when I am negative. The number 1.20 has the coefficient 120 and the exponent -2.

	Decimal coefficient: 120 exponent: -2.   ""1.20""
	'1E+3' asDecimal coefficient.   ""1""
	'-0.00' asDecimal isSigned.   ""true""

The exponent costs no memory, however large it is. An operation adds zeros to a coefficient only when they can change the result.
"
Class {
	#name : 'DecimalFinite',
	#superclass : 'Decimal',
	#instVars : [
		'coefficient',
		'exponent'
	],
	#category : 'Decimal-Numbers',
	#package : 'Decimal',
	#tag : 'Numbers'
}

{ #category : 'accessing' }
DecimalFinite class >> exactLimit [
	"Answer the largest exponent for which I am turned into an integer or a fraction. Such an integer has a hundred thousand digits, and takes some hundredths of a second to build."

	^ 100000
]

{ #category : 'instance creation' }
DecimalFinite class >> negative: aBoolean coefficient: anInteger exponent: anotherInteger [

	^ self basicNew setNegative: aBoolean coefficient: anInteger exponent: anotherInteger
]

{ #category : 'accessing' }
DecimalFinite >> adjustedExponent [
	"Answer the power of ten of my first digit, as in scientific notation: 2 for 120.5."

	^ exponent + (DecimalDigits countIn: coefficient) - 1
]

{ #category : 'converting' }
DecimalFinite >> asDecimalIn: aDecimalContext [

	^ aDecimalContext negative: negative coefficient: coefficient exponent: exponent
]

{ #category : 'accessing' }
DecimalFinite >> coefficient [
	"Answer my digits as an integer: 120 for 1.20."

	^ coefficient
]

{ #category : 'private' }
DecimalFinite >> engineeringPoint: anInteger [
	"Answer how many digits come before the point, one to three, so that the exponent is a multiple of three. A zero gets zeros after the point instead, so that its exponent is kept."

	^ coefficient = 0
		  ifTrue: [ anInteger + 1 \\ 3 - 1 ]
		  ifFalse: [ anInteger - 1 \\ 3 + 1 ]
]

{ #category : 'private' }
DecimalFinite >> exactValue [
	"Answer the integer or the reduced fraction equal to me."

	| value zeros |
	coefficient = 0 ifTrue: [ ^ 0 ].
	value := negative
		         ifTrue: [ coefficient negated ]
		         ifFalse: [ coefficient ].
	exponent >= 0 ifTrue: [ ^ value * (DecimalDigits tenTo: exponent) ].
	zeros := DecimalDigits trailingZerosIn: coefficient atMost: exponent negated.
	^ value // (DecimalDigits tenTo: zeros) / (DecimalDigits tenTo: exponent negated - zeros)
]

{ #category : 'accessing' }
DecimalFinite >> exponent [
	"Answer the power of ten of my last digit: -2 for 1.20."

	^ exponent
]

{ #category : 'private' }
DecimalFinite >> hasExactValue [
	"Tell whether the integer or the fraction equal to me is small enough to build. The place of the first digit decides, so that equal numbers give the same answer."

	^ coefficient = 0 or: [ self adjustedExponent abs <= self class exactLimit ]
]

{ #category : 'comparing' }
DecimalFinite >> hash [
	"Answer the hash of the integer or the fraction equal to me. When that would have too many digits to build it, the hash is that of my digits without the zeros at the end, and of their exponent."

	| zeros |
	coefficient = 0 ifTrue: [ ^ 0 hash ].
	self hasExactValue ifTrue: [ ^ self exactValue hash ].
	zeros := DecimalDigits trailingZerosIn: coefficient atMost: coefficient highBit.
	^ (coefficient // (DecimalDigits tenTo: zeros)) hash bitXor: (exponent + zeros) hash
]

{ #category : 'testing' }
DecimalFinite >> isFinite [

	^ true
]

{ #category : 'testing' }
DecimalFinite >> isZero [

	^ coefficient = 0
]

{ #category : 'private' }
DecimalFinite >> magnitudeOrderFrom: aDecimal [
	"Compare without the signs. The first digits are compared by their place before any zero is added, so that a large exponent costs nothing."

	| other gap |
	other := aDecimal coefficient.
	gap := exponent - aDecimal exponent.
	(gap = 0 or: [ coefficient = 0 or: [ other = 0 ] ]) ifTrue: [ ^ (coefficient - other) sign ].
	self adjustedExponent = aDecimal adjustedExponent ifFalse: [ ^ (self adjustedExponent - aDecimal adjustedExponent) sign ].
	^ gap > 0
		  ifTrue: [ (coefficient * (DecimalDigits tenTo: gap) - other) sign ]
		  ifFalse: [ (coefficient - (other * (DecimalDigits tenTo: gap negated))) sign ]
]

{ #category : 'private' }
DecimalFinite >> orderFrom: aDecimal [

	| sign |
	aDecimal isFinite ifFalse: [ ^ (aDecimal orderFrom: self) negated ].
	(negative = aDecimal isSigned or: [ coefficient = 0 and: [ aDecimal isZero ] ]) ifFalse: [ ^ self signOfOne ].
	sign := self magnitudeOrderFrom: aDecimal.
	^ negative
		  ifTrue: [ sign negated ]
		  ifFalse: [ sign ]
]

{ #category : 'private' }
DecimalFinite >> printDigits: digits pointAfter: anInteger on: aStream [

	anInteger <= 0 ifTrue: [
			aStream nextPutAll: '0.'.
			anInteger negated timesRepeat: [ aStream nextPut: $0 ].
			^ aStream nextPutAll: digits ].
	anInteger >= digits size ifTrue: [
			aStream nextPutAll: digits.
			^ anInteger - digits size timesRepeat: [ aStream nextPut: $0 ] ].
	aStream
		next: anInteger putAll: digits startingAt: 1;
		nextPut: $.;
		next: digits size - anInteger putAll: digits startingAt: anInteger + 1
]

{ #category : 'printing' }
DecimalFinite >> printOn: aStream engineering: aBoolean [
	"The point goes after the first digits when an exponent is written. A plain form is used when the exponent is not positive and at most five zeros follow the point."

	| digits left point |
	digits := coefficient printString.
	left := digits size + exponent.
	point := (exponent <= 0 and: [ left > -6 ])
		         ifTrue: [ left ]
		         ifFalse: [
				         aBoolean
					         ifTrue: [ self engineeringPoint: left ]
					         ifFalse: [ 1 ] ].
	negative ifTrue: [ aStream nextPut: $- ].
	self printDigits: digits pointAfter: point on: aStream.
	left = point ifTrue: [ ^ self ].
	aStream nextPut: $E.
	left > point ifTrue: [ aStream nextPut: $+ ].
	aStream print: left - point
]

{ #category : 'initialization' }
DecimalFinite >> setNegative: aBoolean coefficient: anInteger exponent: anotherInteger [

	negative := aBoolean.
	coefficient := anInteger.
	exponent := anotherInteger
]
