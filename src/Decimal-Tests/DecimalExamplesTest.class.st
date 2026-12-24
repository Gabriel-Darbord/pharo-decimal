"
I run the examples in the comments of the classes. An example is a line that begins with a tab, and ends with a comment that is the text of its result, or `raises me` when it raises an error of the class of the comment:

	1 asDecimal / 4.   ""0.25""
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
				aBlock value: (line first: start - 1) value: (line copyFrom: start + 5 to: line size - 1) ] ]
]

{ #category : 'tests' }
DecimalExamplesTest >> testExamplesInClassComments [

	| count |
	count := 0.
	#( 'Decimal' 'Decimal-Tests' ) do: [ :package |
			package asPackage definedClasses do: [ :class |
					self examplesIn: class comment do: [ :code :expected |
							count := count + 1.
							self assert: (self textOf: code for: class) equals: expected ] ] ].
	self assert: count > 40
]

{ #category : 'private' }
DecimalExamplesTest >> textOf: aString for: aClass [

	^ [ (self class compiler evaluate: aString) printString ]
		  on: Error
		  do: [ :error |
				  error return: (error class = aClass
						   ifTrue: [ 'raises me' ]
						   ifFalse: [ error description ]) ]
]
