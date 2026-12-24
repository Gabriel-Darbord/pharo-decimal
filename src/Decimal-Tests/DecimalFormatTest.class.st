"
I test the formats of 32, 64 and 128 bits, in both encodings. The official test cases check the packed one in more detail, and DecimalLibrariesTest compares both with other libraries.
"
Class {
	#name : 'DecimalFormatTest',
	#superclass : 'TestCase',
	#category : 'Decimal-Tests-Numbers',
	#package : 'Decimal-Tests',
	#tag : 'Numbers'
}

{ #category : 'tests' }
DecimalFormatTest >> formats [

	^ #( 32 64 128 ) flatCollect: [ :width |
			  {
				  (DecimalFormat packed: width).
				  (DecimalFormat binary: width).
				  (DecimalFormat packed: width) littleEndian.
				  (DecimalFormat binary: width) littleEndian } ]
]

{ #category : 'tests' }
DecimalFormatTest >> testBytesOfMongoDB [
	"MongoDB writes the binary encoding with the last byte first."

	| format |
	format := (DecimalFormat binary: 128) littleEndian.
	self assert: (format encode: 1 asDecimal) hex equals: '01000000000000000000000000004030'.
	self assert: (format decode: (ByteArray readHexFrom: '01000000000000000000000000004030')) printString equals: '1'
]

{ #category : 'tests' }
DecimalFormatTest >> testEveryDecletIsRead [
	"1000 of the 1024 declets are the only one of their number."

	| format numbers |
	format := DecimalFormat packed: 32.
	numbers := (0 to: 1023) collect: [ :declet | (format decode: (16r22500000 + declet asByteArrayOfSize: 4)) truncated ].
	self assert: numbers asSet size equals: 1000.
	0 to: 999 do: [ :number |
			self assert: (format decode: (format encode: number asDecimal)) printString equals: number printString.
			self assert: (numbers includes: number) ]
]

{ #category : 'tests' }
DecimalFormatTest >> testEveryFormatReadsWhatItWrites [

	self formats do: [ :format |
			#( '0' '-0' '0.00' '1' '-7.50' '9999999' '1E+20' '9.999999E+96' '1E-101' 'Infinity' '-Infinity' 'NaN' '-NaN123' 'sNaN' 'sNaN999999' )
				do: [ :text | self assert: (format decode: (format encode: text asDecimal)) printString equals: text ] ]
]

{ #category : 'tests' }
DecimalFormatTest >> testIntegerWithTooManyDigitsIsZero [
	"IEEE 754 calls it not canonical. The exponent stays."

	| format |
	format := DecimalFormat binary: 32.
	self assert: (format decode: (ByteArray readHexFrom: '6CB8967F')) printString equals: '9999999'.
	self assert: (format decode: (ByteArray readHexFrom: '6CB89680')) printString equals: '0'
]

{ #category : 'tests' }
DecimalFormatTest >> testLastBytesOfMongoDB [
	"The largest number, whose digits are 34 nines."

	self
		assert: ((DecimalFormat binary: 128) littleEndian encode: '9.999999999999999999999999999999999E+6144' asDecimal) hex
		equals: 'ffffffff638e8d37c087adbe09edff5f'
]

{ #category : 'tests' }
DecimalFormatTest >> testLimitsOfTheFormats [

	self formats do: [ :format |
			| context largest smallest |
			context := format context.
			largest := Decimal infinity nextMinusIn: context.
			smallest := Decimal zero nextPlusIn: context.
			self assert: (format decode: (format encode: largest)) printString equals: largest printString.
			self assert: (format decode: (format encode: smallest)) printString equals: smallest printString ]
]

{ #category : 'tests' }
DecimalFormatTest >> testNumberThatDoesNotFitCanBeRefused [

	| context |
	context := DecimalContext new trap: #inexact.
	self should: [ (DecimalFormat packed: 32) encode: '1.23456789' asDecimal in: context ] raise: DecimalInexact.
	self should: [ (DecimalFormat packed: 32) encode: '1E+97' asDecimal ] raise: DecimalOverflow
]

{ #category : 'tests' }
DecimalFormatTest >> testNumberThatDoesNotFitIsRounded [

	| format context |
	format := DecimalFormat packed: 32.
	context := DecimalContext new rounding: #down.
	self assert: (format decode: (format encode: '1.23456789' asDecimal in: context)) printString equals: '1.234567'.
	self assert: context signals equals: #( #inexact #rounded )
]

{ #category : 'tests' }
DecimalFormatTest >> testNumberWithMoreZerosThanFit [
	"The exponent is lowered and the digits get zeros, which IEEE 754 calls to clamp."

	| format context |
	format := DecimalFormat binary: 32.
	context := DecimalContext new.
	self assert: (format decode: (format encode: '1E+96' asDecimal in: context)) printString equals: '1.000000E+96'.
	self assert: context signals equals: #( #clamped )
]

{ #category : 'tests' }
DecimalFormatTest >> testOtherSizesAreRefused [

	self
		should: [ DecimalFormat packed: 80 ]
		raise: Error
		whoseDescriptionIncludes: '32, 64 or 128 bits'
		description: 'A size'.
	self
		should: [ (DecimalFormat packed: 32) decode: #[ 1 2 3 4 5 ] ]
		raise: Error
		whoseDescriptionIncludes: 'has 4 bytes'
		description: 'Too many bytes'
]
