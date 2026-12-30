"
I test how decimal numbers are read from JSON and written to it. My subclasses do it with STON and with NeoJSON.

Two of my tests need files that `scripts/test_data.sh` makes, and are skipped without them:

- `DECIMAL_JSON_SUITE` names a copy of JSONTestSuite, by Nicolas Seriot, at https://github.com/nst/JSONTestSuite. On each of its files, a reader for decimal numbers must accept or refuse what the reader it extends does.
- `DECIMAL_RANDOM_JSON` names a directory with random documents and what Python reads in them, from `scripts/random_json.py`.

"
Class {
	#name : 'DecimalJSONTest',
	#superclass : 'DecimalCasesTest',
	#category : 'Decimal-Tests-JSON',
	#package : 'Decimal-Tests',
	#tag : 'JSON'
}

{ #category : 'testing' }
DecimalJSONTest class >> isAbstract [

	^ self == DecimalJSONTest
]

{ #category : 'private' }
DecimalJSONTest >> expectedOutcomeOn: aString named: aFileName [

	^ self outcomeOf: self readerClass superclass on: aString
]

{ #category : 'private' }
DecimalJSONTest >> isJudgedAsBefore: aFileReference [

	| text |
	text := self textOf: aFileReference.
	^ (self outcomeOf: self readerClass on: text) = (self expectedOutcomeOn: text named: aFileReference basename)
]

{ #category : 'private' }
DecimalJSONTest >> isRead: aLine [
	"Tell whether the reader gives what Python did. It must refuse a document with an exponent beyond its largest one."

	(aLine first = 'any range' and: [ self largestExponent < 999999999 ]) ifTrue: [ ^ self isRefused: aLine second ].
	^ (self typed: (self read: aLine second)) = aLine third
]

{ #category : 'private' }
DecimalJSONTest >> isRefused: aString [

	^ (self outcomeOf: self readerClass on: aString) = #refuses
]

{ #category : 'accessing' }
DecimalJSONTest >> largestExponent [
	"Answer the largest exponent that the reader accepts."

	^ self subclassResponsibility
]

{ #category : 'private' }
DecimalJSONTest >> outcomeOf: aReaderClass on: aString [

	^ [
		  (aReaderClass on: aString readStream) next.
		  #accepts ]
		  on: Error
		  do: [ :error | error return: #refuses ]
]

{ #category : 'private' }
DecimalJSONTest >> randomDirectory [
	"Answer nil when there are no random documents."

	^ OSEnvironment current at: 'DECIMAL_RANDOM_JSON' ifPresent: [ :path | path asFileReference ] ifAbsent: [ nil ]
]

{ #category : 'private' }
DecimalJSONTest >> randomLinesIn: aFileReference do: aBlock [
	"The reader of Pharo gets no number here, only texts."

	| index |
	index := 0.
	(aFileReference / 'documents.txt') contents linesDo: [ :line |
			index := index + 1.
			line isEmpty ifFalse: [ aBlock value: (STONJSON fromString: line) value: index ] ]
]

{ #category : 'private' }
DecimalJSONTest >> read: aString [
	"Answer the object that the reader for decimal numbers makes of aString."

	^ self readerClass fromString: aString
]

{ #category : 'accessing' }
DecimalJSONTest >> readerClass [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
DecimalJSONTest >> readerError [
	"Answer the class of the error for a text that the reader refuses."

	^ self subclassResponsibility
]

{ #category : 'tests' }
DecimalJSONTest >> testAcceptsWhatTheExtendedReaderDoes [

	| root files |
	root := OSEnvironment current at: 'DECIMAL_JSON_SUITE' ifAbsent: [ ^ self skip: 'DECIMAL_JSON_SUITE names no directory' ].
	root := root asFileReference.
	files := (root / 'test_parsing') files , (root / 'test_transform') files.
	self assert: files size > 300.
	self assertNoFailure: (files reject: [ :file | self isJudgedAsBefore: file ] thenCollect: [ :file | file basename ])
]

{ #category : 'tests' }
DecimalJSONTest >> testIntegersStayIntegers [

	#( '0' '7' '-120' '123456789012345678901234567890' ) do: [ :text |
			self deny: (self read: text) isDecimal.
			self assert: (self read: text) equals: text asInteger ].
	self assert: (self read: '-0') equals: 0
]

{ #category : 'tests' }
DecimalJSONTest >> testReadsAgainWhatItWrote [
	"A number without a point and an exponent is read as an integer."

	#( '19.990' '-0.00' '0E+5' '1E+3' '-1.234567890123456789012345678901234567890E-300' ) do: [ :text |
			| number |
			number := self read: (self write: text asDecimal).
			self assert: number equals: text asDecimal.
			self assert: number printString equals: text ].
	self assert: (self read: (self write: '120' asDecimal)) equals: 120
]

{ #category : 'tests' }
DecimalJSONTest >> testReadsAsFarAsTheLargestExponent [

	| limit |
	limit := self largestExponent.
	self assert: (self read: '1E' , limit printString) equals: (Decimal coefficient: 1 exponent: limit).
	self should: [ self read: '1E' , (limit + 1) printString ] raise: self readerError.
	self should: [ self read: '1E-' , (limit + 1) printString ] raise: self readerError
]

{ #category : 'tests' }
DecimalJSONTest >> testReadsEveryDigitWhateverThePrecision [

	| text |
	text := '{1}.{2}' format: {
			        (String new: 60 withAll: $4).
			        (String new: 5000 withAll: $7) }.
	(DecimalContext precision: 3) during: [ :context |
			self assert: (self read: text) printString equals: text.
			self assert: (self read: '-' , text) printString equals: '-' , text.
			self assertEmpty: context signals ]
]

{ #category : 'tests' }
DecimalJSONTest >> testReadsFromAStreamWithoutPosition [
	"The stream of an answer over HTTP cannot go back."

	| stream |
	stream := ZnCharacterReadStream on: '[1.20,-3e1,5]' utf8Encoded readStream.
	self assert: ((self readerClass on: stream) next collect: [ :each | each printString ]) equals: #( '1.20' '-3E+1' '5' )
]

{ #category : 'tests' }
DecimalJSONTest >> testReadsNumbersInsideADocument [

	| document |
	document := self read: ' { "price" : 19.90 , "count" : 3 ,
	"rates":[0.055,1E1 , -2.0]} '.
	self assert: (document at: 'price') printString equals: '19.90'.
	self assert: (document at: 'count') equals: 3.
	self assert: ((document at: 'rates') collect: [ :each | each printString ]) equals: #( '0.055' '1E+1' '-2.0' )
]

{ #category : 'tests' }
DecimalJSONTest >> testReadsNumbersWithAllTheirDigits [

	#( '19.990' '19.990' '0.1234567890123456789' '0.1234567890123456789' '-12.50' '-12.50' '0.00' '0.00' '1e3' '1E+3' '1E+3' '1E+3'
	   '1.20E-2' '0.0120' '-5e-1' '-0.5' '100.0e-1' '10.00' '0e5' '0E+5' '1E-300' '1E-300' ) pairsDo: [ :text :printed |
			| number |
			number := self read: text.
			self assert: number isDecimal.
			self assert: number printString equals: printed ]
]

{ #category : 'tests' }
DecimalJSONTest >> testReadsRandomDocumentsAsPython [

	| directory failures |
	directory := self randomDirectory ifNil: [ ^ self skip: 'DECIMAL_RANDOM_JSON names no directory' ].
	failures := OrderedCollection new.
	self
		randomLinesIn: directory
		do: [ :line :index | (line first = 'decimals' or: [ self isRead: line ]) ifFalse: [ failures add: line second ] ].
	self assertNoFailure: failures
]

{ #category : 'tests' }
DecimalJSONTest >> testReadsTheSignOfAZero [

	self assert: (self read: '-0.00') printString equals: '-0.00'.
	self assert: (self read: '-0E1') printString equals: '-0E+1'
]

{ #category : 'tests' }
DecimalJSONTest >> testRefusesToWriteWhatJSONDoesNotHave [

	#( 'NaN' '-NaN12' 'sNaN' 'Infinity' '-Infinity' ) do: [ :text |
			self
				should: [ self write: { text asDecimal } ]
				raise: self writerError
				whoseDescriptionIncludes: text
				description: 'The error names the number' ]
]

{ #category : 'tests' }
DecimalJSONTest >> testTheExtendedReaderIsNotChanged [

	self assert: (self readerClass superclass on: '19.990' readStream) next class equals: 19.99 class
]

{ #category : 'tests' }
DecimalJSONTest >> testWritesEveryDigitWhateverThePrecision [

	| text |
	text := '0.' , (String new: 5000 withAll: $7).
	(DecimalContext precision: 3) during: [ :context |
			self assert: (self write: text asDecimal) equals: text.
			self assertEmpty: context signals ]
]

{ #category : 'tests' }
DecimalJSONTest >> testWritesNumbersInsideADocument [

	self
		assert: (self write: {
					 '19.90' asDecimal.
					 3.
					 (Dictionary with: 'price' -> '2.50' asDecimal) })
		equals: '[19.90,3,{"price":2.50}]'
]

{ #category : 'tests' }
DecimalJSONTest >> testWritesNumbersWithAllTheirDigits [

	#( '19.990' '0.1234567890123456789' '-12.50' '0.00' '-0.00' '1E+3' '1.20E-9' '5' '-1.5E-999999999' ) do: [ :text |
		self assert: (self write: text asDecimal) equals: text ]
]

{ #category : 'tests' }
DecimalJSONTest >> testWritesOtherNumbersAsBefore [

	self assert: (self write: { 19.99. 3. 1.5s2 }) equals: '[19.99,3,1.5]'
]

{ #category : 'tests' }
DecimalJSONTest >> testWritesRandomDocuments [
	"Python reads the file afterwards, with `scripts/random_json.py check`."

	| directory file count |
	directory := self randomDirectory ifNil: [ ^ self skip: 'DECIMAL_RANDOM_JSON names no directory' ].
	file := directory / ('written-{1}.txt' format: { self class name }).
	file ensureDelete.
	count := 0.
	file writeStreamDo: [ :stream |
			self randomLinesIn: directory do: [ :line :index |
					self writtenTextOf: line do: [ :text |
							count := count + 1.
							stream
								nextPutAll: (STONJSON toString: {
												 index.
												 text });
								nextPut: Character lf ] ] ].
	self assert: count > 0
]

{ #category : 'private' }
DecimalJSONTest >> textOf: aFileReference [
	"Some files are not in UTF-8. Each of their bytes is then a character, so that the readers have something to refuse."

	| bytes |
	bytes := aFileReference binaryReadStreamDo: [ :stream | stream upToEnd ].
	^ [ bytes utf8Decoded ]
		  on: ZnCharacterEncodingError
		  do: [ :error | error return: bytes asString ]
]

{ #category : 'private' }
DecimalJSONTest >> typed: anObject [
	"Answer anObject with a text for each number and for each text, as the script in Python does."

	anObject isDictionary ifTrue: [ ^ anObject collect: [ :each | self typed: each ] ].
	anObject isString ifTrue: [ ^ 'S' , anObject ].
	anObject isArray ifTrue: [ ^ anObject collect: [ :each | self typed: each ] ].
	anObject isNumber ifFalse: [ ^ anObject ].
	^ (anObject isDecimal
		   ifTrue: [ 'D' ]
		   ifFalse: [ 'I' ]) , anObject printString
]

{ #category : 'private' }
DecimalJSONTest >> write: anObject [
	"Answer the text in JSON that the writer makes of anObject."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
DecimalJSONTest >> writerError [
	"Answer the class of the error for an object that JSON cannot hold."

	^ self subclassResponsibility
]

{ #category : 'private' }
DecimalJSONTest >> writtenTextOf: aLine do: aBlock [
	"Do nothing when the reader refuses the document, because of a large exponent."

	| object |
	object := aLine first = 'decimals'
		          ifTrue: [ aLine second collect: [ :each | each asDecimal ] ]
		          ifFalse: [
				          [ self read: aLine second ]
					          on: self readerError
					          do: [ ^ self ] ].
	aBlock value: (self write: object)
]
