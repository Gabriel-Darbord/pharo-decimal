"
I test how decimal numbers are read from a text and written to one, and what they keep: their digits, their exponent, the sign of a zero and the payload of a NaN.
"
Class {
	#name : 'DecimalTextTest',
	#superclass : 'TestCase',
	#category : 'Decimal-Tests-Numbers',
	#package : 'Decimal-Tests',
	#tag : 'Numbers'
}

{ #category : 'tests' }
DecimalTextTest >> testAccessors [

	| number |
	number := '-120.5' asDecimal.
	self assert: number coefficient equals: 1205.
	self assert: number exponent equals: -1.
	self assert: number adjustedExponent equals: 2.
	self assert: number isSigned.
	self assert: 'sNaN42' asDecimal payload equals: 42
]

{ #category : 'tests' }
DecimalTextTest >> testAnArrayOfNumbersIsNotShownAsLiteral [
	"The text 1.20 in an array would be a Float."

	self deny: { '1.20' asDecimal } isSelfEvaluating
]

{ #category : 'tests' }
DecimalTextTest >> testAnotherTextIsInvalid [

	#( '' ' ' '.' '-' '1 ' ' 1' '1.2.3' '1,5' '1E' '1E+' 'E5' '--1' 'infinit' 'nanx' 'sNaN-1' '1_000' '0x10' ) do: [ :text |
		self should: [ text asDecimal ] raise: DecimalInvalidOperation ]
]

{ #category : 'tests' }
DecimalTextTest >> testEngineeringText [
	"The examples of to-engineering-string in the specification."

	#( 123 1 '1.23E+3' 123 3 '123E+3' 123 -10 '12.3E-9' -123 -12 '-123E-12' 7 -7 '700E-9' 7 1 '70' 0 1 '0.00E+3' 0 2 '0.0E+3'
	   0 3 '0E+3' ) groupsOf: 3 atATimeDo: [ :coefficient :exponent :text |
		self assert: (Decimal coefficient: coefficient exponent: exponent) engineeringString equals: text ]
]

{ #category : 'tests' }
DecimalTextTest >> testIntegerAsDecimal [

	self assert: 120 asDecimal printString equals: '120'.
	self assert: -5 asDecimal printString equals: '-5'.
	self assert: (2 raisedTo: 200) asDecimal printString equals: (2 raisedTo: 200) printString
]

{ #category : 'tests' }
DecimalTextTest >> testInvalidTextGivesNaNWhenNotTrapped [

	| context |
	context := DecimalContext extendedDefault: 9.
	self assert: (Decimal fromString: 'twelve' in: context) printString equals: 'NaN'.
	self assert: context signals equals: #( #invalidOperation )
]

{ #category : 'tests' }
DecimalTextTest >> testKeepsEveryDigitWhateverThePrecision [

	| text |
	text := '1.' , (String new: 5000 withAll: $7).
	(DecimalContext precision: 3) during: [ self assert: text asDecimal printString equals: text ]
]

{ #category : 'tests' }
DecimalTextTest >> testKindsOfNumber [

	self assert: Decimal one isFinite.
	self assert: Decimal negativeZero isZero.
	self assert: Decimal negativeZero isSigned.
	self assert: Decimal infinity isInfinite.
	self assert: Decimal negativeInfinity isSigned.
	self assert: Decimal nan isQuietNaN.
	self assert: Decimal signalingNaN isSignalingNaN.
	self assert: Decimal signalingNaN isNaN.
	self deny: Decimal nan isFinite.
	self deny: Decimal zero isNaN
]

{ #category : 'tests' }
DecimalTextTest >> testPrintsInBaseTenOnly [

	self assert: ('1.5' asDecimal printString: 10) equals: '1.5'.
	self
		should: [ '1.5' asDecimal printString: 16 ]
		raise: Error
		whoseDescriptionIncludes: 'base 10'
		description: 'a text in base 16'
]

{ #category : 'tests' }
DecimalTextTest >> testReadFromAStreamLeavesTheRest [

	#( '12.50 EUR' '12.50' ' EUR' '3Euro' '3' 'Euro' '1E+x' '1' 'E+x' 'infinitude' 'Infinity' 'initude' '1.2.3' '1.2' '.3' )
		groupsOf: 3
		atATimeDo: [ :text :printed :rest |
				| stream |
				stream := text readStream.
				self assert: (Decimal readFrom: stream) printString equals: printed.
				self assert: stream upToEnd equals: rest ]
]

{ #category : 'tests' }
DecimalTextTest >> testReadFromAnswersTheBlockWhenNoNumberBegins [

	| stream |
	stream := '-abc' readStream.
	self assert: (Decimal readFrom: stream ifFail: [ #none ]) equals: #none.
	self assert: stream upToEnd equals: '-abc'
]

{ #category : 'tests' }
DecimalTextTest >> testReadingWithAContextRefusesALongPayload [

	self assert: ('NaN123' asDecimalIn: (DecimalContext extendedDefault: 3)) printString equals: 'NaN123'.
	self assert: ('NaN1234' asDecimalIn: (DecimalContext extendedDefault: 3)) printString equals: 'NaN'
]

{ #category : 'tests' }
DecimalTextTest >> testReadingWithAContextRounds [

	| context |
	context := DecimalContext precision: 3.
	self assert: ('1.23456' asDecimalIn: context) printString equals: '1.23'.
	self assert: context signals equals: #( #inexact #rounded )
]

{ #category : 'tests' }
DecimalTextTest >> testReadsEveryFormOfNumber [

	#( '12' '12' '-12.50' '-12.50' '+0.5' '0.5' '.5' '0.5' '5.' '5' '1e3' '1E+3' '1E+3' '1E+3' '1.5E-3' '0.0015' '0E+2' '0E+2' '-0'
	   '-0' '007.10' '7.10' ) pairsDo: [ :text :printed | self assert: text asDecimal printString equals: printed ]
]

{ #category : 'tests' }
DecimalTextTest >> testReadsSpecialValues [

	#( 'inf' 'Infinity' '-INFINITY' '-Infinity' 'nan' 'NaN' 'NaN0' 'NaN' '-nan12' '-NaN12' 'sNaN' 'sNaN' 'SNAN007' 'sNaN7' )
		pairsDo: [ :text :printed | self assert: text asDecimal printString equals: printed ]
]

{ #category : 'tests' }
DecimalTextTest >> testScientificText [
	"The examples of to-scientific-string in the specification."

	#( false 123 0 '123' true 123 0 '-123' false 123 1 '1.23E+3' false 123 3 '1.23E+5' false 123 -1 '12.3' false 123 -5 '0.00123'
	   false 123 -10 '1.23E-8' true 123 -12 '-1.23E-10' false 0 0 '0' false 0 -2 '0.00' false 0 2 '0E+2' true 0 0 '-0' false 5 -6 '0.000005'
	   false 50 -7 '0.0000050' false 5 -7 '5E-7' ) groupsOf: 4 atATimeDo: [ :negative :coefficient :exponent :text |
		self assert: (DecimalFinite negative: negative coefficient: coefficient exponent: exponent) scientificString equals: text ]
]

{ #category : 'tests' }
DecimalTextTest >> testStoredTextGivesTheNumberAgain [

	#( '1.20' '-0.00' '1E+999999999' 'NaN5' 'sNaN' '-Infinity' ) do: [ :text |
		self assert: (self class compiler evaluate: text asDecimal storeString) printString equals: text ]
]
