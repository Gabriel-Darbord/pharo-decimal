"
I read JSON as my superclass does, but a number with a point or an exponent becomes a `Decimal` with all its digits, and not a `Float`. A number without them stays an integer.

	(DecimalNeoJSONReader fromString: '[19.990, 3, 1E3]') printString.   ""'an Array(19.990 3 1E+3)'""
	(DecimalNeoJSONReader fromString: '0.1234567890123456789').   ""0.1234567890123456789""

Everything else of NeoJSON works with me: mappings, `mapClass:`, `propertyNamesAsSymbols:`.

I accept and refuse the texts that my superclass does. So an exponent beyond those of a `Float` is an error:

	DecimalNeoJSONReader fromString: '1E999999999'.   ""raises NeoJSONParseError""

"
Class {
	#name : 'DecimalNeoJSONReader',
	#superclass : 'NeoJSONReader',
	#category : 'Decimal-NeoJSON',
	#package : 'Decimal-NeoJSON'
}

{ #category : 'parsing' }
DecimalNeoJSONReader >> parseDecimalExponent [
	"Answer the exponent itself, where parseNumberExponent answers the power of ten. The limits are the same, so that I refuse the numbers that my superclass refuses."

	| exponent |
	exponent := (readStream peekFor: $-)
		            ifTrue: [ self parseNumberInteger negated ]
		            ifFalse: [
				            readStream peekFor: $+.
				            self parseNumberInteger ].
	(exponent between: Float emin and: Float emax) ifFalse: [ self error: 'number exponent too large or too small' ].
	^ exponent
]

{ #category : 'parsing' }
DecimalNeoJSONReader >> parseNumber [

	| negated number |
	negated := readStream peekFor: $-.
	number := (DecimalReader on: readStream)
		          nextAfter: self parseNumberInteger
		          negative: negated
		          exponent: [ self parseDecimalExponent ].
	self consumeWhitespace.
	^ number
]
