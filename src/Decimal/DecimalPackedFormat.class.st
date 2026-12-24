"
I am a format with packed digits, also called DPD: ten bits, a declet, hold three digits. The first digit of the number is apart, in the five bits after the sign.

`Digits` has the number from 0 to 999 of each of the 1024 declets, and `Declets` the declet of each number. Twenty-four declets are second ways to write a number: I read them and never write them.

	((DecimalFormat packed: 64) encode: 123456 asDecimal) hex.   ""'2238000000028e56'""
"
Class {
	#name : 'DecimalPackedFormat',
	#superclass : 'DecimalFormat',
	#classVars : [
		'Declets',
		'Digits'
	],
	#category : 'Decimal-Formats',
	#package : 'Decimal',
	#tag : 'Formats'
}

{ #category : 'private' }
DecimalPackedFormat class >> digitsOf: anInteger [
	"Answer the number from 0 to 999 of a declet. A digit up to 7 has three bits of its own, and 8 or 9 only one. The bits 4, 3 and 2, and for three large digits also 7 and 6, tell which digits are the large ones. The standard names the bits of a declet pqr stu v wxy, from the first to the last."

	| pqr stu wxy pq st r u y |
	pqr := anInteger bitShift: -7.
	stu := (anInteger bitShift: -4) bitAnd: 7.
	wxy := anInteger bitAnd: 7.
	(anInteger bitAt: 4) = 0 ifTrue: [ ^ pqr * 100 + (stu * 10) + wxy ].
	pq := pqr bitAnd: 6.
	st := stu bitAnd: 6.
	r := 8 + (pqr bitAnd: 1).
	u := 8 + (stu bitAnd: 1).
	y := wxy bitAnd: 1.
	wxy < 2 ifTrue: [ ^ pqr * 100 + (stu * 10) + 8 + y ].
	wxy < 4 ifTrue: [ ^ pqr * 100 + (u * 10) + st + y ].
	wxy < 6 ifTrue: [ ^ r * 100 + (stu * 10) + pq + y ].
	st = 0 ifTrue: [ ^ r * 100 + (u * 10) + pq + y ].
	st = 2 ifTrue: [ ^ r * 100 + (pq + u - 8 * 10) + 8 + y ].
	st = 4 ifTrue: [ ^ pqr * 100 + (u * 10) + 8 + y ].
	^ r * 100 + (u * 10) + 8 + y
]

{ #category : 'class initialization' }
DecimalPackedFormat class >> initialize [

	Digits := (0 to: 1023) collect: [ :declet | self digitsOf: declet ].
	Declets := Array new: 1000.
	"From the last to the first, so that the declet that stays is the smallest one, whose bits without a meaning are 0."
	1023 to: 0 by: -1 do: [ :declet | Declets at: (Digits at: declet + 1) + 1 put: declet ]
]

{ #category : 'private' }
DecimalPackedFormat >> exponentWidth [
	"Answer how many bits of the exponent come after the five bits that begin it."

	^ width // 16 + 4
]

{ #category : 'private' }
DecimalPackedFormat >> finiteNegative: aBoolean kind: anInteger word: aWord [

	| place high first |
	place := self trailingWidth.
	anInteger < 24
		ifTrue: [
				high := anInteger bitShift: -3.
				first := anInteger bitAnd: 7 ]
		ifFalse: [
				high := (anInteger bitShift: -1) bitAnd: 3.
				first := 8 + (anInteger bitAnd: 1) ].
	^ DecimalFinite
		  negative: aBoolean
		  coefficient:
		  first * (DecimalDigits tenTo: context precision - 1) + (self trailingDigits: (aWord bitAnd: (1 bitShift: place) - 1))
		  exponent:
			  (high bitShift: self exponentWidth) + ((aWord bitShift: place negated) bitAnd: (1 bitShift: self exponentWidth) - 1)
			  + context tinyExponent
]

{ #category : 'private' }
DecimalPackedFormat >> trailingBits: anInteger [

	| rest bits quotient place |
	rest := anInteger.
	bits := 0.
	place := 0.
	[ rest = 0 ] whileFalse: [
			quotient := rest // 1000.
			bits := bits + ((Declets at: rest - (quotient * 1000) + 1) bitShift: place).
			place := place + 10.
			rest := quotient ].
	^ bits
]

{ #category : 'private' }
DecimalPackedFormat >> trailingDigits: anInteger [

	| number |
	number := 0.
	10 - self trailingWidth to: 0 by: 10 do: [ :place |
	number := number * 1000 + (Digits at: ((anInteger bitShift: place) bitAnd: 1023) + 1) ].
	^ number
]

{ #category : 'private' }
DecimalPackedFormat >> wordOfCoefficient: anInteger biasedExponent: anotherInteger [

	| unit first high kind |
	unit := DecimalDigits tenTo: context precision - 1.
	first := anInteger // unit.
	high := anotherInteger bitShift: self exponentWidth negated.
	kind := first < 8
		        ifTrue: [ (high bitShift: 3) + first ]
		        ifFalse: [ 16 + (high bitShift: 1) + first ].
	^ (kind bitShift: width - 6) + ((anotherInteger bitAnd: (1 bitShift: self exponentWidth) - 1) bitShift: self trailingWidth)
	  + (self trailingBits: anInteger - (first * unit))
]
