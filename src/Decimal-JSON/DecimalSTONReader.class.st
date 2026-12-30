"
I read JSON and STON as my superclass does, but a number with a point or an exponent becomes a `Decimal` with all its digits, and not a `Float`. A number without them stays an integer.

	(DecimalSTONReader fromString: '[19.990, 3, 1E3]') printString.   ""'an Array(19.990 3 1E+3)'""
	(DecimalSTONReader fromString: '0.1234567890123456789').   ""0.1234567890123456789""

I accept the texts that my superclass accepts. Only an exponent of more than 18 digits is an error. An exponent takes no memory here, so `1E999999999` is read at once.

Use me for JSON. In a text in STON with other objects, such as `Point[1.5,2.5]`, their numbers become decimal numbers too. The class `STON` still uses its own reader.

"
Class {
	#name : 'DecimalSTONReader',
	#superclass : 'STONReader',
	#category : 'Decimal-JSON',
	#package : 'Decimal-JSON'
}

{ #category : 'instance creation' }
DecimalSTONReader class >> fromString: aString [
	"Answer the object that aString is the text of, in JSON or STON."

	^ (self on: aString readStream) next
]

{ #category : 'parsing-internal' }
DecimalSTONReader >> parseDecimalExponent [
	"Answer the exponent itself, where parseNumberExponent answers the power of ten. As for my superclass, no digit is 0. It would never end on an exponent of more than 18 digits, and Python refuses it too."

	| exponent |
	exponent := (readStream peekFor: $-)
		            ifTrue: [ self parseNumberInteger negated ]
		            ifFalse: [
				            readStream peekFor: $+.
				            self parseNumberInteger ].
	exponent abs > 999999999999999999 ifTrue: [ self error: 'number exponent too large or too small' ].
	^ exponent
]

{ #category : 'parsing-internal' }
DecimalSTONReader >> parseFractionOf: anInteger negative: aBoolean [
	"STON writes a Fraction as 1/3, and a ScaledDecimal as 1/3s2."

	| number |
	number := Fraction numerator: anInteger denominator: self parseNumberInteger.
	(readStream peekFor: $s) ifTrue: [ number := ScaledDecimal newFromNumber: number scale: self parseNumberInteger ].
	^ aBoolean
		  ifTrue: [ number negated ]
		  ifFalse: [ number ]
]

{ #category : 'parsing-internal' }
DecimalSTONReader >> parseNumber [

	| negated number |
	negated := readStream peekFor: $-.
	number := self parseNumberInteger.
	number := (readStream peekFor: $/)
		          ifTrue: [ self parseFractionOf: number negative: negated ]
		          ifFalse: [ (DecimalReader on: readStream) nextAfter: number negative: negated exponent: [ self parseDecimalExponent ] ].
	self consumeWhitespace.
	^ number
]
