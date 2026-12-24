Extension { #name : 'String' }

{ #category : '*Decimal' }
String >> asDecimal [
	"Answer the decimal number that I am the text of, with all my digits, whatever the precision of the context: '19.99' asDecimal. Another text is an invalid operation."

	^ Decimal fromString: self
]

{ #category : '*Decimal' }
String >> asDecimalIn: aDecimalContext [
	"Answer the decimal number that I am the text of, rounded as aDecimalContext asks."

	^ Decimal fromString: self in: aDecimalContext
]
