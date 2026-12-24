"
I test decimal numbers together with the integers, fractions, floats and scaled decimals of Pharo, and the messages that all numbers of Pharo understand.

The tests with random numbers compare with the exact fractions. Their seed is fixed, so a failure comes back.
"
Class {
	#name : 'DecimalOtherNumbersTest',
	#superclass : 'TestCase',
	#instVars : [
		'random'
	],
	#category : 'Decimal-Tests-Numbers',
	#package : 'Decimal-Tests',
	#tag : 'Numbers'
}

{ #category : 'tests' }
DecimalOtherNumbersTest >> defaultTimeLimit [

	^ 5 minutes
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> randomDecimal [

	^ Decimal coefficient: self randomInteger exponent: ((self upTo: 10) = 1
			   ifTrue: [ (self upTo: 100) - 50 ]
			   ifFalse: [ 1 - (self upTo: 4) ])
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> randomFraction [

	^ self randomInteger / (#( 2 4 5 8 10 100 3 7 ) at: (self upTo: 8))
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> randomInteger [
	"Small numbers come often, so that many of them are equal."

	| size |
	size := #( 10 100 100000 1000000000000 100000000000000000000000000000000000000000 ) at: (self upTo: 5).
	^ (self upTo: size) - (size // 2)
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> randomNear: aNumber [
	"Answer a number of any kind with the same value, or a little more or less."

	| value kind |
	value := aNumber asFraction + (#( 0 0 0 1 -1 ) at: (self upTo: 5)).
	kind := self upTo: 3.
	(kind = 1 and: [ (10 raisedTo: 60) \\ value denominator = 0 ]) ifFalse: [ ^ value ].
	^ Decimal coefficient: value * (10 raisedTo: 60) exponent: -60
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> randomNumber [

	| kind |
	kind := self upTo: 4.
	kind = 1 ifTrue: [ ^ self randomInteger ].
	kind = 2 ifTrue: [ ^ self randomFraction ].
	^ self randomDecimal
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> setUp [

	super setUp.
	random := Random seed: 65
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testCollectionsAndIntervals [

	self assert: (1 asDecimal to: 2 by: '0.25' asDecimal) asArray last equals: 2.
	self assert: ((1 to: 3) sum: [ :each | each asDecimal / 8 ]) equals: '0.75' asDecimal.
	self assert: '1.5' asDecimal + (1 @ 2) equals: '2.5' asDecimal @ '3.5' asDecimal.
	self assert: #( 1 2 ) * '1.5' asDecimal equals: {
			'1.5' asDecimal.
			3 asDecimal }.
	self
		assert: {
				2.
				'1.5' asDecimal.
				(1 / 3) } sorted
		equals: {
				(1 / 3).
				'1.5' asDecimal.
				2 }
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testDivisionByZeroWithAnotherNumberOnTheLeft [
	"A SmallInteger looks for the zero itself and never asks the context. The other numbers ask the decimal number, at least for a division."

	| zero large |
	zero := 0 asDecimal.
	large := 2 raisedTo: 70.
	(DecimalContext extendedDefault: 9) during: [ :context |
			#( #/ #'//' #'\\' #quo: #rem: ) do: [ :selector | self should: [ 1 perform: selector with: zero ] raise: ZeroDivide ].
			self assertEmpty: context signals.
			{
				large.
				(1 / 2).
				1.5s2.
				(large asScaledDecimal: 2) } do: [ :number | self assert: number / zero equals: Decimal infinity ].
			self assert: large negated / zero equals: Decimal negativeInfinity.
			self assert: (large quo: zero) equals: Decimal infinity.
			self assert: (large rem: zero) isNaN.
			{
				1.
				large.
				(1 / 2).
				1.5s2 } do: [ :number |
					self assert: number asDecimal / zero equals: Decimal infinity.
					self assert: number asDecimal // zero equals: Decimal infinity.
					self assert: (number asDecimal quo: zero) equals: Decimal infinity.
					self assert: (number asDecimal \\ zero) isNaN.
					self assert: (number asDecimal rem: zero) isNaN ] ].
	self should: [ large / zero ] raise: DecimalDivisionByZero.
	self should: [ 1 / 2 / zero ] raise: DecimalDivisionByZero
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testFloats [

	self deny: '0.1' asDecimal equals: 0.1.
	self assert: '0.1' asDecimal < 0.1.
	self assert: 0.1 > '0.1' asDecimal.
	self assert: '0.5' asDecimal equals: 0.5.
	self assert: 0.1 asDecimal printString equals: '0.1000000000000000055511151231257827021181583404541015625'.
	self assert: -0.0 asDecimal printString equals: '-0'.
	self assert: Float infinity equals: Decimal infinity.
	self deny: Float nan equals: Decimal nan.
	self assert: '1E+400' asDecimal asFloat equals: Float infinity.
	self assert: '-1E-999999999' asDecimal asFloat equals: 0.0.
	self assert: '1E+999999999' asDecimal > Float fmax
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testFloatsAreRefusedInArithmetic [

	#( #+ #- #* #/ #'//' #'\\' #raisedTo: ) do: [ :selector |
			self
				should: [ '0.1' asDecimal perform: selector with: 0.1 ]
				raise: Error
				whoseDescriptionIncludes: 'asDecimal'
				description: selector ].
	#( #+ #- #* #/ ) do: [ :selector |
			self
				should: [ 0.1 perform: selector with: '0.1' asDecimal ]
				raise: Error
				whoseDescriptionIncludes: 'asDecimal'
				description: selector ]
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testFractions [

	self assert: (1 / 3) asDecimal printString equals: '0.3333333333333333333333333333333333'.
	self assert: ('1.5' asDecimal + (1 / 2)) printString equals: '2.0'.
	self assert: (1 / 4 + '1.5' asDecimal) printString equals: '1.75'.
	self deny: 1 / 3 equals: '0.3333333333333333333333333333333333' asDecimal.
	self assert: 1 / 4 equals: '0.250' asDecimal.
	self assert: '-1.25' asDecimal asFraction equals: -5 / 4
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testFractionsWithLargeExponents [

	self assert: ('1E+999999999' asDecimal + (1 / 3)) printString equals: '1.000000000000000000000000000000000E+999999999'.
	self assert: ('1E-999999999' asDecimal + (1 / 3)) printString equals: '0.3333333333333333333333333333333333'.
	self assert: ('0E-999999999' asDecimal + (1 / 4)) printString equals: '0.2500000000000000000000000000000000'.
	self assert: '1E+999999999' asDecimal > (1 / 3).
	self assert: '1E-999999999' asDecimal < (1 / 3).
	(DecimalContext precision: 3 rounding: #up) during: [
			self assert: ('1E-999999999' asDecimal + (1 / 4)) printString equals: '0.251'.
			self assert: ('-1E-999999999' asDecimal + (1 / 4)) printString equals: '0.250' ]
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testIntegerAnswersLoseNoDigit [

	self assert: '1E+50' asDecimal // 7 equals: (10 raisedTo: 50) // 7.
	self assert: '1E+50' asDecimal \\ 7 equals: (10 raisedTo: 50) \\ 7.
	self assert: '1E+50' asDecimal truncated equals: (10 raisedTo: 50).
	self assert: '1E+999999999' asDecimal // '3E+999999998' asDecimal equals: 3.
	self assert: '-1E-999999999' asDecimal floor equals: -1.
	self assert: '-1E-999999999' asDecimal // Decimal infinity equals: -1.
	self
		should: [ '1E+999999999' asDecimal // 3 ]
		raise: Error
		whoseDescriptionIncludes: 'too many digits'
		description: 'Too large'.
	self
		should: [ '1E+999999999' asDecimal truncated ]
		raise: Error
		whoseDescriptionIncludes: 'too many digits'
		description: 'Too large'.
	self
		should: [ Decimal infinity rounded ]
		raise: Error
		whoseDescriptionIncludes: 'no integer part'
		description: 'Infinity'.
	self should: [ 1 asDecimal // 0 ] raise: DecimalDivisionByZero
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testIntegers [

	self assert: (1 + '0.10' asDecimal) printString equals: '1.10'.
	self assert: (1 / 3 asDecimal) printString equals: '0.3333333333333333333333333333333333'.
	self assert: 7 // '1.5' asDecimal equals: 4.
	self assert: 7 \\ '1.5' asDecimal equals: 1.
	self assert: (1 max: '1.5' asDecimal) printString equals: '1.5'.
	self
		assert: (Set withAll: {
					 1.
					 '1.0' asDecimal.
					 1.0.
					 1.00s2 }) size
		equals: 1
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testMaximumAndPrecision [
	"The operation of the specification rounds. Pharo's own one, for the other numbers, does not."

	| number |
	number := '1.23456' asDecimal.
	(DecimalContext precision: 3) during: [
			self assert: (number max: '1.1' asDecimal) printString equals: '1.23'.
			self assert: (number max: 1) printString equals: '1.23'.
			self assert: (number min: 2) printString equals: '1.23'.
			self assert: (number max: 1 / 2) identicalTo: number.
			self assert: (number min: 2.00s2) identicalTo: number.
			self assert: (1 max: number) identicalTo: number.
			self assert: (2 min: number) identicalTo: number ]
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testParity [

	self assert: '7.0' asDecimal odd.
	self assert: '1E+999999999' asDecimal even.
	self deny: '1.5' asDecimal odd.
	self deny: '1.5' asDecimal even.
	self assert: '64' asDecimal isPowerOfTwo.
	self deny: '1E+999999999' asDecimal isPowerOfTwo
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testPrintShowingDecimalPlaces [

	self assert: ('1234.5' asDecimal printShowingDecimalPlaces: 2) equals: '1234.50'.
	self assert: ('-0.985' asDecimal printShowingDecimalPlaces: 2) equals: '-0.99'.
	self assert: ('-0.001' asDecimal printShowingDecimalPlaces: 2) equals: '0.00'.
	self assert: ('1E+3' asDecimal printShowingDecimalPlaces: 0) equals: '1000'.
	self assert: ('1E-10' asDecimal printShowingDecimalPlaces: 12) equals: '0.000000000100'
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testRandomArithmeticWithFractions [
	"The result is the exact one, rounded once."

	#( #halfEven #up #down #floor #ceiling #halfUp #halfDown #zeroFiveUp ) do: [ :rounding |
			(DecimalContext precision: 5 rounding: rounding) during: [
					2000 timesRepeat: [
							| decimal fraction exact |
							decimal := self randomDecimal.
							fraction := self randomFraction.
							exact := decimal asFraction.
							self assert: decimal + fraction equals: (exact + fraction) asDecimal plus.
							self assert: fraction + decimal equals: (exact + fraction) asDecimal plus.
							self assert: decimal - fraction equals: (exact - fraction) asDecimal plus.
							self assert: fraction - decimal equals: (fraction - exact) asDecimal plus.
							self assert: decimal * fraction equals: (exact * fraction) asDecimal plus.
							self assert: fraction * decimal equals: (exact * fraction) asDecimal plus.
							fraction = 0 ifFalse: [ self assert: decimal / fraction equals: (exact / fraction) asDecimal plus ].
							exact = 0 ifFalse: [ self assert: fraction / decimal equals: (fraction / exact) asDecimal plus ] ] ] ]
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testRandomFloats [
	"A Float and the decimal number made from it are equal, and that number gives the same Float."

	1000 timesRepeat: [
			| float decimal |
			float := random next - 0.5 * (2.0 raisedTo: (self upTo: 200) - 100).
			decimal := float asDecimal.
			self assert: decimal equals: float.
			self assert: float equals: decimal.
			self assert: decimal hash equals: float hash.
			self assert: decimal asFloat equals: float.
			self assert: float printString asDecimal asFloat equals: float ]
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testRandomPairs [
	"The exact fractions tell whether two numbers are equal, and which one is less."

	| equal |
	equal := 0.
	100000 timesRepeat: [
			| one other exactOne exactOther |
			one := self randomNumber.
			other := (self upTo: 4) = 1
				         ifTrue: [ self randomNear: one ]
				         ifFalse: [ self randomNumber ].
			exactOne := one asFraction.
			exactOther := other asFraction.
			self assert: one = other equals: exactOne = exactOther.
			self assert: one < other equals: exactOne < exactOther.
			self assert: one >= other equals: exactOne >= exactOther.
			one = other ifTrue: [
					equal := equal + 1.
					self assert: one hash equals: other hash ] ].
	self assert: equal > 5000
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testRandomQuotients [

	5000 timesRepeat: [
			| decimal other exact divisor |
			decimal := self randomDecimal.
			other := self randomNumber.
			exact := decimal asFraction.
			divisor := other asFraction.
			self assert: decimal truncated equals: exact truncated.
			self assert: decimal rounded equals: exact rounded.
			self assert: decimal floor equals: exact floor.
			self assert: decimal ceiling equals: exact ceiling.
			divisor = 0 ifFalse: [
					self assert: decimal // other equals: exact // divisor.
					self assert: (decimal quo: other) equals: (exact quo: divisor).
					self assert: decimal \\ other equals: (exact \\ divisor) asDecimal plus.
					self assert: (decimal rem: other) equals: (exact rem: divisor) asDecimal plus.
					self assert: (decimal roundTo: other) equals: ((exact / divisor) rounded * divisor) asDecimal plus ] ]
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testRootsAndLogarithms [

	self assert: 4 asDecimal sqrt equals: 2.
	self assert: (8 asDecimal log: 2) equals: 3.
	self assert: 1000 asDecimal log equals: 3.
	self assert: (-8 asDecimal nthRoot: 3) equals: -2.
	self assert: (8 asDecimal raisedTo: 2 / 3) equals: 4.
	self assert: 2 asDecimal ** 10 equals: 1024.
	self assert: (2 asDecimal raisedTo: '0.5' asDecimal) equals: 2 asDecimal sqrt.
	self assert: 3 asDecimal squared equals: 9.
	self assert: 4 asDecimal reciprocal equals: '0.25' asDecimal
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testRounding [

	self assert: '2.5' asDecimal rounded equals: 3.
	self assert: '-2.5' asDecimal rounded equals: -3.
	self assert: ('3.1479' asDecimal roundTo: '0.01' asDecimal) printString equals: '3.15'.
	self assert: ('3.1479' asDecimal roundUpTo: '0.005' asDecimal) printString equals: '3.150'.
	self assert: ('3.1479' asDecimal roundDownTo: '0.005' asDecimal) printString equals: '3.145'.
	self assert: ('3.1479' asDecimal truncateTo: '0.005' asDecimal) printString equals: '3.145'.
	self assert: ('2.345' asDecimal round: 2) printString equals: '2.34'
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testScaledDecimals [

	self assert: 1.50s2 asDecimal printString equals: '1.50'.
	self assert: (1 / 3 asScaledDecimal: 2) asDecimal printString equals: '0.3333333333333333333333333333333333'.
	self assert: '1.50' asDecimal asScaledDecimal printString equals: '1.50s2'.
	self assert: 1.50s2 equals: '1.5' asDecimal.
	self assert: '1.5' asDecimal equals: 1.50s2.
	self assert: '1.5' asDecimal hash equals: 1.50s2 hash.
	self assert: 1.50s2 + '1.5' asDecimal equals: 3 asDecimal.
	self assert: '1.5' asDecimal + 1.50s2 equals: 3 asDecimal.
	self assert: '3' asDecimal * 2.00s2 equals: 6 asDecimal.
	self assert: (2.00s2 + '1' asDecimal) isDecimal
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testSigns [

	self assert: '-3' asDecimal sign equals: -1.
	self assert: '-0' asDecimal sign equals: 0.
	self assert: '-0' asDecimal signBit equals: 1.
	self deny: '-0' asDecimal negative.
	self assert: Decimal negativeInfinity negative
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> testZerosWithLargeExponents [
	"The exponent of a zero says nothing about its size. A power of ten made from it would fill the memory."

	#( '0E+999999999' '-0E+999999999' '0E-999999999' '-0E-999999999' ) do: [ :text |
			| zero |
			zero := text asDecimal.
			self assert: zero even.
			self deny: zero odd.
			self deny: zero isPowerOfTwo.
			#( #truncated #rounded #floor #ceiling #asInteger #asFraction ) do: [ :selector |
				self assert: (zero perform: selector) identicalTo: 0 ].
			self assert: (zero printShowingDecimalPlaces: 2) equals: '0.00' ].
	self assert: '0E+999999999' asDecimal asScaledDecimal printString equals: '0s0'.
	self
		should: [ '0E-999999999' asDecimal asScaledDecimal ]
		raise: Error
		whoseDescriptionIncludes: 'too many digits'
		description: 'Too many decimals'
]

{ #category : 'tests' }
DecimalOtherNumbersTest >> upTo: anInteger [

	^ random nextInteger: anInteger
]
