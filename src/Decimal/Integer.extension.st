Extension { #name : 'Integer' }

{ #category : '*Decimal' }
Integer >> adaptToDecimal: aDecimal andCompare: aSymbol [

	^ aDecimal perform: aSymbol with: self asDecimal
]

{ #category : '*Decimal' }
Integer >> adaptToDecimal: aDecimal andSend: aSymbol [

	^ aDecimal perform: aSymbol with: self asDecimal
]

{ #category : '*Decimal' }
Integer >> asDecimal [
	"Answer the decimal number equal to me, with all my digits, whatever the precision of the context."

	^ Decimal coefficient: self exponent: 0
]

{ #category : '*Decimal' }
Integer >> asDecimalOperand [

	^ self asDecimal
]
