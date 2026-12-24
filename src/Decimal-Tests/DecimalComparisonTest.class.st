"
I test the comparison of decimal numbers with one another, and their hash.
"
Class {
	#name : 'DecimalComparisonTest',
	#superclass : 'TestCase',
	#category : 'Decimal-Tests-Numbers',
	#package : 'Decimal-Tests',
	#tag : 'Numbers'
}

{ #category : 'tests' }
DecimalComparisonTest >> testEqualNumbersHaveTheSameHash [

	self assert: '1.20' asDecimal hash equals: '1.2' asDecimal hash.
	self assert: '0E+9' asDecimal hash equals: '-0.00' asDecimal hash.
	self assert: '1E+3' asDecimal hash equals: '1000.0' asDecimal hash.
	self assert: '1E+999999999' asDecimal hash equals: '100E+999999997' asDecimal hash.
	self assert: '1E-999999999' asDecimal hash equals: '100E-1000000001' asDecimal hash
]

{ #category : 'tests' }
DecimalComparisonTest >> testNaNIsEqualToNothing [

	self deny: Decimal nan equals: Decimal nan.
	self deny: Decimal nan equals: Decimal one.
	self deny: Decimal one equals: Decimal nan
]

{ #category : 'tests' }
DecimalComparisonTest >> testOrder [

	| sorted |
	sorted := #( '-Infinity' '-1E+999999999' '-10' '-9.99' '-1E-999999999' '0' '1E-999999999' '0.5' '0.51' '9.99' '10' '1E+999999999'
	             'Infinity' ) collect: [ :each | each asDecimal ].
	self assert: (sorted reversed sorted: [ :a :b | a <= b ]) equals: sorted.
	sorted overlappingPairsDo: [ :less :more |
			self assert: less < more.
			self assert: less <= more.
			self assert: more > less.
			self assert: more >= less.
			self deny: less >= more.
			self deny: more <= less ]
]

{ #category : 'tests' }
DecimalComparisonTest >> testOrderOfNaNIsInvalid [

	self should: [ Decimal nan < Decimal one ] raise: DecimalInvalidOperation.
	self should: [ Decimal one >= Decimal nan ] raise: DecimalInvalidOperation.
	(DecimalContext extendedDefault: 9) during: [ :context |
			self deny: Decimal nan < Decimal one.
			self deny: Decimal nan >= Decimal one.
			self assert: context signals equals: #( #invalidOperation ) ]
]

{ #category : 'tests' }
DecimalComparisonTest >> testSameValueIsEqual [

	self assert: '1.20' asDecimal equals: '1.2' asDecimal.
	self assert: '0' asDecimal equals: '-0.00' asDecimal.
	self assert: '1E+3' asDecimal equals: '1000.0' asDecimal.
	self deny: '1.2' asDecimal equals: '-1.2' asDecimal.
	self deny: '1.2' asDecimal equals: '1.21' asDecimal.
	self deny: '1.2' asDecimal equals: '1.2'
]

{ #category : 'tests' }
DecimalComparisonTest >> testSignalingNaNMakesEveryComparisonInvalid [

	self should: [ Decimal signalingNaN = Decimal one ] raise: DecimalInvalidOperation.
	self should: [ Decimal one = Decimal signalingNaN ] raise: DecimalInvalidOperation
]
