"
I am one of the two infinities, more or less than every finite number. I am the result of a division by zero, or of an operation whose result is too large, when the context does not raise an error for them.

	Decimal infinity > '1E+999999999' asDecimal.   ""true""
	(DecimalContext extendedDefault: 9) during: [ 1 asDecimal / 0 ].   ""Infinity""
"
Class {
	#name : 'DecimalInfinity',
	#superclass : 'Decimal',
	#category : 'Decimal-Numbers',
	#package : 'Decimal',
	#tag : 'Numbers'
}

{ #category : 'instance creation' }
DecimalInfinity class >> negative: aBoolean [

	^ self basicNew setNegative: aBoolean
]

{ #category : 'converting' }
DecimalInfinity >> asDecimalIn: aDecimalContext [

	^ self
]

{ #category : 'comparing' }
DecimalInfinity >> hash [
	"The infinity of Float is equal to me."

	^ (negative
		   ifTrue: [ Float negativeInfinity ]
		   ifFalse: [ Float infinity ]) hash
]

{ #category : 'testing' }
DecimalInfinity >> isInfinite [

	^ true
]

{ #category : 'private' }
DecimalInfinity >> orderFrom: aDecimal [

	^ (aDecimal isInfinite and: [ aDecimal isSigned = negative ])
		  ifTrue: [ 0 ]
		  ifFalse: [ self signOfOne ]
]

{ #category : 'printing' }
DecimalInfinity >> printOn: aStream engineering: aBoolean [

	negative ifTrue: [ aStream nextPut: $- ].
	aStream nextPutAll: 'Infinity'
]

{ #category : 'initialization' }
DecimalInfinity >> setNegative: aBoolean [

	negative := aBoolean
]
