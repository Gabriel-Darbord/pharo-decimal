"
I write decimal numbers as the bytes of a format of IEEE 754, and read them. My formats have 32, 64 or 128 bits, for 7, 16 or 34 digits.

IEEE 754 has two encodings of the digits. The packed one keeps three digits in ten bits; IBM uses it. The binary one keeps them as one integer; Intel and MongoDB use it. The bytes do not tell which of the two they are, so the reader has to know.

	((DecimalFormat packed: 32) encode: '-7.50' asDecimal) hex.   ""'a23003d0'""
	((DecimalFormat binary: 32) encode: '-7.50' asDecimal) hex.   ""'b18002ee'""
	(DecimalFormat binary: 32) decode: #[ 177 128 2 238 ].   ""-7.50""

The first byte has the sign. For the other order of bytes, that of most processors and of MongoDB:

	((DecimalFormat binary: 32) littleEndian encode: '-7.50' asDecimal) hex.   ""'ee0280b1'""

A number that does not fit is rounded as the context of the process says, and that context gets the signals. Trap #inexact there to refuse such a number.

Bytes that the standard calls not canonical are read as it asks: an integer with too many digits is zero, for instance. I never write them.

A format has these parts: the sign, five bits that say whether the number is finite and begin the exponent and the digits, the rest of the exponent, and the rest of the digits.
"
Class {
	#name : 'DecimalFormat',
	#superclass : 'Object',
	#instVars : [
		'width',
		'context',
		'isLittleEndian'
	],
	#category : 'Decimal-Formats',
	#package : 'Decimal',
	#tag : 'Formats'
}

{ #category : 'instance creation' }
DecimalFormat class >> binary: anInteger [
	"Answer the format of 32, 64 or 128 bits that has its digits as a binary integer."

	^ DecimalBinaryFormat width: anInteger
]

{ #category : 'instance creation' }
DecimalFormat class >> packed: anInteger [
	"Answer the format of 32, 64 or 128 bits that packs three digits in ten bits."

	^ DecimalPackedFormat width: anInteger
]

{ #category : 'instance creation' }
DecimalFormat class >> width: anInteger [

	(#( 32 64 128 ) includes: anInteger) ifFalse: [ self error: 'A format has 32, 64 or 128 bits' ].
	^ self new setWidth: anInteger
]

{ #category : 'accessing' }
DecimalFormat >> context [
	"Answer a new context whose results all fit in me."

	^ context copy
]

{ #category : 'encoding' }
DecimalFormat >> decode: aByteArray [
	"Answer the number that the bytes stand for. No digit is lost, and there is no signal."

	| word negative kind |
	aByteArray size * 8 = width ifFalse: [ ^ self error: ('A number of this format has {1} bytes' format: { (width // 8) }) ].
	word := (isLittleEndian
		         ifTrue: [ aByteArray reversed ]
		         ifFalse: [ aByteArray ]) asInteger.
	negative := (word bitAt: width) = 1.
	kind := (word bitShift: 6 - width) bitAnd: 31.
	kind = 30 ifTrue: [ ^ DecimalInfinity negative: negative ].
	kind = 31 ifTrue: [ ^ DecimalNaN negative: negative signaling: (word bitAt: width - 6) = 1 payload: (self payloadIn: word) ].
	^ self finiteNegative: negative kind: kind word: word
]

{ #category : 'encoding' }
DecimalFormat >> encode: aDecimal [
	"Answer the bytes of aDecimal. When it does not fit, it is rounded and the current context gets the signals."

	^ self encode: aDecimal in: DecimalContext current
]

{ #category : 'encoding' }
DecimalFormat >> encode: aDecimal in: aDecimalContext [
	"Answer the bytes of aDecimal. When it does not fit, it is rounded as aDecimalContext says, and that context gets the signals. Its precision and its limits are not used: I have my own."

	| bytes |
	bytes := ((aDecimal asDecimalOperand fitting: context in: aDecimalContext) wordIn: self) asByteArrayOfSize: width // 8.
	^ isLittleEndian
		  ifTrue: [ bytes reversed ]
		  ifFalse: [ bytes ]
]

{ #category : 'private' }
DecimalFormat >> finiteNegative: aBoolean kind: anInteger word: aWord [

	^ self subclassResponsibility
]

{ #category : 'private' }
DecimalFormat >> infinityWordNegative: aBoolean [

	^ self signed: aBoolean word: (30 bitShift: width - 6)
]

{ #category : 'initialization' }
DecimalFormat >> initialize [

	super initialize.
	isLittleEndian := false
]

{ #category : 'converting' }
DecimalFormat >> littleEndian [
	"Answer the same format with the order of its bytes turned round, the sign in the last one."

	^ self copy setLittleEndian
]

{ #category : 'private' }
DecimalFormat >> nanWordNegative: aBoolean signaling: isSignaling payload: anInteger [

	^ self signed: aBoolean word: ((62 + isSignaling asBit bitShift: width - 7) bitOr: (self trailingBits: anInteger))
]

{ #category : 'private' }
DecimalFormat >> payloadIn: anInteger [

	| payload |
	payload := self trailingDigits: (anInteger bitAnd: (1 bitShift: self trailingWidth) - 1).
	^ (context holdsPayload: payload)
		  ifTrue: [ payload ]
		  ifFalse: [ 0 ]
]

{ #category : 'printing' }
DecimalFormat >> printOn: aStream [

	aStream
		nextPutAll: self class name;
		space;
		print: width;
		nextPutAll: ' bits'.
	isLittleEndian ifTrue: [ aStream nextPutAll: ', little endian' ]
]

{ #category : 'private' }
DecimalFormat >> setLittleEndian [

	isLittleEndian := true
]

{ #category : 'initialization' }
DecimalFormat >> setWidth: anInteger [

	width := anInteger.
	context := DecimalContext precision: width * 9 // 32 - 2 maximumExponent: (3 bitShift: width // 16 + 3)
]

{ #category : 'private' }
DecimalFormat >> signed: aBoolean word: anInteger [

	^ aBoolean
		  ifTrue: [ anInteger bitOr: (1 bitShift: width - 1) ]
		  ifFalse: [ anInteger ]
]

{ #category : 'private' }
DecimalFormat >> trailingBits: anInteger [
	"Answer how the digits after the first one are written."

	^ self subclassResponsibility
]

{ #category : 'private' }
DecimalFormat >> trailingDigits: anInteger [
	"Answer the number that the last bits stand for."

	^ self subclassResponsibility
]

{ #category : 'private' }
DecimalFormat >> trailingWidth [
	"Answer how many bits the digits after the first one have."

	^ width * 15 // 16 - 10
]

{ #category : 'accessing' }
DecimalFormat >> width [
	"Answer how many bits I have."

	^ width
]

{ #category : 'private' }
DecimalFormat >> wordNegative: aBoolean coefficient: anInteger exponent: anotherInteger [

	^ self signed: aBoolean word: (self wordOfCoefficient: anInteger biasedExponent: anotherInteger - context tinyExponent)
]

{ #category : 'private' }
DecimalFormat >> wordOfCoefficient: anInteger biasedExponent: anotherInteger [

	^ self subclassResponsibility
]
