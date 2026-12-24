"
I run the official test cases of the General Decimal Arithmetic, version 2.62, and compare the result and the signals of each one. See DecimalTestFiles for where they come from.

A case that is not run is named in `leftOut`, with the reason. The only others are those with a null reference as operand, `#`, which cannot be given to an operation here.
"
Class {
	#name : 'DecimalOfficialTest',
	#superclass : 'DecimalCasesTest',
	#category : 'Decimal-Tests-Files',
	#package : 'Decimal-Tests',
	#tag : 'Files'
}

{ #category : 'running' }
DecimalOfficialTest >> assertFiles: aBlock [
	"Run the cases of the files whose name aBlock accepts."

	self
		assertCases: (DecimalTestFiles names select: aBlock thenCollect: [ :name | DecimalTestFiles textNamed: name ])
		leavingOut: self leftOut keys asSet
]

{ #category : 'accessing' }
DecimalOfficialTest >> leftOut [
	"Answer the names of the cases that are not run, with the reason. The tests of Python leave them out for the same reason. They also leave out scbx164 and scbx165, which pass here."

	| reason |
	reason := 'decNumber refuses exp, ln, log10 and power when the precision or an exponent has more than six digits. The specification has no such limit, and these cases expect the refusal.'.
	^ (#( expx901 expx902 expx903 expx905 lnx901 lnx902 lnx903 lnx905 logx901 logx902 logx903 logx905 powx1183 powx1184 powx4001
	      powx4002 powx4003 powx4005 powx4008 powx4010 powx4012 powx4014 ) collect: [ :each | each asString -> reason ]) asDictionary
]

{ #category : 'private' }
DecimalOfficialTest >> prefixOf: aString [
	"Answer 'ds', 'dd' or 'dq' for a file about the format of 32, 64 or 128 bits, and else an empty text."

	| prefix |
	prefix := aString first: 2.
	^ ((#( 'ds' 'dd' 'dq' ) includes: prefix) and: [ aString third isUppercase ])
		  ifTrue: [ prefix ]
		  ifFalse: [ '' ]
]

{ #category : 'tests' }
DecimalOfficialTest >> testArithmeticFiles [

	self assertFiles: [ :name | (self prefixOf: name) isEmpty ]
]

{ #category : 'tests' }
DecimalOfficialTest >> testDecimal128Files [

	self assertFiles: [ :name | (self prefixOf: name) = 'dq' ]
]

{ #category : 'tests' }
DecimalOfficialTest >> testDecimal32Files [

	self assertFiles: [ :name | (self prefixOf: name) = 'ds' ]
]

{ #category : 'tests' }
DecimalOfficialTest >> testDecimal64Files [

	self assertFiles: [ :name | (self prefixOf: name) = 'dd' ]
]

{ #category : 'tests' }
DecimalOfficialTest >> testEveryCaseIsReadOnce [
	"The number of cases of version 2.62. A case that the reader skips would else pass unseen."

	| count names |
	count := 0.
	names := Set new.
	DecimalTestFiles names do: [ :name |
			DecimalTestScript new casesIn: (DecimalTestFiles textNamed: name) do: [ :each |
					count := count + 1.
					names add: each identifier ] ].
	self assert: DecimalTestFiles names size equals: 144.
	self assert: count equals: 65127.
	self assertCollection: names includesAll: self leftOut keys
]
