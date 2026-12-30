"
I test the operations of the specification with its own examples, and what the official test cases do not say: operators, operands of other classes, and very large exponents. The official cases are in DecimalOfficialTest.
"
Class {
	#name : 'DecimalOperationTest',
	#superclass : 'TestCase',
	#category : 'Decimal-Tests-Numbers',
	#package : 'Decimal-Tests',
	#tag : 'Numbers'
}

{ #category : 'private' }
DecimalOperationTest >> assertDivide: dividend by: divisor in: aDecimalContext as: aSelector [
	"aSelector rounds a fraction as the context rounds. An exact quotient has no zeros at its end that the division put there."

	| result scaled isExact |
	aDecimalContext clearSignals.
	result := dividend asDecimal divide: divisor asDecimal in: aDecimalContext.
	scaled := dividend / divisor / (10 raisedTo: result exponent).
	isExact := scaled isInteger.
	self assert: result coefficient equals: (scaled perform: aSelector).
	self assert: (aDecimalContext signals includes: #inexact) equals: isExact not.
	self assert: (isExact
			 ifTrue: [ result exponent >= 0 or: [ result coefficient \\ 10 ~= 0 ] ]
			 ifFalse: [ (DecimalDigits countIn: result coefficient) = aDecimalContext precision ])
]

{ #category : 'tests' }
DecimalOperationTest >> assertEach: aCollection of: aSelector [
	"The collection has two operands and the text of the result, one after the other. The precision is 9, as in the examples of the specification."

	aCollection groupsOf: 3 atATimeDo: [ :first :second :text |
			self
				assert: (first asDecimal perform: aSelector with: second asDecimal with: (DecimalContext extendedDefault: 9)) printString
				equals: text ]
]

{ #category : 'tests' }
DecimalOperationTest >> testAGiantExponentCostsNothing [
	"Each of these would take minutes and gigabytes if zeros were written out."

	| giant tiny |
	giant := '1E+999999999' asDecimal.
	tiny := '1E-999999999' asDecimal.
	self
		should: [
				self assert: (giant + 1) coefficient equals: (10 raisedTo: 33).
				self assert: giant - giant equals: 0 asDecimal.
				self assert: (1 asDecimal - tiny) coefficient equals: (10 raisedTo: 33).
				self assert: (giant * tiny) printString equals: '1'.
				self assert: giant > 1 asDecimal.
				self assert: (giant fusedMultiply: tiny add: tiny) coefficient equals: (10 raisedTo: 33).
				self assert: (1 asDecimal remainder: giant) equals: 1 asDecimal.
				self assert: (tiny remainderNear: giant) equals: tiny.
				self assert: (tiny roundedTo: 2) printString equals: '0.00'.
				self assert: tiny truncated equals: 0.
				self assert: (giant max: 1 asDecimal in: DecimalContext new) equals: giant.
				self assert: giant nextMinus printString equals: '9.999999999999999999999999999999999E+999999998'.
				self assert: giant reduce equals: giant.
				self assert: (0 asDecimal copyNegate quantize: giant) printString equals: '-0E+999999999' ]
		notTakeMoreThan: 1 second.
	self
		should: [ giant truncated ]
		raise: Error
		whoseDescriptionIncludes: 'too many digits'
		description: 'a billion digits'
]

{ #category : 'tests' }
DecimalOperationTest >> testAdd [

	self assertEach: #( '12' '7.00' '19.00' '1E+2' '1E+4' '1.01E+4' ) of: #add:in:
]

{ #category : 'tests' }
DecimalOperationTest >> testCompare [

	self
		assertEach: #( '2.1' '3' '-1' '2.1' '2.1' '0' '2.1' '2.10' '0' '3' '2.1' '1' '2.1' '-3' '1' '-3' '2.1' '-1' '1' 'NaN' 'NaN' )
		of: #compare:in:
]

{ #category : 'tests' }
DecimalOperationTest >> testDivide [

	self
		assertEach:
			#( '1' '3' '0.333333333' '2' '3' '0.666666667' '5' '2' '2.5' '1' '10' '0.1' '12' '12' '1' '8.00' '2' '4.00' '2.400' '2.0' '1.20'
			   '1000' '100' '10' '1000' '1' '1000' '2.40E+6' '2' '1.20E+6' )
		of: #divide:in:
]

{ #category : 'tests' }
DecimalOperationTest >> testDivideGivesTheDigitsOfTheFraction [
	"Short numbers are divided by groups of digits, whose limits are at 12, 18 and 72 digits."

	| dividends divisors |
	dividends := #( 1 7 1234560 100000000000000000 999999999999999999 1152921504606846975 1152921504606846976 ).
	divisors := #( 1 3 7 8 1055 1024 99999 390625 999999999999 1000000000000 ).
	#( 1 2 8 17 18 19 34 35 36 37 54 71 72 73 ) do: [ :precision |
			#( #down #truncated #up #ceiling #halfUp #rounded ) pairsDo: [ :rounding :selector |
					| context |
					context := (DecimalContext extendedDefault: precision)
						           rounding: rounding;
						           yourself.
					dividends do: [ :dividend |
							divisors do: [ :divisor |
									self
										assertDivide: dividend
										by: divisor
										in: context
										as: selector ] ] ] ]
]

{ #category : 'tests' }
DecimalOperationTest >> testDivideIntegerAndRemainder [

	self assertEach: #( '2' '3' '0' '10' '3' '3' '1' '0.3' '3' ) of: #divideInteger:in:.
	self
		assertEach: #( '2.1' '3' '2.1' '10' '3' '1' '-10' '3' '-1' '10.2' '1' '0.2' '10' '0.3' '0.1' '3.6' '1.3' '1.0' )
		of: #remainder:in:.
	self
		assertEach: #( '2.1' '3' '-0.9' '10' '6' '-2' '10' '3' '1' '-10' '3' '-1' '10.2' '1' '0.2' '10' '0.3' '0.1' '3.6' '1.3' '-0.3' )
		of: #remainderNear:in:
]

{ #category : 'tests' }
DecimalOperationTest >> testDivisionByZeroIsAZeroDivideOfPharo [

	self should: [ 1 asDecimal / 0 ] raise: ZeroDivide.
	self should: [ 1 asDecimal / 0 ] raise: DecimalDivisionByZero.
	self should: [ 0 asDecimal / 0 ] raise: DecimalInvalidOperation.
	self
		assert: ([ -1 asDecimal / 0 ]
				 on: ZeroDivide
				 do: [ :error | error resume ]) printString
		equals: '-Infinity'.
	self
		assert: ([ 7 asDecimal / 0 ]
				 on: ZeroDivide
				 do: [ :error | error dividend ]) printString
		equals: '7'
]

{ #category : 'tests' }
DecimalOperationTest >> testFusedMultiplyAddRoundsOnce [

	| context |
	context := DecimalContext precision: 9.
	self
		assert: ('888565290' asDecimal fusedMultiply: '1557.96930' asDecimal add: '-86087.7578' asDecimal in: context) printString
		equals: '1.38435736E+12'.
	self
		assert: ('1.00000001' asDecimal fusedMultiply: '1.00000001' asDecimal add: -1 in: context) printString
		equals: '2.00000001E-8'
]

{ #category : 'tests' }
DecimalOperationTest >> testLogicalOperations [

	self assertEach: #( '1100' '1010' '1000' '1111' '10' '10' '12' '1' 'NaN' ) of: #logicalAnd:in:.
	self assertEach: #( '1100' '1010' '1110' ) of: #logicalOr:in:.
	self assertEach: #( '1100' '1010' '110' ) of: #logicalXor:in:.
	self assert: ('101010101' asDecimal logicalInvertIn: (DecimalContext precision: 9)) printString equals: '10101010'
]

{ #category : 'tests' }
DecimalOperationTest >> testMaximumAndMinimum [

	self assertEach: #( '3' '2' '3' '-10' '3' '3' '1.0' '1' '1' '7' 'NaN' '7' ) of: #max:in:.
	self assertEach: #( '3' '2' '2' '-10' '3' '-10' '1.0' '1' '1.0' '7' 'NaN' '7' ) of: #min:in:.
	self assertEach: #( '-10' '3' '-10' '-3' '3' '3' ) of: #maxMagnitude:in:.
	self assertEach: #( '-10' '3' '3' '-3' '3' '-3' ) of: #minMagnitude:in:
]

{ #category : 'tests' }
DecimalOperationTest >> testMultiply [

	self
		assertEach: #( '1.20' '3' '3.60' '7' '3' '21' '0.9' '0.8' '0.72' '0.9' '-0' '-0.0' '654321' '654321' '4.28135971E+11' )
		of: #multiply:in:
]

{ #category : 'tests' }
DecimalOperationTest >> testNextToward [

	self assertEach: #( '1' '2' '1.00000001' '1' '0' '0.999999999' '0' '-0.0' '-0' ) of: #nextToward:in:
]

{ #category : 'tests' }
DecimalOperationTest >> testNumberClass [

	#( 'Infinity' '+Infinity' '1E-10' '+Normal' '2.50' '+Normal' '0.1E-999' '+Subnormal' '0' '+Zero' '-0' '-Zero' '-0.1E-999'
	   '-Subnormal' '-1E-10' '-Normal' '-2.50' '-Normal' '-Infinity' '-Infinity' 'NaN' 'NaN' '-NaN' 'NaN' 'sNaN' 'sNaN' ) pairsDo: [
			:text
			:name |
			self
				assert: (text asDecimal numberClassIn: (DecimalContext new
							  minimumExponent: -999;
							  yourself))
				equals: name ]
]

{ #category : 'tests' }
DecimalOperationTest >> testOperators [

	self assert: ('1.5' asDecimal + '2.25' asDecimal) printString equals: '3.75'.
	self assert: ('1.5' asDecimal - '2.25' asDecimal) printString equals: '-0.75'.
	self assert: ('1.5' asDecimal * '2.25' asDecimal) printString equals: '3.375'.
	self assert: ('1.5' asDecimal / '0.25' asDecimal) printString equals: '6'.
	self assert: '1.5' asDecimal negated printString equals: '-1.5'.
	self assert: '-1.5' asDecimal abs printString equals: '1.5'
]

{ #category : 'tests' }
DecimalOperationTest >> testOperatorsUseTheContextOfTheProcess [

	(DecimalContext precision: 3) during: [ :context |
			self assert: (1 asDecimal / 3) printString equals: '0.333'.
			self assert: context signals equals: #( #inexact #rounded ) ]
]

{ #category : 'tests' }
DecimalOperationTest >> testOtherOperandsMustBeTurnedIntoDecimals [

	self assert: (1 asDecimal add: 2 in: DecimalContext new) equals: 3 asDecimal.
	self
		should: [ 1 asDecimal add: 0.1 in: DecimalContext new ]
		raise: Error
		whoseDescriptionIncludes: 'asDecimal'
		description: 'a float'
]

{ #category : 'tests' }
DecimalOperationTest >> testQuantize [

	self
		assertEach:
			#( '2.17' '0.001' '2.170' '2.17' '0.01' '2.17' '2.17' '0.1' '2.2' '2.17' '1e+0' '2' '2.17' '1e+1' '0E+1' '-Inf' 'Infinity'
			   '-Infinity' '2' 'Infinity' 'NaN' '-0.1' '1' '-0' '+35236450.6' '1e-2' 'NaN' '217' '1e+2' '2E+2' )
		of: #quantize:in:
]

{ #category : 'tests' }
DecimalOperationTest >> testReduceAndTrim [

	#( '2.1' '2.1' '2.1' '-2.0' '-2' '-2' '1.200' '1.2' '1.2' '-120' '-1.2E+2' '-120' '120.00' '1.2E+2' '120' '0.00' '0' '0' )
		groupsOf: 3
		atATimeDo: [ :text :reduced :trimmed |
				self assert: text asDecimal reduce printString equals: reduced.
				self assert: text asDecimal trimmed printString equals: trimmed ]
]

{ #category : 'tests' }
DecimalOperationTest >> testRoundToIntegral [

	#( '2.1' '2' '100' '100' '100.0' '100' '101.5' '102' '-101.5' '-102' '10E+5' '1.0E+6' '7.89E+77' '7.89E+77' '-Inf' '-Infinity' )
		pairsDo: [ :text :result |
				(DecimalContext precision: 3) during: [ :context |
						self assert: text asDecimal roundToIntegralValue printString equals: result.
						self assertEmpty: context signals.
						self assert: text asDecimal roundToIntegralExact printString equals: result ] ]
]

{ #category : 'tests' }
DecimalOperationTest >> testRoundedTo [

	self assert: ('2.345' asDecimal roundedTo: 2 mode: #halfEven) printString equals: '2.34'.
	self assert: ('2.345' asDecimal roundedTo: 2 mode: #halfUp) printString equals: '2.35'.
	self assert: ('2.3' asDecimal roundedTo: 2 mode: #halfUp) printString equals: '2.30'.
	self assert: ('1250' asDecimal roundedTo: -2 mode: #halfEven) printString equals: '1.2E+3'.
	self assert: ('2.345' asDecimal roundedTo: 2) printString equals: '2.34'.
	self should: [ Decimal infinity roundedTo: 2 ] raise: DecimalInvalidOperation.
	(DecimalContext precision: 3) during: [ self should: [ '12.345' asDecimal roundedTo: 2 ] raise: DecimalInvalidOperation ]
]

{ #category : 'tests' }
DecimalOperationTest >> testSameQuantum [

	self deny: ('2.17' asDecimal sameQuantum: '0.001' asDecimal).
	self assert: ('2.17' asDecimal sameQuantum: '0.01' asDecimal).
	self assert: (Decimal infinity sameQuantum: Decimal negativeInfinity).
	self assert: (Decimal nan sameQuantum: Decimal signalingNaN).
	self deny: (Decimal nan sameQuantum: Decimal infinity)
]

{ #category : 'tests' }
DecimalOperationTest >> testScale [

	self assertEach: #( '7.50' '-2' '0.0750' '7.50' '0' '7.50' '7.50' '3' '7.50E+3' '7.50' '1.5' 'NaN' ) of: #scaleB:in:.
	self assert: '250' asDecimal logb printString equals: '2'.
	self assert: '0.03' asDecimal logb printString equals: '-2'.
	self should: [ 0 asDecimal logb ] raise: DecimalDivisionByZero
]

{ #category : 'tests' }
DecimalOperationTest >> testShiftAndRotate [

	self
		assertEach:
		#( '34' '8' '400000000' '12' '9' '0' '123456789' '-2' '1234567' '123456789' '0' '123456789' '123456789' '+2' '345678900' )
		of: #shift:in:.
	self
		assertEach:
		#( '34' '8' '400000003' '12' '9' '12' '123456789' '-2' '891234567' '123456789' '0' '123456789' '123456789' '+2' '345678912' )
		of: #rotate:in:
]

{ #category : 'tests' }
DecimalOperationTest >> testSignOperations [

	| context |
	context := DecimalContext precision: 3.
	self assert: ('1.2345' asDecimal minusIn: context) printString equals: '-1.23'.
	self assert: ('-1.2345' asDecimal absIn: context) printString equals: '1.23'.
	self assert: (Decimal zero minusIn: context) printString equals: '0'.
	self assert: Decimal zero copyNegate printString equals: '-0'.
	self assert: '-1.2345' asDecimal copyAbs printString equals: '1.2345'.
	self assert: ('1.50' asDecimal copySign: -7) printString equals: '-1.50'.
	self assert: Decimal nan copyNegate printString equals: '-NaN'
]

{ #category : 'tests' }
DecimalOperationTest >> testSubtract [

	self assertEach: #( '1.3' '1.07' '0.23' '1.3' '1.30' '0.00' '1.3' '2.07' '-0.77' ) of: #subtract:in:
]

{ #category : 'tests' }
DecimalOperationTest >> testTotalOrder [

	| sorted |
	sorted := #( '-NaN2' '-NaN' '-sNaN' '-Infinity' '-1' '-0E+1' '-0' '0.00' '0' '0E+1' '1.20' '1.2' 'Infinity' 'sNaN' 'NaN' 'NaN2' )
		          collect: [ :each | each asDecimal ].
	sorted withIndexDo: [ :first :i |
		sorted withIndexDo: [ :second :j | self assert: (first compareTotal: second) equals: (i - j) sign ] ]
]
