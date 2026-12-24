"
I am a decimal floating-point number, as the General Decimal Arithmetic specification and IEEE 754 define it: a sign, some decimal digits and an exponent of ten.

I keep the digits that a person writes, and `0.1` is exactly one tenth.

	'1.20' asDecimal.   ""1.20""
	'1.20' asDecimal = '1.2' asDecimal.   ""true""
	'19.99' asDecimal * '1.055' asDecimal roundedTo: 2 mode: #halfEven.   ""21.09""
	1 asDecimal / 3.   ""0.3333333333333333333333333333333333""

A result has as many digits as the context of the process allows. See `DecimalContext`. Every operation of the specification also takes a context as its last argument.

	1 asDecimal divide: 3 in: (DecimalContext precision: 5).   ""0.33333""

I never change. My subclasses are the finite numbers, the infinities and the values that are not a number.
"
Class {
	#name : 'Decimal',
	#superclass : 'Number',
	#instVars : [
		'negative'
	],
	#category : 'Decimal-Numbers',
	#package : 'Decimal',
	#tag : 'Numbers'
}

{ #category : 'instance creation' }
Decimal class >> coefficient: anInteger exponent: anotherInteger [
	"Answer anInteger times ten to the power of anotherInteger. No digit is lost, whatever the context."

	^ DecimalFinite negative: anInteger < 0 coefficient: anInteger abs exponent: anotherInteger
]

{ #category : 'instance creation' }
Decimal class >> fromString: aString [
	"Answer the number that aString is the text of, with all its digits, whatever the precision of the context. Another text is an invalid operation."

	^ (self readWhole: aString) ifNil: [ DecimalContext current invalid: 'Not the text of a decimal number: ' , aString printString ]
]

{ #category : 'instance creation' }
Decimal class >> fromString: aString in: aDecimalContext [
	"Answer the number that aString is the text of, rounded as aDecimalContext asks. The specification calls this conversion to-number."

	^ (self readWhole: aString)
		  ifNil: [ aDecimalContext invalid: 'Not the text of a decimal number: ' , aString printString ]
		  ifNotNil: [ :number | number asDecimalIn: aDecimalContext ]
]

{ #category : 'constants' }
Decimal class >> infinity [

	^ DecimalInfinity negative: false
]

{ #category : 'constants' }
Decimal class >> nan [
	"Answer the quiet NaN, which stands for a result that is not a number. An operation on it answers it again."

	^ self nanWithPayload: 0
]

{ #category : 'constants' }
Decimal class >> nanWithPayload: anInteger [

	^ DecimalNaN negative: false signaling: false payload: anInteger
]

{ #category : 'constants' }
Decimal class >> negativeInfinity [

	^ DecimalInfinity negative: true
]

{ #category : 'constants' }
Decimal class >> negativeZero [

	^ DecimalFinite negative: true coefficient: 0 exponent: 0
]

{ #category : 'constants' }
Decimal class >> one [

	^ DecimalFinite negative: false coefficient: 1 exponent: 0
]

{ #category : 'instance creation' }
Decimal class >> readFrom: aStringOrStream [
	"Answer the number that begins in the stream, and leave there what comes after it. When no number begins there, it is an invalid operation."

	^ self readFrom: aStringOrStream ifFail: [ DecimalContext current invalid: 'No decimal number begins here' ]
]

{ #category : 'instance creation' }
Decimal class >> readFrom: aStringOrStream ifFail: aBlock [

	| stream |
	stream := aStringOrStream isStream
		          ifTrue: [ aStringOrStream ]
		          ifFalse: [ aStringOrStream readStream ].
	^ (DecimalReader on: stream) next ifNil: aBlock
]

{ #category : 'private' }
Decimal class >> readWhole: aString [

	| stream number |
	stream := aString readStream.
	number := (DecimalReader on: stream) next.
	^ stream atEnd ifTrue: [ number ]
]

{ #category : 'constants' }
Decimal class >> signalingNaN [
	"Answer the NaN that makes every operation on it invalid, for a value that must not be used, such as one not filled in."

	^ DecimalNaN negative: false signaling: true payload: 0
]

{ #category : 'constants' }
Decimal class >> zero [

	^ DecimalFinite negative: false coefficient: 0 exponent: 0
]

{ #category : 'comparing' }
Decimal >> < aNumber [
	"To compare with a NaN is an invalid operation."

	^ (aNumber isNumber and: [ aNumber isDecimal ])
		  ifTrue: [ (self isOrderedWith: aNumber) and: [ (self orderFrom: aNumber) < 0 ] ]
		  ifFalse: [ self adapt: aNumber andCompare: #< ]
]

{ #category : 'comparing' }
Decimal >> <= aNumber [

	^ (aNumber isNumber and: [ aNumber isDecimal ])
		  ifTrue: [ (self isOrderedWith: aNumber) and: [ (self orderFrom: aNumber) <= 0 ] ]
		  ifFalse: [ self adapt: aNumber andCompare: #'<=' ]
]

{ #category : 'comparing' }
Decimal >> = aNumber [
	"Compare the values: 1.20 and 1.2 are equal. A NaN is equal to nothing, itself included."

	aNumber isNumber ifFalse: [ ^ false ].
	^ aNumber isDecimal
		  ifTrue: [ (self isComparableTo: aNumber) and: [ (self orderFrom: aNumber) = 0 ] ]
		  ifFalse: [ aNumber adaptToDecimal: self andCompare: #= ]
]

{ #category : 'comparing' }
Decimal >> > aNumber [

	^ (aNumber isNumber and: [ aNumber isDecimal ])
		  ifTrue: [ (self isOrderedWith: aNumber) and: [ (self orderFrom: aNumber) > 0 ] ]
		  ifFalse: [ self adapt: aNumber andCompare: #> ]
]

{ #category : 'comparing' }
Decimal >> >= aNumber [

	^ (aNumber isNumber and: [ aNumber isDecimal ])
		  ifTrue: [ (self isOrderedWith: aNumber) and: [ (self orderFrom: aNumber) >= 0 ] ]
		  ifFalse: [ self adapt: aNumber andCompare: #'>=' ]
]

{ #category : 'private' }
Decimal >> adapt: anObject andCompare: aSymbol [

	^ anObject isNumber
		  ifTrue: [ anObject adaptToDecimal: self andCompare: aSymbol ]
		  ifFalse: [ anObject adaptToNumber: self andSend: aSymbol ]
]

{ #category : 'converting' }
Decimal >> asDecimal [

	^ self
]

{ #category : 'converting' }
Decimal >> asDecimalIn: aDecimalContext [
	"Answer myself, rounded as aDecimalContext asks."

	^ self subclassResponsibility
]

{ #category : 'printing' }
Decimal >> engineeringString [
	"Answer my text in engineering notation, where the exponent is a multiple of three: 12.5E+3 rather than 1.25E+4."

	^ String streamContents: [ :stream | self printOn: stream engineering: true ]
]

{ #category : 'comparing' }
Decimal >> hash [
	"Equal numbers have the same hash, also those of the other classes."

	^ self subclassResponsibility
]

{ #category : 'private' }
Decimal >> isComparableTo: aDecimal [
	"Tell whether neither of us is a NaN. A signaling one makes the comparison an invalid operation."

	^ (self nanWith: aDecimal) ifNil: [ true ] ifNotNil: [ :nan |
			  nan isSignalingNaN ifTrue: [ DecimalContext current resultForNaN: nan ].
			  false ]
]

{ #category : 'testing' }
Decimal >> isDecimal [

	^ true
]

{ #category : 'testing' }
Decimal >> isFinite [

	^ false
]

{ #category : 'testing' }
Decimal >> isInfinite [

	^ false
]

{ #category : 'testing' }
Decimal >> isLiteral [

	^ false
]

{ #category : 'testing' }
Decimal >> isNaN [
	"Tell whether I am a NaN, quiet or signaling."

	^ false
]

{ #category : 'private' }
Decimal >> isOrderedWith: aDecimal [
	"Tell whether neither of us is a NaN, which makes the comparison an invalid operation."

	^ (self nanWith: aDecimal) ifNil: [ true ] ifNotNil: [
			  DecimalContext current invalid: 'A NaN is neither less nor more than a number'.
			  false ]
]

{ #category : 'testing' }
Decimal >> isQuietNaN [

	^ false
]

{ #category : 'testing' }
Decimal >> isSelfEvaluating [
	"My text alone would be read as a Float."

	^ false
]

{ #category : 'testing' }
Decimal >> isSignalingNaN [

	^ false
]

{ #category : 'testing' }
Decimal >> isSigned [
	"Tell whether I have a minus sign, which a zero and a NaN can have too."

	^ negative
]

{ #category : 'testing' }
Decimal >> isZero [

	^ false
]

{ #category : 'private' }
Decimal >> nanWith: aDecimal [
	"Answer the NaN that an operation on both of us gives, or nil when neither of us is one."

	^ aDecimal isNaN ifTrue: [ aDecimal ]
]

{ #category : 'private' }
Decimal >> orderFrom: aDecimal [
	"Answer -1, 0 or 1 when I am less than, equal to or more than aDecimal. Neither of us is a NaN."

	^ self subclassResponsibility
]

{ #category : 'printing' }
Decimal >> printOn: aStream [
	"Write me in scientific notation, which the specification calls to-scientific-string. Reading the text gives me again, with the same digits."

	self printOn: aStream engineering: false
]

{ #category : 'printing' }
Decimal >> printOn: aStream base: anInteger [

	anInteger = 10 ifFalse: [ ^ self error: 'A decimal number has a text in base 10 only' ].
	self printOn: aStream
]

{ #category : 'printing' }
Decimal >> printOn: aStream engineering: aBoolean [

	self subclassResponsibility
]

{ #category : 'printing' }
Decimal >> printString: anInteger [

	^ String streamContents: [ :stream | self printOn: stream base: anInteger ]
]

{ #category : 'printing' }
Decimal >> scientificString [
	"Answer my text in scientific notation, the same as printString."

	^ String streamContents: [ :stream | self printOn: stream engineering: false ]
]

{ #category : 'private' }
Decimal >> signOfOne [

	^ negative
		  ifTrue: [ -1 ]
		  ifFalse: [ 1 ]
]

{ #category : 'printing' }
Decimal >> storeOn: aStream [

	aStream
		print: self printString;
		nextPutAll: ' asDecimal'
]

{ #category : 'printing' }
Decimal >> storeOn: aStream base: anInteger [

	self storeOn: aStream
]

{ #category : 'printing' }
Decimal >> storeStringBase: anInteger [

	^ self storeString
]
