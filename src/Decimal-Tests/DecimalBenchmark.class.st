"
I measure how long the usual operations take, beside ScaledDecimal, Fraction and Float.

	DecimalBenchmark new run

answers a table in Markdown, in nanoseconds for one operation. `scripts/benchmark.py` measures the same operations with the same operands in Python.

Each operation is repeated for about a twentieth of a second, fifteen times, and the shortest time counts, so that other programs on the computer change little. The time of the loop alone is taken off. The operands are an amount with two decimals and a rate with three, and then two numbers of 34 digits, for which a Float is not an answer.
"
Class {
	#name : 'DecimalBenchmark',
	#superclass : 'Object',
	#instVars : [
		'results'
	],
	#category : 'Decimal-Tests-Benchmarks',
	#package : 'Decimal-Tests',
	#tag : 'Benchmarks'
}

{ #category : 'initialization' }
DecimalBenchmark >> initialize [

	super initialize.
	results := OrderedCollection new
]

{ #category : 'running' }
DecimalBenchmark >> measureAll [

	self measureWith: '1234.56' and: '1.055' floats: true.
	self measureWith: '1234567890.123456789012345678901234' and: '9.876543210987654321098765432109876' floats: false
]

{ #category : 'running' }
DecimalBenchmark >> measureWith: aString and: anotherString floats: withFloats [

	| texts numbers operands digits |
	texts := {
		         aString.
		         anotherString }.
	digits := aString count: [ :each | each isDigit ].
	numbers := texts collect: [ :each | each asDecimal ].
	operands := {
		            numbers.
		            (numbers collect: [ :each | each asScaledDecimal ]).
		            (numbers collect: [ :each | each asFraction ]).
		            (withFloats ifTrue: [ numbers collect: [ :each | each asFloat ] ]) }.
	results addAll: (self operations collect: [ :operation |
				 {
					 operation key.
					 digits }
				 , (operands collect: [ :pair | pair ifNotNil: [ self nanosecondsFor: operation value with: pair first with: pair last ] ]) ]).
	results add: {
			#read.
			digits } , (self timesToRead: aString)
]

{ #category : 'private' }
DecimalBenchmark >> microsecondsFor: aBlock with: x with: y times: count [

	| start |
	start := Time microsecondClockValue.
	1 to: count do: [ :index | aBlock value: x value: y ].
	^ Time microsecondClockValue - start
]

{ #category : 'private' }
DecimalBenchmark >> nanosecondsFor: aBlock with: x with: y [
	"Answer a rounded number when the time is long, because its last digits mean nothing."

	| count time empty |
	count := 1000.
	[
		(self
			 microsecondsFor: aBlock
			 with: x
			 with: y
			 times: count) < 40000 ] whileTrue: [ count := count * 2 ].
	time := self
		        shortestOf: aBlock
		        with: x
		        with: y
		        times: count.
	empty := self
		         shortestOf: [ :a :b | a ]
		         with: x
		         with: y
		         times: count.
	time := time - empty * 1000 / count.
	^ time < 100
		  ifTrue: [ time rounded ]
		  ifFalse: [ time roundTo: 10 ]
]

{ #category : 'accessing' }
DecimalBenchmark >> operations [

	^ {
		  (#add -> [ :x :y | x + y ]).
		  (#subtract -> [ :x :y | x - y ]).
		  (#multiply -> [ :x :y | x * y ]).
		  (#divide -> [ :x :y | x / y ]).
		  (#less -> [ :x :y | x < y ]).
		  (#equal -> [ :x :y | x = y ]).
		  (#hash -> [ :x :y | x hash ]).
		  (#round -> [ :x :y | self round: x ]).
		  (#print -> [ :x :y | x printString ]) }
]

{ #category : 'private' }
DecimalBenchmark >> round: aNumber [
	"Round to two decimals, in the way of each class."

	^ aNumber isDecimal
		  ifTrue: [ aNumber roundedTo: 2 ]
		  ifFalse: [ aNumber roundTo: 1 / 100 ]
]

{ #category : 'running' }
DecimalBenchmark >> run [
	"Answer the table of the times. A dash stands where a class has no such operation, or where a Float loses digits."

	results removeAll.
	self measureAll.
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: '| Operation | Digits | Decimal | ScaledDecimal | Fraction | Float |';
				  cr;
				  nextPutAll: '| --- | --- | --- | --- | --- | --- |';
				  cr.
			  results do: [ :row |
					  row do: [ :each |
							  stream
								  nextPutAll: '| ';
								  nextPutAll: (each ifNil: [ '-' ]) asString;
								  space ].
					  stream
						  nextPut: $|;
						  cr ] ]
]

{ #category : 'private' }
DecimalBenchmark >> shortestOf: aBlock with: x with: y times: count [

	Smalltalk garbageCollectMost.
	^ ((1 to: 15) collect: [ :each |
			   self
				   microsecondsFor: aBlock
				   with: x
				   with: y
				   times: count ]) min
]

{ #category : 'running' }
DecimalBenchmark >> timesToRead: aString [

	| scaled |
	scaled := aString , 's'.
	^ {
		  (self nanosecondsFor: [ :x :y | x asDecimal ] with: aString with: nil).
		  (self nanosecondsFor: [ :x :y | Number readFrom: x ] with: scaled with: nil).
		  nil.
		  (self nanosecondsFor: [ :x :y | Number readFrom: x ] with: aString with: nil) }
]
