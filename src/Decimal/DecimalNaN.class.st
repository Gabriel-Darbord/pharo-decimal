"
I stand for something that is not a number. A quiet NaN is the result of an invalid operation, when the context does not raise an error for it, and every operation on it answers it again. A signaling NaN makes every operation on it invalid.

My payload is a number that can tell where I come from. It goes along with me from one operation to the next.

	(Decimal nanWithPayload: 12) + 1.   ""NaN12""
	Decimal nan = Decimal nan.   ""false""
	(DecimalContext extendedDefault: 9) during: [ 'sNaN7' asDecimal + 1 ].   ""NaN7""
"
Class {
	#name : 'DecimalNaN',
	#superclass : 'Decimal',
	#instVars : [
		'signaling',
		'payload'
	],
	#category : 'Decimal-Numbers',
	#package : 'Decimal',
	#tag : 'Numbers'
}

{ #category : 'instance creation' }
DecimalNaN class >> negative: aBoolean signaling: anotherBoolean payload: anInteger [

	^ self basicNew setNegative: aBoolean signaling: anotherBoolean payload: anInteger
]

{ #category : 'converting' }
DecimalNaN >> asDecimalIn: aDecimalContext [
	"A payload with more digits than the precision has no place in the result."

	^ (aDecimalContext holdsPayload: payload)
		  ifTrue: [ self ]
		  ifFalse: [ aDecimalContext invalid: 'The payload of the NaN has too many digits' ]
]

{ #category : 'converting' }
DecimalNaN >> asFloat [

	^ Float nan
]

{ #category : 'comparing' }
DecimalNaN >> hash [

	^ payload hash bitXor: signaling hash
]

{ #category : 'private' }
DecimalNaN >> in: aDecimalContext do: aBlock [

	^ aDecimalContext resultForNaN: self
]

{ #category : 'testing' }
DecimalNaN >> isNaN [

	^ true
]

{ #category : 'testing' }
DecimalNaN >> isQuietNaN [

	^ signaling not
]

{ #category : 'testing' }
DecimalNaN >> isSignalingNaN [

	^ signaling
]

{ #category : 'private' }
DecimalNaN >> magnitudeTotalOrderFrom: aDecimalNaN [

	^ payload - aDecimalNaN payload
]

{ #category : 'private' }
DecimalNaN >> nanWith: aDecimal [
	"A signaling NaN goes before a quiet one, and else the first operand goes before the second."

	^ (signaling not and: [ aDecimal isSignalingNaN ])
		  ifTrue: [ aDecimal ]
		  ifFalse: [ self ]
]

{ #category : 'testing' }
DecimalNaN >> numberClassIn: aDecimalContext [

	^ signaling
		  ifTrue: [ 'sNaN' ]
		  ifFalse: [ 'NaN' ]
]

{ #category : 'accessing' }
DecimalNaN >> payload [
	"Answer the number that tells more about where I come from, or 0."

	^ payload
]

{ #category : 'printing' }
DecimalNaN >> printOn: aStream engineering: aBoolean [

	negative ifTrue: [ aStream nextPut: $- ].
	aStream nextPutAll: (signaling
			 ifTrue: [ 'sNaN' ]
			 ifFalse: [ 'NaN' ]).
	payload = 0 ifFalse: [ aStream print: payload ]
]

{ #category : 'private' }
DecimalNaN >> quantumKey [

	^ #nan
]

{ #category : 'private' }
DecimalNaN >> rankInTotalOrder [

	^ signaling
		  ifTrue: [ 1 ]
		  ifFalse: [ 2 ]
]

{ #category : 'initialization' }
DecimalNaN >> setNegative: aBoolean signaling: anotherBoolean payload: anInteger [

	negative := aBoolean.
	signaling := anotherBoolean.
	payload := anInteger
]

{ #category : 'testing' }
DecimalNaN >> sign [
	"A NaN is neither more nor less than zero."

	^ 0
]

{ #category : 'private' }
DecimalNaN >> withSign: aBoolean [

	^ self class negative: aBoolean signaling: signaling payload: payload
]

{ #category : 'private' }
DecimalNaN >> wordIn: aDecimalFormat [

	^ aDecimalFormat nanWordNegative: negative signaling: signaling payload: payload
]
