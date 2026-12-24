Extension { #name : 'ScaledDecimal' }

{ #category : '*Decimal' }
ScaledDecimal >> asDecimal [
	"Answer the decimal number with the digits that I show, when they are all I have: 1.50s2 asDecimal is 1.50. I can hide more of them, as 1/3s2 does. Then I am rounded as the context of the process asks, like a fraction."

	^ self asDecimalWithScale ifNil: [ super asDecimal ]
]

{ #category : '*Decimal' }
ScaledDecimal >> asDecimalIn: aDecimalContext [

	^ self asDecimalWithScale
		  ifNil: [ super asDecimalIn: aDecimalContext ]
		  ifNotNil: [ :decimal | decimal asDecimalIn: aDecimalContext ]
]

{ #category : '*Decimal' }
ScaledDecimal >> asDecimalWithScale [

	| digits |
	digits := self asFraction * (10 raisedToInteger: scale).
	^ digits isInteger ifTrue: [ Decimal coefficient: digits exponent: scale negated ]
]
