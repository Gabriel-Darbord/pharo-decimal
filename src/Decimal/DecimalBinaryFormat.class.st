"
I am a format whose digits are one binary integer, also called BID. The exponent comes right after the sign. When the integer needs one bit more than its place has, two bits that are set say so, and its first three bits, always 100, are left out.

	((DecimalFormat binary: 64) encode: 123456 asDecimal) hex.   ""'31c000000001e240'""
"
Class {
	#name : 'DecimalBinaryFormat',
	#superclass : 'DecimalFormat',
	#category : 'Decimal-Formats',
	#package : 'Decimal',
	#tag : 'Formats'
}

{ #category : 'private' }
DecimalBinaryFormat >> finiteNegative: aBoolean kind: anInteger word: aWord [

	| place hidden coefficient |
	"The place where the digits begin, and the bit before them that is not written."
	anInteger < 24
		ifTrue: [
				place := self trailingWidth + 3.
				hidden := 0 ]
		ifFalse: [
				place := self trailingWidth + 1.
				hidden := 4 bitShift: place ].
	coefficient := hidden + (aWord bitAnd: (1 bitShift: place) - 1).
	(DecimalDigits countIn: coefficient) > context precision ifTrue: [ coefficient := 0 ].
	^ DecimalFinite
		  negative: aBoolean
		  coefficient: coefficient
		  exponent: ((aWord bitShift: place negated) bitAnd: (1 bitShift: width // 16 + 6) - 1) + context tinyExponent
]

{ #category : 'private' }
DecimalBinaryFormat >> trailingBits: anInteger [

	^ anInteger
]

{ #category : 'private' }
DecimalBinaryFormat >> trailingDigits: anInteger [

	^ anInteger
]

{ #category : 'private' }
DecimalBinaryFormat >> wordOfCoefficient: anInteger biasedExponent: anotherInteger [

	| place |
	place := self trailingWidth + 3.
	^ anInteger < (1 bitShift: place)
		  ifTrue: [ (anotherInteger bitShift: place) + anInteger ]
		  ifFalse: [ (3 bitShift: width - 3) + (anotherInteger bitShift: place - 2) + (anInteger bitAnd: (1 bitShift: place - 2) - 1) ]
]
