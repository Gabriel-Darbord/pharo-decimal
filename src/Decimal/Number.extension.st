Extension { #name : 'Number' }

{ #category : '*Decimal' }
Number >> asDecimalOperand [
	"Answer me as an operand of an operation on decimal numbers. Only an integer is one without a decision on how to turn it into a decimal number."

	^ self error: 'Turn the operand into a decimal number first, with asDecimal'
]

{ #category : '*Decimal' }
Number >> isDecimal [
	"Tell whether I am a Decimal."

	^ false
]
