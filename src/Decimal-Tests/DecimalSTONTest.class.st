"
I test decimal numbers with the classes of Pharo for STON and JSON: `STON`, `STONJSON` and `DecimalSTONReader`.
"
Class {
	#name : 'DecimalSTONTest',
	#superclass : 'DecimalJSONTest',
	#category : 'Decimal-Tests-JSON',
	#package : 'Decimal-Tests',
	#tag : 'JSON'
}

{ #category : 'private' }
DecimalSTONTest >> expectedOutcomeOn: aString named: aFileName [
	"STONReader computes the power of ten itself. In two files it is so large that no answer comes: 1E-10000000, which it would accept after a very long time, and an exponent of 150 digits, which no memory can hold."

	aFileName = 'i_number_real_underflow.json' ifTrue: [ ^ #accepts ].
	aFileName = 'i_number_huge_exp.json' ifTrue: [ ^ #refuses ].
	^ super expectedOutcomeOn: aString named: aFileName
]

{ #category : 'accessing' }
DecimalSTONTest >> largestExponent [

	^ 999999999999999999
]

{ #category : 'accessing' }
DecimalSTONTest >> readerClass [

	^ DecimalSTONReader
]

{ #category : 'accessing' }
DecimalSTONTest >> readerError [

	^ STONReaderError
]

{ #category : 'tests' }
DecimalSTONTest >> testReadsAFloatOfSTONAsBefore [
	"A decimal number was saved as a float before STON had a form for it."

	self assert: (STON fromString: '19.99') equals: 19.99
]

{ #category : 'tests' }
DecimalSTONTest >> testReadsAHugeExponentWithoutItsZeros [

	#( '1E999999999' '1E+999999999' '-1.5E-999999999' '-1.5E-999999999' ) pairsDo: [ :text :printed |
		self assert: (self read: text) printString equals: printed ]
]

{ #category : 'tests' }
DecimalSTONTest >> testReadsFractionsAndScaledDecimalsOfSTON [

	self assert: (self read: '[1/3,-1/3,5/2s2,-5/2s2]') equals: {
			(1 / 3).
			(-1 / 3).
			2.5s2.
			-2.5s2 }.
	self assert: (self read: '5/2s3') class equals: ScaledDecimal
]

{ #category : 'tests' }
DecimalSTONTest >> testRefusesInSTONWhatIsNoDecimal [

	#( 'Decimal[1.5]' 'Decimal[]' 'Decimal[''1.5 EUR'']' 'Decimal['''']' 'Decimal{"a":1}' 'Decimal' ) do: [ :text |
		self should: [ STON fromString: text ] raise: STONReaderError ]
]

{ #category : 'tests' }
DecimalSTONTest >> testSavesInSTON [

	self assert: (STON toString: '19.990' asDecimal) equals: 'Decimal[''19.990'']'.
	#( '19.990' '0.1234567890123456789' '5' '-0.00' '0E+5' '1E+999999999' '1.20E-12' 'Infinity' '-Infinity' 'NaN' '-NaN12' 'sNaN3' )
		do: [ :text |
				| number |
				number := STON fromString: (STON toString: text asDecimal).
				self assert: number isDecimal.
				self assert: number printString equals: text.
				self assert: (number compareTotal: text asDecimal) equals: 0 ]
]

{ #category : 'tests' }
DecimalSTONTest >> testSavesInSTONEveryDigitWhateverThePrecision [

	| text |
	text := '0.' , (String new: 5000 withAll: $7).
	(DecimalContext precision: 3) during: [ :context |
			self assert: (STON fromString: (STON toString: text asDecimal)) printString equals: text.
			self assertEmpty: context signals ]
]

{ #category : 'tests' }
DecimalSTONTest >> testSavesInSTONWithOtherObjects [

	| price objects copy |
	price := '2.50' asDecimal.
	objects := {
		           price.
		           (Dictionary with: price -> '1.0' asDecimal).
		           (price @ 3).
		           price }.
	{
		(STON toString: objects).
		(STON toStringPretty: objects) } do: [ :text |
			copy := STON fromString: text.
			self assert: copy equals: objects.
			self assert: (copy second at: price) printString equals: '1.0'.
			self assert: copy first printString equals: '2.50'.
			self assert: copy last identicalTo: copy first ]
]

{ #category : 'private' }
DecimalSTONTest >> write: anObject [

	^ STONJSON toString: anObject
]

{ #category : 'accessing' }
DecimalSTONTest >> writerError [

	^ STONWriterError
]
