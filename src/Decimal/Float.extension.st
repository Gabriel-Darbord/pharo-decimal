Extension { #name : 'Float' }

{ #category : '*Decimal' }
Float >> adaptToDecimal: aDecimal andCompare: aSymbol [
	"Compare the exact values."

	^ aDecimal perform: aSymbol with: self asDecimal
]

{ #category : '*Decimal' }
Float >> adaptToDecimal: aDecimal andSend: aSymbol [
	"I am seldom the number that a person wrote, so I take no part in decimal arithmetic without a decision."

	^ self asDecimalOperand
]

{ #category : '*Decimal' }
Float >> asDecimal [
	"Answer the decimal number equal to me, with all its digits, whatever the precision of the context. A Float is a fraction of a power of two, so 0.1 asDecimal has 55 digits. The number that a person sees is in the text: 0.1 printString asDecimal."

	| fraction places |
	self isNaN ifTrue: [ ^ Decimal nan ].
	self isInfinite ifTrue: [
			^ self > 0.0
				  ifTrue: [ Decimal infinity ]
				  ifFalse: [ Decimal negativeInfinity ] ].
	self = 0.0 ifTrue: [
			^ self signBit = 0
				  ifTrue: [ Decimal zero ]
				  ifFalse: [ Decimal negativeZero ] ].
	fraction := self asTrueFraction.
	places := fraction denominator highBit - 1.
	^ Decimal coefficient: fraction numerator * (5 raisedToInteger: places) exponent: places negated
]

{ #category : '*Decimal' }
Float >> asDecimalIn: aDecimalContext [
	"Answer the decimal number nearest to my exact value, rounded as aDecimalContext asks."

	^ self asDecimal asDecimalIn: aDecimalContext
]
