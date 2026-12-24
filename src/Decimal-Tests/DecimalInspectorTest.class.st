"
I test the pane that decimal numbers have in the Inspector.
"
Class {
	#name : 'DecimalInspectorTest',
	#superclass : 'TestCase',
	#category : 'Decimal-Tests-Numbers',
	#package : 'Decimal-Tests',
	#tag : 'Numbers'
}

{ #category : 'private' }
DecimalInspectorTest >> assertRowsOf: aString equal: anArray [

	| rows |
	rows := aString asDecimal inspectorRows.
	self assert: rows first key equals: #self.
	self assert: rows first value printString equals: aString.
	self
		assert: (rows allButFirst
				 flatCollect: [ :row |
						 {
							 row key.
							 row value } ]
				 as: Array)
		equals: anArray
]

{ #category : 'tests' }
DecimalInspectorTest >> testFiniteNumbers [

	self assertRowsOf: '-12.50' equal: {
			#class.
			'-Normal'.
			#coefficient.
			1250.
			#exponent.
			-2.
			#digits.
			4.
			#engineering.
			'-12.50'.
			#fraction.
			(-25 / 2).
			#'smallest format'.
			32 }.
	self assertRowsOf: '1.5E+400' equal: {
			#class.
			'+Normal'.
			#coefficient.
			15.
			#exponent.
			399.
			#digits.
			2.
			#engineering.
			'15E+399'.
			#fraction.
			(15 * (10 raisedTo: 399)).
			#'smallest format'.
			128 }
]

{ #category : 'tests' }
DecimalInspectorTest >> testNumbersWithoutAFractionOrAFormat [

	self
		assertRowsOf: '1E+999999999'
		equal:
			{ #class. '+Normal'. #coefficient. 1. #exponent. 999999999. #digits. 1. #engineering. '1E+999999999'. #'smallest format'.
			nil }
]

{ #category : 'tests' }
DecimalInspectorTest >> testPaneIsFoundByTheInspector [

	| pane |
	pane := (StInspectionCollector on: '12.50' asDecimal) collectInspectionContexts detect: [ :each |
		        each methodSelector = #inspectDecimalIn: ].
	self assert: pane title equals: 'Decimal'.
	self assert: (pane newInspectionPresenterOnApplication: SpApplication new) class equals: SpTablePresenter
]

{ #category : 'tests' }
DecimalInspectorTest >> testSpecialValues [

	self assertRowsOf: '-Infinity' equal: { #class. '-Infinity' }.
	self assertRowsOf: 'sNaN12' equal: { #class. 'sNaN'. #payload. 12 }
]
