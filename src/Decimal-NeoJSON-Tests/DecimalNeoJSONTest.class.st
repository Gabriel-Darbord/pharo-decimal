"
I test decimal numbers with NeoJSON: `NeoJSONWriter` and `DecimalNeoJSONReader`.
"
Class {
	#name : 'DecimalNeoJSONTest',
	#superclass : 'DecimalJSONTest',
	#category : 'Decimal-NeoJSON-Tests',
	#package : 'Decimal-NeoJSON-Tests'
}

{ #category : 'accessing' }
DecimalNeoJSONTest >> largestExponent [

	^ Float emax
]

{ #category : 'accessing' }
DecimalNeoJSONTest >> readerClass [

	^ DecimalNeoJSONReader
]

{ #category : 'accessing' }
DecimalNeoJSONTest >> readerError [

	^ NeoJSONParseError
]

{ #category : 'tests' }
DecimalNeoJSONTest >> testReadsWithAMapping [

	| reader point |
	reader := self readerClass on: '{"x":1.20,"y":7}' readStream.
	reader mapInstVarsFor: Point.
	point := reader nextAs: Point.
	self assert: point x printString equals: '1.20'.
	self assert: point y equals: 7
]

{ #category : 'tests' }
DecimalNeoJSONTest >> testRefusesAHugeExponent [
	"NeoJSONReader does so too."

	#( '1E999999999' '1E-999999999' ) do: [ :text |
			self should: [ self readerClass superclass fromString: text ] raise: NeoJSONParseError.
			self should: [ self read: text ] raise: NeoJSONParseError ]
]

{ #category : 'tests' }
DecimalNeoJSONTest >> testWritesAllDigitsWhenFloatsAreRounded [

	| text |
	text := String streamContents: [ :stream |
			        (NeoJSONWriter on: stream)
				        floatPrinter: (NeoJSONFloatPrinter new precision: 3);
				        nextPut: {
						        '0.123456' asDecimal.
						        0.123456 } ].
	self assert: text equals: '[0.123456,0.123]'
]

{ #category : 'private' }
DecimalNeoJSONTest >> write: anObject [

	^ NeoJSONWriter toString: anObject
]

{ #category : 'accessing' }
DecimalNeoJSONTest >> writerError [

	^ Error
]
