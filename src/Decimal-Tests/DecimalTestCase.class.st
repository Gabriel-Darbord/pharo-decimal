"
I am one case of a file in the format of the official test cases, such as

	addx001 add 1 1 -> 2
	divx270 divide 1 0 -> Infinity Division_by_zero

I run its operation in the context that the file gives, and compare the text of the result and the signals with the expected ones. `failure` answers nil when both are right, else a text that says what is wrong.

An operand is read with all its digits, but for the operations that test the reading itself. An operand such as 64#1.5 is first rounded to a format of IEEE 754, and one such as #A2300001 is the bytes of such a format.
"
Class {
	#name : 'DecimalTestCase',
	#superclass : 'Object',
	#instVars : [
		'identifier',
		'operation',
		'operands',
		'expected',
		'signals',
		'context'
	],
	#classVars : [
		'Conditions',
		'Operations'
	],
	#category : 'Decimal-Tests-Files',
	#package : 'Decimal-Tests',
	#tag : 'Files'
}

{ #category : 'class initialization' }
DecimalTestCase class >> initialize [
	"The operations that take operands and a context, by the name they have in the files. The others have a method of their own."

	Operations := Dictionary new.
	#( abs absIn: add add:in: and logicalAnd:in: compare compare:in: comparesig compareSignal:in: divide divide:in: divideint
	   divideInteger:in: exp expIn: fma fusedMultiply:add:in: invert logicalInvertIn: ln lnIn: log10 log10In: logb logbIn: max max:in:
	   maxmag maxMagnitude:in: min min:in: minmag minMagnitude:in: minus minusIn: multiply multiply:in: nextminus nextMinusIn:
	   nextplus nextPlusIn: nexttoward nextToward:in: or logicalOr:in: plus plusIn: power power:in: quantize quantize:in:
	   reduce reduceIn: remainder remainder:in: remaindernear remainderNear:in: rotate rotate:in: scaleb scaleB:in: shift shift:in:
	   squareroot squareRootIn: subtract subtract:in: tointegral roundToIntegralValueIn: tointegralx roundToIntegralExactIn:
	   xor logicalXor:in: ) pairsDo: [ :name :selector | Operations at: name asString put: selector ].
	"The files tell apart several causes that the specification puts together as one signal."
	Conditions := Dictionary new.
	#( clamped clamped rounded rounded inexact inexact subnormal subnormal underflow underflow overflow overflow division_by_zero
	   divisionByZero invalid_operation invalidOperation conversion_syntax invalidOperation division_impossible invalidOperation
	   division_undefined invalidOperation insufficient_storage invalidOperation invalid_context invalidOperation ) pairsDo: [
		:name
		:signal | Conditions at: name asString put: signal ]
]

