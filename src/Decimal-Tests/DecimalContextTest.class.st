"
I test the context: its limits, its signals, and that each process has its own.
"
Class {
	#name : 'DecimalContextTest',
	#superclass : 'TestCase',
	#category : 'Decimal-Tests-Numbers',
	#package : 'Decimal-Tests',
	#tag : 'Numbers'
}

{ #category : 'private' }
DecimalContextTest >> stepsIn: aDecimalContext do: aBlock [
	"Answer the text of a long computation in the context of the process, and the signals it gave. aBlock runs after each step."

	| number |
	number := 1 asDecimal.
	1 to: 500 do: [ :each |
			number := number * '1.0123456789' asDecimal + (1 asDecimal / each).
			each \\ 50 = 0 ifTrue: [ number := number sqrt + number ln ].
			aBlock value ].
	^ {
		  number printString.
		  aDecimalContext signals.
		  aDecimalContext precision.
		  (aDecimalContext == DecimalContext current) }
]

{ #category : 'tests' }
DecimalContextTest >> testAProcessBeginsWithTheDefaultContext [

	| done precision |
	done := Semaphore new.
	(DecimalContext precision: 3) during: [
			[
				precision := DecimalContext current precision.
				DecimalContext current precision: 7.
				done signal ] fork.
			done wait.
			self assert: DecimalContext current precision equals: 3 ].
	self assert: precision equals: DecimalContext default precision
]

{ #category : 'tests' }
DecimalContextTest >> testBasicAndExtendedDefault [

	self assert: DecimalContext basicDefault rounding equals: #halfUp.
	self assert: DecimalContext basicDefault precision equals: 9.
	self assert: DecimalContext basicDefault traps size equals: 5.
	self assertEmpty: (DecimalContext extendedDefault: 16) traps
]

{ #category : 'tests' }
DecimalContextTest >> testChangingTheDefaultContext [

	| done precision |
	done := Semaphore new.
	[
		DecimalContext default: (DecimalContext precision: 12).
		[
			precision := DecimalContext current precision.
			done signal ] fork.
		done wait ] ensure: [ DecimalContext default: nil ].
	self assert: precision equals: 12.
	self assert: DecimalContext default precision equals: 34
]

{ #category : 'tests' }
DecimalContextTest >> testClamp [

	| context |
	context := (DecimalContext extendedDefault: 3)
		           maximumExponent: 9;
		           clamp: true;
		           yourself.
	self assert: ('1E+9' asDecimalIn: context) printString equals: '1.00E+9'.
	self assert: context signals equals: #( #clamped ).
	context
		clamp: false;
		clearSignals.
	self assert: ('1E+9' asDecimalIn: context) printString equals: '1E+9'.
	self assertEmpty: context signals
]

{ #category : 'tests' }
DecimalContextTest >> testCurrentKeepsWhatIsChanged [

	| done precision signals |
	done := Semaphore new.
	[
		DecimalContext current: (DecimalContext precision: 4).
		'1.23456' asDecimalIn: DecimalContext current.
		precision := DecimalContext current precision.
		signals := DecimalContext current signals.
		done signal ] fork.
	done wait.
	self assert: precision equals: 4.
	self assert: signals equals: #( #inexact #rounded )
]

{ #category : 'tests' }
DecimalContextTest >> testDuringUsesACopyAndPutsTheContextBack [

	| outer context |
	outer := DecimalContext current.
	context := DecimalContext precision: 3.
	context during: [ :inner |
			self assert: DecimalContext current identicalTo: inner.
			self deny: inner identicalTo: context.
			'1.2345' asDecimalIn: inner.
			self assert: (inner hasSignaled: #inexact) ].
	self assertEmpty: context signals.
	self assert: DecimalContext current identicalTo: outer.
	[ context during: [ self error: 'stop' ] ]
		on: Error
		do: [ :error | error return ].
	self assert: DecimalContext current identicalTo: outer
]

{ #category : 'tests' }
DecimalContextTest >> testNewContext [

	| context |
	context := DecimalContext new.
	self assert: context precision equals: 34.
	self assert: context rounding equals: #halfEven.
	self assertCollection: context traps hasSameElements: #( #invalidOperation #divisionByZero #overflow ).
	self assertEmpty: context signals
]

{ #category : 'tests' }
DecimalContextTest >> testOverflow [

	#( #halfEven 'Infinity' #down '9.99E+9' #floor '9.99E+9' #ceiling 'Infinity' ) pairsDo: [ :mode :text |
			| context |
			context := (DecimalContext extendedDefault: 3)
				           maximumExponent: 9;
				           rounding: mode;
				           yourself.
			self assert: ('1E+10' asDecimalIn: context) printString equals: text.
			self assertCollection: context signals hasSameElements: #( #overflow #inexact #rounded ) ]
]

{ #category : 'tests' }
DecimalContextTest >> testProcessesDoNotDisturbEachOther [
	"Eight processes with their own contexts, which take turns after each step and are also interrupted at any place, give the results and the signals they give alone."

	| contexts alone together done ticker switches |
	contexts := DecimalRounding modes withIndexCollect: [ :mode :index | DecimalContext precision: index * 5 rounding: mode ].
	alone := contexts collect: [ :each | each during: [ :context | self stepsIn: context do: [ ] ] ].
	together := Array new: contexts size.
	done := Semaphore new.
	switches := 0.
	ticker := [ [ (Delay forMilliseconds: 1) wait ] repeat ]
		          forkAt: Processor activePriority + 1
		          named: 'Interrupts the processes of a test'.
	contexts doWithIndex: [ :each :index |
			[
				[
					together at: index put: (each during: [ :context |
								 self stepsIn: context do: [
										 switches := switches + 1.
										 Processor yield ] ]) ] ensure: [ done signal ] ] fork ].
	[ contexts do: [ :each | done wait ] ] ensure: [ ticker terminate ].
	self assert: switches equals: contexts size * 500.
	self assert: together equals: alone.
	self assert: (alone collect: [ :each | each first ] as: Set) size equals: contexts size
]

{ #category : 'tests' }
DecimalContextTest >> testRefusesWhatHasNoMeaning [

	| context |
	context := DecimalContext new.
	self
		should: [ context precision: 0 ]
		raise: Error
		whoseDescriptionIncludes: 'precision'
		description: 'zero digits'.
	self
		should: [ context precision: 2.5 ]
		raise: Error
		whoseDescriptionIncludes: 'precision'
		description: 'half a digit'.
	self
		should: [ context maximumExponent: -1 ]
		raise: Error
		whoseDescriptionIncludes: 'maximum'
		description: 'no exponent 0'.
	self
		should: [ context minimumExponent: 1 ]
		raise: Error
		whoseDescriptionIncludes: 'minimum'
		description: 'no exponent 0'.
	self
		should: [ context rounding: #sideways ]
		raise: Error
		whoseDescriptionIncludes: '#sideways'
		description: 'an unknown rounding'.
	self
		should: [ context trap: #boredom ]
		raise: Error
		whoseDescriptionIncludes: '#boredom'
		description: 'an unknown signal'.
	self assert: context precision equals: 34.
	self assert: context rounding equals: #halfEven
]

{ #category : 'tests' }
DecimalContextTest >> testRoundingUpCanAddADigit [

	self assert: ('9.996' asDecimalIn: (DecimalContext precision: 3)) printString equals: '10.0'
]

{ #category : 'tests' }
DecimalContextTest >> testRoundings [
	"Each pair is a number, and its text with one digit in the order of the modes below."

	| modes |
	modes := #( #up #down #ceiling #floor #halfUp #halfDown #halfEven #zeroFiveUp ).
	self assertCollection: modes hasSameElements: DecimalRounding modes.
	#( '1.1' #( 2 1 2 1 1 1 1 1 ) '1.5' #( 2 1 2 1 2 1 2 1 ) '2.5' #( 3 2 3 2 3 2 2 2 ) '-2.5' #( -3 -2 -2 -3 -3 -2 -2 -2 )
	   '5.1' #( 6 5 6 5 5 5 5 6 ) '-1.9' #( -2 -1 -1 -2 -2 -2 -2 -1 ) '2.51' #( 3 2 3 2 3 3 3 2 ) '3.0' #( 3 3 3 3 3 3 3 3 ) )
		pairsDo: [ :text :expected |
				modes with: expected do: [ :mode :value |
					self assert: (text asDecimalIn: (DecimalContext precision: 1 rounding: mode)) printString equals: value printString ] ]
]

{ #category : 'tests' }
DecimalContextTest >> testTheMostImportantSignalIsRaised [

	| context |
	context := (DecimalContext precision: 3)
		           maximumExponent: 9;
		           traps: #( #rounded #inexact #overflow );
		           yourself.
	self should: [ '1E+10' asDecimalIn: context ] raise: DecimalOverflow.
	self should: [ '1.2345' asDecimalIn: context ] raise: DecimalInexact.
	self should: [ '1.0000' asDecimalIn: context ] raise: DecimalRounded
]

{ #category : 'tests' }
DecimalContextTest >> testTrapRaisesTheSignalWithItsResult [

	| context |
	context := (DecimalContext precision: 3)
		           trap: #inexact;
		           yourself.
	self should: [ '1.2345' asDecimalIn: context ] raise: DecimalInexact.
	self
		assert: ([ '1.2345' asDecimalIn: context ]
				 on: DecimalInexact
				 do: [ :signal | signal resume ]) printString
		equals: '1.23'.
	self
		assert: ([ '1.2345' asDecimalIn: context ]
				 on: DecimalInexact
				 do: [ :signal | signal resume: 5 ])
		equals: 5.
	self
		assert: ([ '1.2345' asDecimalIn: context ]
				 on: DecimalInexact
				 do: [ :signal | signal context ])
		identicalTo: context.
	context ignore: #inexact.
	self assert: ('1.2345' asDecimalIn: context) printString equals: '1.23'
]

{ #category : 'tests' }
DecimalContextTest >> testUnderflowAndSubnormal [

	| context |
	context := (DecimalContext extendedDefault: 3)
		           minimumExponent: -9;
		           yourself.
	self assert: ('1E-11' asDecimalIn: context) printString equals: '1E-11'.
	self assert: context signals equals: #( #subnormal ).
	context clearSignals.
	self assert: ('1.6E-11' asDecimalIn: context) printString equals: '2E-11'.
	self assertCollection: context signals hasSameElements: #( #subnormal #underflow #inexact #rounded ).
	context clearSignals.
	self assert: ('1E-999999999999' asDecimalIn: context) printString equals: '0E-11'.
	self assertCollection: context signals hasSameElements: #( #subnormal #underflow #inexact #rounded #clamped )
]
