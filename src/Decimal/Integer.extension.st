Extension { #name : 'Integer' }

{ #category : '*Decimal' }
Integer >> asDecimal [
	"Answer the decimal number equal to me, with all my digits, whatever the precision of the context."

	^ Decimal coefficient: self exponent: 0
]
