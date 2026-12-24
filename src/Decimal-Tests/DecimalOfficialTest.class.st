"
I run the official test cases of the General Decimal Arithmetic, version 2.62, and compare the result and the signals of each one. See DecimalTestFiles for where they come from.

A case that is not run is named in `leftOut`, with the reason. The only others are those with a null reference as operand, `#`, which cannot be given to an operation here.
"
Class {
	#name : 'DecimalOfficialTest',
	#superclass : 'TestCase',
	#category : 'Decimal-Tests-Files',
	#package : 'Decimal-Tests',
	#tag : 'Files'
}

{ #category : 'running' }
DecimalOfficialTest >> assertFiles: aBlock [
	"Run the cases of the files whose name aBlock accepts, and show the first ones that fail."

	| failures leftOut |
	failures := OrderedCollection new.
	leftOut := self leftOut.
	DecimalTestFiles names select: aBlock thenDo: [ :name |
			DecimalTestScript new casesIn: (DecimalTestFiles textNamed: name) do: [ :each |
					(each hasNullOperand or: [ leftOut includesKey: each identifier ]) ifFalse: [
						each failure ifNotNil: [ :text | failures add: text ] ] ] ].
	self assert: failures isEmpty description: [
			'{1} cases failed. {2}' format: {
					failures size.
					(String lf join: (failures first: (failures size min: 20))) } ]
]

{ #category : 'accessing' }
DecimalOfficialTest >> defaultTimeLimit [

	^ 5 minutes
]

{ #category : 'accessing' }
DecimalOfficialTest >> leftOut [
	"Answer the reasons of the cases that are not run, by their name."

	^ Dictionary new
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
