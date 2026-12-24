"
I test the square root, the exponential, the logarithms and the power.
"
Class {
	#name : 'DecimalFunctionTest',
	#superclass : 'TestCase',
	#category : 'Decimal-Tests-Numbers',
	#package : 'Decimal-Tests',
	#tag : 'Numbers'
}

{ #category : 'tests' }
DecimalFunctionTest >> assert: aBlock gives: aString [

	(DecimalContext precision: 9) during: [ self assert: aBlock value printString equals: aString ]
]

{ #category : 'tests' }
DecimalFunctionTest >> testExponential [

	self assert: [ 1 asDecimal exp ] gives: '2.71828183'.
	self assert: [ -1 asDecimal exp ] gives: '0.367879441'.
	self assert: [ 0 asDecimal exp ] gives: '1'.
	self assert: [ '1E-999999' asDecimal exp ] gives: '1.00000000'.
	self assert: [ Decimal negativeInfinity exp ] gives: '0'.
	self should: [ '1E+999999999' asDecimal exp ] raise: DecimalOverflow
]

{ #category : 'tests' }
DecimalFunctionTest >> testIntegerPower [

	self assert: [ '1.05' asDecimal power: 2 ] gives: '1.1025'.
	self assert: [ '1.05' asDecimal power: 30 ] gives: '4.32194238'.
	self assert: [ 2 asDecimal power: -3 ] gives: '0.125'.
	self assert: [ 3 asDecimal power: -1 ] gives: '0.333333333'.
	self assert: [ -2 asDecimal power: 3 ] gives: '-8'.
	self assert: [ 0 asDecimal power: -1 ] gives: 'Infinity'.
	self should: [ 0 asDecimal power: 0 ] raise: DecimalInvalidOperation
]

{ #category : 'tests' }
DecimalFunctionTest >> testLogarithmOfPowerOfTenIsRoundedHalfEven [

	(DecimalContext precision: 2)
		rounding: #down;
		during: [ self assert: '1E+999999996' asDecimal log10 printString equals: '1.0E+9' ]
]

{ #category : 'tests' }
DecimalFunctionTest >> testLogarithms [

	self assert: [ 10 asDecimal ln ] gives: '2.30258509'.
	self assert: [ '1.00000001' asDecimal ln ] gives: '9.99999995E-9'.
	self assert: [ 1 asDecimal ln ] gives: '0'.
	self assert: [ 0 asDecimal ln ] gives: '-Infinity'.
	self assert: [ 2 asDecimal log10 ] gives: '0.301029996'.
	self assert: [ '0.001' asDecimal log10 ] gives: '-3'.
	self should: [ -1 asDecimal ln ] raise: DecimalInvalidOperation
]

{ #category : 'tests' }
DecimalFunctionTest >> testManyDigits [
	"The square of the root, and the logarithm of the exponential, give the number again."

	(DecimalContext precision: 1010) during: [
			| root logarithm context |
			root := 2 asDecimal squareRoot.
			logarithm := 2 asDecimal exp ln.
			context := DecimalContext precision: 1000.
			self assert: (root * root asDecimalIn: context) equals: 2 asDecimal.
			self assert: (logarithm asDecimalIn: context) equals: 2 asDecimal ]
]

{ #category : 'tests' }
DecimalFunctionTest >> testOtherPower [
	"Such a power is always inexact, and so it always has as many digits as the precision."

	self assert: [ 2 asDecimal power: '0.5' asDecimal ] gives: '1.41421356'.
	self assert: [ 16 asDecimal power: '0.25' asDecimal ] gives: '2.00000000'.
	self assert: [ '1E-999999999' asDecimal power: '1E-999999999' asDecimal ] gives: '1.00000000'.
	self should: [ -2 asDecimal power: '0.5' asDecimal ] raise: DecimalInvalidOperation
]

{ #category : 'tests' }
DecimalFunctionTest >> testPowerIsRoundedOnce [
	"The root is so near to one that only the digits far beyond the precision tell how to round it."

	self assert: [ '1.00000000000000000001' asDecimal power: '0.5' asDecimal ] gives: '1.00000000'.
	(DecimalContext precision: 9)
		rounding: #up;
		during: [ self assert: ('1.00000000000000000001' asDecimal power: '0.5' asDecimal) printString equals: '1.00000001' ]
]

{ #category : 'tests' }
DecimalFunctionTest >> testSquareRoot [

	self assert: [ 2 asDecimal squareRoot ] gives: '1.41421356'.
	self assert: [ '1.00' asDecimal squareRoot ] gives: '1.0'.
	self assert: [ 100 asDecimal squareRoot ] gives: '10'.
	self assert: [ '1E+999999998' asDecimal squareRoot ] gives: '1E+499999999'.
	self assert: [ '-0.0' asDecimal squareRoot ] gives: '-0.0'.
	self should: [ -1 asDecimal squareRoot ] raise: DecimalInvalidOperation
]
