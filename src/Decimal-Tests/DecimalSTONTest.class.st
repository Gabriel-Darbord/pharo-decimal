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
