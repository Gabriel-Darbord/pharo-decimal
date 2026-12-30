"
I read a decimal number from a stream of characters, in the form that the General Decimal Arithmetic specification calls a numeric string: `-12.50`, `1.25E+3`, `Infinity`, `NaN`, `sNaN123`. Upper and lower case are the same.

I keep every digit, and take as many characters as make a number. What comes after stays in the stream.

	(DecimalReader on: '12.50 EUR' readStream) next.   ""12.50""

I answer nil when no number begins there, and then the stream is where it was.
"
Class {
	#name : 'DecimalReader',
	#superclass : 'Object',
	#instVars : [
		'stream'
	],
	#category : 'Decimal-Numbers',
	#package : 'Decimal',
	#tag : 'Numbers'
}

{ #category : 'instance creation' }
DecimalReader class >> on: aStream [

	^ self new setStream: aStream
]

{ #category : 'private' }
DecimalReader >> integerFrom: digits [
	"Take the digits in groups that fit in a SmallInteger, and split a long row in halves, because adding digits one after the other to a large integer takes a time that grows with the square of their number."

	| half |
	digits size > 18 ifFalse: [ ^ digits inject: 0 into: [ :sum :each | sum * 10 + each asciiValue - 48 ] ].
	half := digits size > 36
		        ifTrue: [ digits size // 2 ]
		        ifFalse: [ 18 ].
	^ (self integerFrom: (digits first: digits size - half)) * (DecimalDigits tenTo: half) + (self integerFrom: (digits last: half))
]

{ #category : 'reading' }
DecimalReader >> next [
	"Answer the number that begins here, or nil."

	| start negative |
	start := stream position.
	negative := stream peekFor: $-.
	negative ifFalse: [ stream peekFor: $+ ].
	^ (self nextFinite: negative) ifNil: [
			  (self nextSpecial: negative) ifNil: [
					  stream position: start.
					  nil ] ]
]

{ #category : 'reading' }
DecimalReader >> nextAfter: anInteger negative: aBoolean exponent: aBlock [
	"Answer the number whose integer part is anInteger, which the reader of a longer text has read, with its sign in aBoolean. It is an integer when neither a point nor an exponent comes next. aBlock reads the exponent after its letter, because each format has its own rules for it.
	I never go back in the stream, so it need not understand position:. Its digits are those of Character>>isDigit, as in the readers of JSON."

	| digits exponent |
	digits := (stream peekFor: $.) ifTrue: [ self nextFraction ].
	exponent := ((stream peekFor: $e) or: [ stream peekFor: $E ]) ifTrue: [ aBlock value ].
	(digits isNil and: [ exponent isNil ]) ifTrue: [
			^ aBoolean
				  ifTrue: [ anInteger negated ]
				  ifFalse: [ anInteger ] ].
	digits ifNil: [ digits := '' ].
	^ DecimalFinite
		  negative: aBoolean
		  coefficient: anInteger * (DecimalDigits tenTo: digits size) + (self integerFrom: digits)
		  exponent: (exponent ifNil: [ 0 ]) - digits size
]

{ #category : 'private' }
DecimalReader >> nextDigitsOn: aStream [
	"Answer how many digits I copy."

	| count character |
	count := 0.
	[ (character := stream peek) isNotNil and: [ character between: $0 and: $9 ] ] whileTrue: [
			aStream nextPut: stream next.
			count := count + 1 ].
	^ count
]

{ #category : 'private' }
DecimalReader >> nextExponent [
	"Answer 0, and leave the stream where it is, when no exponent comes next."

	| start negative digits |
	start := stream position.
	(self nextWord: 'e') ifFalse: [ ^ 0 ].
	negative := stream peekFor: $-.
	negative ifFalse: [ stream peekFor: $+ ].
	digits := WriteStream on: (String new: 12).
	(self nextDigitsOn: digits) = 0 ifTrue: [
			stream position: start.
			^ 0 ].
	^ negative
		  ifTrue: [ (self integerFrom: digits contents) negated ]
		  ifFalse: [ self integerFrom: digits contents ]
]

{ #category : 'private' }
DecimalReader >> nextFinite: aBoolean [

	| start digits whole fraction |
	start := stream position.
	digits := WriteStream on: (String new: 40).
	whole := self nextDigitsOn: digits.
	fraction := (stream peekFor: $.)
		            ifTrue: [ self nextDigitsOn: digits ]
		            ifFalse: [ 0 ].
	whole + fraction = 0 ifTrue: [
			stream position: start.
			^ nil ].
	^ DecimalFinite negative: aBoolean coefficient: (self integerFrom: digits contents) exponent: self nextExponent - fraction
]

{ #category : 'private' }
DecimalReader >> nextFraction [
	"Answer the digits that come next, maybe none."

	^ String streamContents: [ :digits |
		  [ stream atEnd not and: [ stream peek isDigit ] ] whileTrue: [ digits nextPut: (Character digitValue: stream next digitValue) ] ]
]

{ #category : 'private' }
DecimalReader >> nextPayload [

	| digits |
	digits := WriteStream on: (String new: 12).
	^ (self nextDigitsOn: digits) = 0
		  ifTrue: [ 0 ]
		  ifFalse: [ self integerFrom: digits contents ]
]

{ #category : 'private' }
DecimalReader >> nextSpecial: aBoolean [

	(self nextWord: 'inf') ifTrue: [
			self nextWord: 'inity'.
			^ DecimalInfinity negative: aBoolean ].
	(self nextWord: 'nan') ifTrue: [ ^ DecimalNaN negative: aBoolean signaling: false payload: self nextPayload ].
	(self nextWord: 'snan') ifTrue: [ ^ DecimalNaN negative: aBoolean signaling: true payload: self nextPayload ].
	^ nil
]

{ #category : 'private' }
DecimalReader >> nextWord: aString [
	"Skip aString, in any case, and answer true when it comes next."

	| start |
	start := stream position.
	aString do: [ :each |
			(stream atEnd not and: [ stream next asLowercase = each ]) ifFalse: [
					stream position: start.
					^ false ] ].
	^ true
]

{ #category : 'initialization' }
DecimalReader >> setStream: aStream [

	stream := aStream
]
