"
I run the examples in the comments of the classes, and those on the pages of the documentation. An example ends with a comment that is the text of its result, or `raises` and the class of the error that it raises. In a class comment, an example is one line that begins with a tab:

	1 asDecimal / 4.   ""0.25""

On a page in Markdown, it is all the code from the beginning of its block to the line with the result, so that it can use variables.
"
Class {
	#name : 'DecimalExamplesTest',
	#superclass : 'TestCase',
	#category : 'Decimal-Tests-Numbers',
	#package : 'Decimal-Tests',
	#tag : 'Numbers'
}

{ #category : 'private' }
DecimalExamplesTest >> examplesIn: aString do: aBlock [

	aString linesDo: [ :line |
			| start |
			start := line findString: '.   "'.
			(start > 0 and: [ line first = Character tab ]) ifTrue: [
				aBlock value: (line first: start - 1) value: (self resultIn: line from: start + 5) ] ]
]

{ #category : 'private' }
DecimalExamplesTest >> examplesOnPage: aString do: aBlock [
	"An example on a page in Markdown is all the code from the beginning of its block to the line with the result. An example that raises an error has nothing after it, so the next line begins again."

	| code start expected |
	code := nil.
	aString linesDo: [ :line |
			(line beginsWith: '```')
				ifTrue: [ code := line = '```smalltalk' ifTrue: [ '' ] ]
				ifFalse: [
						code ifNotNil: [
								start := line findString: '.   "'.
								code := code , line , String cr.
								start > 0 ifTrue: [
										expected := self resultIn: line from: start + 5.
										aBlock value: code value: expected.
										(expected beginsWith: 'raises ') ifTrue: [ code := '' ] ] ] ] ]
]

{ #category : 'private' }
DecimalExamplesTest >> resultIn: aLine from: anInteger [
	"The result is a comment at the end of the line, where a double quote is written twice."

	^ (aLine copyFrom: anInteger to: aLine size - 1) copyReplaceAll: '""' with: '"'
]

{ #category : 'tests' }
DecimalExamplesTest >> testExamplesInClassComments [
	"Decimal-NeoJSON is there only when its group is loaded."

	| count |
	count := 0.
	(self class packageOrganizer packages select: [ :package | package name beginsWith: 'Decimal' ]) do: [ :package |
			package definedClasses do: [ :class |
					self examplesIn: class comment do: [ :code :expected |
							count := count + 1.
							self assert: (self textOf: code for: class) equals: expected ] ] ].
	self assert: count > 40
]

{ #category : 'tests' }
DecimalExamplesTest >> testExamplesInDocumentation [
	"The pages are those of the directory that the environment variable DECIMAL_DOCUMENTATION names, which is the root of the project."

	| root count |
	root := OSEnvironment current
		        at: 'DECIMAL_DOCUMENTATION'
		        ifAbsent: [ ^ self skip: 'DECIMAL_DOCUMENTATION does not name a directory' ].
	count := 0.
	root := root asFileReference.
	{ (root / 'README.md') } , (root / 'docs' childrenMatching: '*.md') do: [ :page |
			self examplesOnPage: page contents do: [ :code :expected |
					count := count + 1.
					self
						assert: {
								page basename.
								code.
								(self textOf: code for: nil) }
						equals: {
								page basename.
								code.
								expected } ] ].
	self assert: count > 40
]

{ #category : 'private' }
DecimalExamplesTest >> textOf: aString for: aClass [
	"Answer the text of the value, or which error is raised. In the comment of the class of the error, that is me."

	^ [ (self class compiler evaluate: aString) printString ]
		  on: Error
		  do: [ :error |
				  error return: 'raises ' , (error class = aClass
						   ifTrue: [ 'me' ]
						   ifFalse: [ error class name ]) ]
]