{ #category : 'accessing' }
DecimalTestCase class >> signalNamed: aString [

	^ Conditions at: aString
]

{ #category : 'instance creation' }
DecimalTestCase class >> tokens: aCollection context: aDecimalContext [

	| arrow |
	arrow := aCollection indexOf: '->'.
	^ self new
		  setIdentifier: aCollection first asLowercase
		  operation: aCollection second asLowercase
		  operands: (aCollection copyFrom: 3 to: arrow - 1)
		  expected: (aCollection at: arrow + 1)
		  signals: ((aCollection allButFirst: arrow + 1) collect: [ :each | self signalNamed: each asLowercase ] as: Set)
		  context: aDecimalContext
]

{ #category : 'private' }
DecimalTestCase >> contextNamed: aString [

	^ DecimalContext perform: ('decimal' , aString) asSymbol
]

{ #category : 'private' }
DecimalTestCase >> expectedText [
	"The same number can be written in several ways, so all but the texts that are the result are read and written again."

	(expected beginsWith: '#') ifTrue: [ ^ expected asLowercase ].
	^ (#( 'tosci' 'toeng' 'class' ) includes: operation)
		  ifTrue: [ expected ]
		  ifFalse: [ (self numberFrom: expected) printString ]
]

{ #category : 'running' }
DecimalTestCase >> failure [
	"Answer nil when the result and its signals are the expected ones, or else a text that says what is wrong."

	| result given |
	result := [ self result ]
		          on: Error
		          do: [ :error | error return: error description ].
	given := context signals asSet.
	^ (result = self expectedText and: [ given = signals ]) ifFalse: [
			  '{1} {2} {3}: {4} {5} instead of {6} {7}' format: {
					  identifier.
					  operation.
					  (' ' join: operands).
					  result.
					  (' ' join: given sorted).
					  self expectedText.
					  (' ' join: signals sorted) } ]
]

{ #category : 'private' }
DecimalTestCase >> formatOf: aString [
	"Answer the format of some bytes that are written after a #."

	^ DecimalFormat packed: aString size - 1 * 4
]

{ #category : 'testing' }
DecimalTestCase >> hasNullOperand [
	"The operand # stands for a null reference, which a caller in C or Java can give."

	^ operands includes: '#'
]

{ #category : 'accessing' }
DecimalTestCase >> identifier [

	^ identifier
]

{ #category : 'private' }
DecimalTestCase >> numberFrom: aString [

	aString isEmpty ifTrue: [ ^ aString asDecimal ].
	aString first = $# ifTrue: [ ^ (self formatOf: aString) decode: (ByteArray readHexFrom: aString allButFirst) ].
	(aString includes: $#) ifFalse: [ ^ aString asDecimal ].
	^ (aString copyAfter: $#) asDecimalIn: (self contextNamed: (aString copyUpTo: $#))
]

{ #category : 'accessing' }
DecimalTestCase >> operation [

	^ operation
]

{ #category : 'private' }
DecimalTestCase >> rescaled: numbers [
	"Rescale is the older form of quantize, where the second operand is the exponent itself."

	| exponent |
	exponent := numbers second.
	(numbers anySatisfy: [ :each | each isNaN ]) ifTrue: [ ^ numbers first quantize: exponent in: context ].
	(exponent isInfinite and: [ numbers first isInfinite ]) ifTrue: [ ^ numbers first ].
	(exponent isFinite and: [ (exponent roundToIntegralValueIn: context) = exponent ]) ifFalse: [
		^ context invalid: 'Not an exponent' ].
	^ numbers first quantize: (Decimal coefficient: 1 exponent: exponent truncated) in: context
]

{ #category : 'private' }
DecimalTestCase >> result [
	"Answer the text of the result."

	| numbers |
	operation = 'tosci' ifTrue: [ ^ (operands first asDecimalIn: context) scientificString ].
	operation = 'toeng' ifTrue: [ ^ (operands first asDecimalIn: context) engineeringString ].
	numbers := operands collect: [ :each | self numberFrom: each ].
	operation = 'class' ifTrue: [ ^ numbers first numberClassIn: context ].
	^ self textInFormatOfExpected: (self resultFor: numbers)
]

{ #category : 'private' }
DecimalTestCase >> resultFor: numbers [

	^ (Operations
		   at: operation
		   ifPresent: [ :selector | numbers first perform: selector withArguments: (numbers allButFirst copyWith: context) asArray ])
		  ifNil: [ self resultWithoutContext: numbers ]
]

{ #category : 'private' }
DecimalTestCase >> resultWithoutContext: numbers [

	operation = 'apply' ifTrue: [ ^ numbers first asDecimalIn: context ].
	operation = 'samequantum' ifTrue: [ ^ (numbers first sameQuantum: numbers second) asBit ].
	operation = 'comparetotal' ifTrue: [ ^ numbers first compareTotal: numbers second ].
	operation = 'comparetotmag' ifTrue: [ ^ numbers first compareTotalMagnitude: numbers second ].
	operation = 'copyabs' ifTrue: [ ^ numbers first copyAbs ].
	operation = 'copynegate' ifTrue: [ ^ numbers first copyNegate ].
	operation = 'copysign' ifTrue: [ ^ numbers first copySign: numbers second ].
	operation = 'trim' ifTrue: [ ^ numbers first trimmed ].
	(operation = 'copy' or: [ operation = 'canonical' ]) ifTrue: [ ^ numbers first ].
	operation = 'rescale' ifTrue: [ ^ self rescaled: numbers ].
	^ self error: 'Unknown operation'
]

{ #category : 'initialization' }
DecimalTestCase >> setIdentifier: aString operation: aName operands: aCollection expected: aText signals: aSet context: aDecimalContext [

	identifier := aString.
	operation := aName.
	operands := aCollection.
	expected := aText.
	signals := aSet.
	context := aDecimalContext
]

{ #category : 'private' }
DecimalTestCase >> textInFormatOfExpected: aDecimal [
	"When the expected result is in a format of IEEE 754, the result is rounded to it, and that can give more signals. Sixteen digits after a # are the bytes of a format, and 64# before a number is only the name of it."

	expected isEmpty ifTrue: [ ^ aDecimal printString ].
	expected first = $# ifTrue: [ ^ '#' , ((self formatOf: expected) encode: aDecimal in: context) hex ].
	(expected includes: $#) ifFalse: [ ^ aDecimal printString ].
	^ (aDecimal fitting: (self contextNamed: (expected copyUpTo: $#)) in: context) printString
]
