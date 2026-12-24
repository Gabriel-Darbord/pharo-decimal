"
I check random operations against the results and the signals that Python gave.

The script `scripts/random_cases.py` writes them, in the format of the official test cases. The environment variable `DECIMAL_RANDOM_CASES` gives the path of the file. Without it my test is skipped.
"
Class {
	#name : 'DecimalPythonTest',
	#superclass : 'DecimalCasesTest',
	#category : 'Decimal-Tests-Files',
	#package : 'Decimal-Tests',
	#tag : 'Files'
}

{ #category : 'tests' }
DecimalPythonTest >> testRandomCases [

	| path |
	path := OSEnvironment current at: 'DECIMAL_RANDOM_CASES' ifAbsent: [ ^ self skip: 'DECIMAL_RANDOM_CASES names no file' ].
	self assertCases: { path asFileReference contents } leavingOut: #(  )
]
