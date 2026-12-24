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

{ #category : 'converting' }
DecimalInfinity >> asFloat [

	^ negative
		  ifTrue: [ Float negativeInfinity ]
		  ifFalse: [ Float infinity ]
]

{ #category : 'private' }
DecimalInfinity >> decimalLogarithmIn: aDecimalContext [

	^ self
]

{ #category : 'private' }
DecimalInfinity >> exactProductWith: aDecimal [
	"Answer nil when aDecimal is zero."

	^ aDecimal isZero ifFalse: [ self withSign: negative ~= aDecimal isSigned ]
]

{ #category : 'private' }
DecimalInfinity >> exponentialIn: aDecimalContext [

	^ negative
		  ifTrue: [ Decimal zero ]
		  ifFalse: [ self ]
]

{ #category : 'comparing' }
DecimalInfinity >> hash [
	"The infinity of Float is equal to me."

	^ (negative
		   ifTrue: [ Float negativeInfinity ]
		   ifFalse: [ Float infinity ]) hash
]

{ #category : 'private' }
DecimalInfinity >> integralIn: aDecimalContext signaling: aBoolean [

	^ self
]

{ #category : 'testing' }
DecimalInfinity >> isInfinite [

	^ true
]

{ #category : 'private' }
DecimalInfinity >> leadingExponentIn: aDecimalContext [

	^ self withSign: false
]

{ #category : 'private' }
DecimalInfinity >> magnitudeRaisedTo: aDecimal negative: aBoolean in: aDecimalContext [

	^ aDecimal isSigned
		  ifTrue: [ DecimalFinite negative: aBoolean coefficient: 0 exponent: 0 ]
		  ifFalse: [ self withSign: aBoolean ]
]

{ #category : 'private' }
DecimalInfinity >> magnitudeTotalOrderFrom: aDecimal [

	^ aDecimal isInfinite
		  ifTrue: [ 0 ]
		  ifFalse: [ 1 ]
]

{ #category : 'private' }
DecimalInfinity >> naturalLogarithmIn: aDecimalContext [

	^ self
]

{ #category : 'private' }
DecimalInfinity >> nearRemainderBy: aDecimal in: aDecimalContext [

	^ self remainderBy: aDecimal in: aDecimalContext
]

{ #category : 'testing' }
DecimalInfinity >> numberClassIn: aDecimalContext [

	^ negative
		  ifTrue: [ '-Infinity' ]
		  ifFalse: [ '+Infinity' ]
]

{ #category : 'private' }
DecimalInfinity >> orderFrom: aDecimal [

	^ (aDecimal isInfinite and: [ aDecimal isSigned = negative ])
		  ifTrue: [ 0 ]
		  ifFalse: [ self signOfOne ]
]

{ #category : 'private' }
DecimalInfinity >> orderFromFraction: aFraction [

	^ self signOfOne
]

{ #category : 'private' }
DecimalInfinity >> over: aDecimal in: aDecimalContext [

	^ aDecimal isInfinite
		  ifTrue: [ aDecimalContext invalid: 'Infinity divided by infinity' ]
		  ifFalse: [ self withSign: negative ~= aDecimal isSigned ]
]

{ #category : 'private' }
DecimalInfinity >> plus: aDecimal negative: aBoolean in: aDecimalContext [

	^ (aDecimal isInfinite and: [ negative ~= aBoolean ])
		  ifTrue: [ aDecimalContext invalid: 'Infinity minus infinity' ]
		  ifFalse: [ self ]
]

{ #category : 'private' }
DecimalInfinity >> plus: anInteger over: aDivisor in: aDecimalContext [

	^ self
]

{ #category : 'private' }
DecimalInfinity >> positiveSquareRootIn: aDecimalContext [

	^ self
]

{ #category : 'printing' }
DecimalInfinity >> printOn: aStream engineering: aBoolean [

	negative ifTrue: [ aStream nextPut: $- ].
	aStream nextPutAll: 'Infinity'
]

{ #category : 'private' }
DecimalInfinity >> quantizeLike: aDecimal in: aDecimalContext [

	^ aDecimal isInfinite
		  ifTrue: [ self ]
		  ifFalse: [ aDecimalContext invalid: 'An infinity has no exponent to change' ]
]

{ #category : 'private' }
DecimalInfinity >> quantizeTo: anInteger rounding: aDecimalRounding in: aDecimalContext [

	^ aDecimalContext invalid: 'An infinity has no digits after the point'
]

{ #category : 'private' }
DecimalInfinity >> quantumKey [

	^ #infinity
]

{ #category : 'private' }
DecimalInfinity >> remainderBy: aDecimal in: aDecimalContext [

	^ aDecimalContext invalid: 'An infinity has no remainder'
]

{ #category : 'private' }
DecimalInfinity >> rotatedBy: anInteger precision: anotherInteger [

	^ self
]

{ #category : 'private' }
DecimalInfinity >> scaledBy: anInteger in: aDecimalContext [

	^ self
]

{ #category : 'initialization' }
DecimalInfinity >> setNegative: aBoolean [

	negative := aBoolean
]

{ #category : 'private' }
DecimalInfinity >> shiftedBy: anInteger precision: anotherInteger [

	^ self
]

{ #category : 'testing' }
DecimalInfinity >> sign [

	^ self signOfOne
]

{ #category : 'private' }
DecimalInfinity >> signed: aBoolean in: aDecimalContext [

	^ self withSign: aBoolean
]

{ #category : 'private' }
DecimalInfinity >> times: aDecimal in: aDecimalContext [

	^ (self exactProductWith: aDecimal) ifNil: [ aDecimalContext invalid: 'Infinity times zero' ]
]

{ #category : 'private' }
DecimalInfinity >> wholeQuotientBy: aDecimal in: aDecimalContext [

	^ self over: aDecimal in: aDecimalContext
]

{ #category : 'private' }
DecimalInfinity >> withSign: aBoolean [

	^ self class negative: aBoolean
]

{ #category : 'private' }
DecimalInfinity >> withoutTrailingZerosIn: aDecimalContext [

	^ self
]

{ #category : 'private' }
DecimalInfinity >> withoutTrailingZerosUpTo: anInteger [

	^ self
]

{ #category : 'private' }
DecimalInfinity >> wordIn: aDecimalFormat [

	^ aDecimalFormat infinityWordNegative: negative
]
