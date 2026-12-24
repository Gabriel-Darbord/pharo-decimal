"
I do what decimal numbers need from integers: powers of ten, digits, square roots. All my methods are on the class side, and take integers that are zero or positive.

	DecimalDigits countIn: 12345.   ""5""
	DecimalDigits tenTo: 3.   ""1000""
	DecimalDigits squareRootOf: 99.   ""9""

I keep the first powers of ten in a table, which is made when I am loaded and never changes.
"
Class {
	#name : 'DecimalDigits',
	#superclass : 'Object',
	#classVars : [
		'PowersOfTen'
	],
	#category : 'Decimal-Numbers',
	#package : 'Decimal',
	#tag : 'Numbers'
}

{ #category : 'computing' }
DecimalDigits class >> countIn: anInteger [
	"Zero has one digit. The number of bits gives the number of digits, or one less: 1292913986 / (2 raisedTo: 32) is just under the logarithm of 2 in base 10."

	| guess |
	anInteger == 0 ifTrue: [ ^ 1 ].
	guess := anInteger highBit * 1292913986 bitShift: -32.
	^ anInteger < (self tenTo: guess)
		  ifTrue: [ guess ]
		  ifFalse: [ guess + 1 ]
]

{ #category : 'class initialization' }
DecimalDigits class >> initialize [

	PowersOfTen := (0 to: 256) collect: [ :each | 10 raisedToInteger: each ] as: Array
]

{ #category : 'computing' }
DecimalDigits class >> squareRootOf: anInteger [
	"Answer the largest integer whose square is not more than anInteger. Each step of Newton doubles the number of right bits, so I start on the high bits and take more of them at each step."

	| half root bits next |
	anInteger = 0 ifTrue: [ ^ 0 ].
	half := anInteger highBit - 1 // 2.
	root := 1.
	bits := 0.
	half highBit to: 1 by: -1 do: [ :step |
			next := half bitShift: 1 - step.
			root := (root bitShift: next - bits - 1) + ((anInteger bitShift: bits + next - 1 - (2 * half)) // root).
			bits := next ].
	^ root * root > anInteger
		  ifTrue: [ root - 1 ]
		  ifFalse: [ root ]
]

{ #category : 'computing' }
DecimalDigits class >> tenTo: anInteger [

	^ anInteger < 257
		  ifTrue: [ PowersOfTen at: anInteger + 1 ]
		  ifFalse: [ 10 raisedToInteger: anInteger ]
]

{ #category : 'computing' }
DecimalDigits class >> trailingZerosIn: anInteger atMost: aLimit [
	"Answer how many zeros end the digits of anInteger, which is not zero. A multiple of a power of ten is a multiple of the same power of two, so its low bits give a first limit."

	| limit count step rest quotient |
	limit := anInteger lowBit - 1 min: aLimit.
	count := 0.
	rest := anInteger.
	limit > 0 ifFalse: [ ^ 0 ].
	step := 1 bitShift: limit highBit - 1.
	[ step > 0 ] whileTrue: [
			count + step <= limit ifTrue: [
					quotient := rest quo: (self tenTo: step).
					quotient * (self tenTo: step) = rest ifTrue: [
							count := count + step.
							rest := quotient ] ].
			step := step bitShift: -1 ].
	^ count
]
