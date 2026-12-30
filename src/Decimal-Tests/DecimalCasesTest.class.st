"
I am what the tests that read their cases from a file have in common.
"
Class {
	#name : 'DecimalCasesTest',
	#superclass : 'TestCase',
	#category : 'Decimal-Tests-Files',
	#package : 'Decimal-Tests',
	#tag : 'Files'
}

{ #category : 'asserting' }
DecimalCasesTest >> assertCases: aCollectionOfTexts leavingOut: names [
	"Run the cases of each text, and show the first ones that fail."

	| failures |
	failures := OrderedCollection new.
	aCollectionOfTexts do: [ :text |
			DecimalTestScript new casesIn: text do: [ :each |
					(each hasNullOperand or: [ names includes: each identifier ]) ifFalse: [
						each failure ifNotNil: [ :failure | failures add: failure ] ] ] ].
	self assertNoFailure: failures
]

{ #category : 'asserting' }
DecimalCasesTest >> assertNoFailure: aCollectionOfTexts [
	"Show the first ones."

	self assert: aCollectionOfTexts isEmpty description: [
			'{1} cases failed. {2}' format: {
					aCollectionOfTexts size.
					(String lf join: (aCollectionOfTexts first: (aCollectionOfTexts size min: 20))) } ]
]

{ #category : 'running' }
DecimalCasesTest >> defaultTimeLimit [

	^ 5 minutes
]
