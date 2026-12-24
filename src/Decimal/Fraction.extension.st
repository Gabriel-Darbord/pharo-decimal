Extension { #name : 'Fraction' }

{ #category : '*Decimal' }
Fraction >> adaptToDecimal: aDecimal andCompare: aSymbol [

	^ aDecimal isNaN
		  ifTrue: [ aDecimal perform: aSymbol with: Decimal one ]
		  ifFalse: [ (aDecimal orderFromFraction: self) perform: aSymbol with: 0 ]
]

{ #category : '*Decimal' }
Fraction >> adaptToDecimal: aDecimal andSend: aSymbol [
	"The exact result is rounded once. For an operation without its own rule, I become a decimal number first."

	| context |
	denominator = 1 ifTrue: [ ^ aDecimal perform: aSymbol with: numerator ].
	context := DecimalContext current.
	aSymbol = #+ ifTrue: [ ^ aDecimal addFraction: self in: context ].
	aSymbol = #- ifTrue: [ ^ aDecimal addFraction: self negated in: context ].
	aSymbol = #* ifTrue: [ ^ aDecimal multiply: numerator by: denominator in: context ].
	aSymbol = #/ ifTrue: [ ^ aDecimal multiply: denominator * numerator sign by: numerator abs in: context ].
	^ aDecimal perform: aSymbol with: self asDecimal
]

{ #category : '*Decimal' }
Fraction >> asDecimal [
	"Answer the decimal number nearest to me, rounded as the context of the process asks: (1/3) asDecimal. The context gets the signals."

	^ self asDecimalIn: DecimalContext current
]

{ #category : '*Decimal' }
Fraction >> asDecimalIn: aDecimalContext [

	^ numerator asDecimal divide: denominator in: aDecimalContext
]
