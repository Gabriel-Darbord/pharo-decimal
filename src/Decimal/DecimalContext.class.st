"
I hold what the result of an operation on decimal numbers depends on, besides its operands.

- `precision`: how many digits a result has at most. A new context has 34, like the format of 128 bits.
- `rounding`: how a result with more digits is rounded. #halfEven in a new context; DecimalRounding lists the others.
- `maximumExponent` and `minimumExponent`: the limits of the exponent, as it is in scientific notation: 1.23E+5 has 5. A new context has 999999999 and -999999999.
- `clamp`: whether the exponent must also fit the formats of IEEE 754, which adds zeros to some large numbers.
- `traps`: the signals that raise an error. The others are only remembered. A new context traps #invalidOperation, #divisionByZero and #overflow.

And I remember in `signaled` which signals the operations gave since I was made or asked to forget them.

Each process of Pharo has its own context, which its operations use:

	(DecimalContext precision: 5) during: [ 1 asDecimal / 3 ].   ""0.33333""
	(DecimalContext precision: 5) during: [ :context | 1 asDecimal / 3. context signals ].   ""#(#inexact #rounded)""

`during:` runs the block with a copy of me, so I can be kept and used by several processes. An operation can also be given its context, which then remembers its signals. Do not share such a context between processes:

	1 asDecimal divide: 3 in: (DecimalContext precision: 5 rounding: #up).   ""0.33334""
"
Class {
	#name : 'DecimalContext',
	#superclass : 'Object',
	#instVars : [
		'precision',
		'rounding',
		'maximumExponent',
		'minimumExponent',
		'clamp',
		'traps',
		'signaled'
	],
	#classVars : [
		'Clamped',
		'Default',
		'DivisionByZero',
		'Inexact',
		'InvalidOperation',
		'Overflow',
		'Rounded',
		'SignalClasses',
		'Subnormal',
		'Underflow'
	],
	#category : 'Decimal-Context',
	#package : 'Decimal',
	#tag : 'Context'
}

{ #category : 'instance creation' }
DecimalContext class >> basicDefault [
	"Answer the context that the specification calls basic, which raises an error for whatever is likely to be a mistake."

	^ (self precision: 9 rounding: #halfUp)
		  traps: #( #clamped #divisionByZero #invalidOperation #overflow #underflow );
		  yourself
]

{ #category : 'accessing' }
DecimalContext class >> current [
	"Answer the context of the active process. Its operations use it, and a change to it stays until the process ends or the block of during: does."

	^ DecimalContextVariable value
]

{ #category : 'accessing' }
DecimalContext class >> current: aDecimalContext [
	"Make a copy of aDecimalContext the context of the active process."

	DecimalContextVariable value: aDecimalContext copy clearSignals
]

{ #category : 'formats' }
DecimalContext class >> decimal128 [
	"Answer the context whose results fit in the format of 128 bits: 34 digits."

	^ self precision: 34 maximumExponent: 6144
]

{ #category : 'formats' }
DecimalContext class >> decimal32 [
	"Answer the context whose results fit in the format of 32 bits: 7 digits."

	^ self precision: 7 maximumExponent: 96
]

{ #category : 'formats' }
DecimalContext class >> decimal64 [
	"Answer the context whose results fit in the format of 64 bits: 16 digits."

	^ self precision: 16 maximumExponent: 384
]

{ #category : 'accessing' }
DecimalContext class >> default [
	"Answer a copy of the context that a process begins with."

	^ Default ifNil: [ self new ] ifNotNil: [ Default copy ]
]

{ #category : 'accessing' }
DecimalContext class >> default: aDecimalContext [
	"Change the context that a process begins with, or with nil, take the usual one again. The processes that have a context keep theirs."

	Default := aDecimalContext ifNotNil: [ aDecimalContext copy clearSignals ]
]

{ #category : 'instance creation' }
DecimalContext class >> extendedDefault: anInteger [
	"Answer the context that the specification calls extended, with anInteger as precision. It raises no error, as IEEE 754 asks."

	^ (self precision: anInteger)
		  traps: #(  );
		  yourself
]

{ #category : 'class initialization' }
DecimalContext class >> initialize [
	"The signals are bits of an integer. A higher bit has precedence: when an operation gives several signals that are trapped, the highest is raised."

	Clamped := 1.
	Rounded := 2.
	Inexact := 4.
	Subnormal := 8.
	Underflow := 16.
	Overflow := 32.
	DivisionByZero := 64.
	InvalidOperation := 128.
	SignalClasses := {
		                 DecimalClamped.
		                 DecimalRounded.
		                 DecimalInexact.
		                 DecimalSubnormal.
		                 DecimalUnderflow.
		                 DecimalOverflow.
		                 DecimalDivisionByZero.
		                 DecimalInvalidOperation }
]

{ #category : 'private' }
DecimalContext class >> maskOf: aSymbol [

	SignalClasses doWithIndex: [ :each :index | each signalName = aSymbol ifTrue: [ ^ 1 bitShift: index - 1 ] ].
	^ self error: 'There is no signal ' , aSymbol printString
]

{ #category : 'instance creation' }
DecimalContext class >> precision: anInteger [

	^ self new
		  precision: anInteger;
		  yourself
]

{ #category : 'private' }
DecimalContext class >> precision: anInteger maximumExponent: anotherInteger [
	"Answer the context of a format of IEEE 754, which raises no error."

	^ (self extendedDefault: anInteger)
		  maximumExponent: anotherInteger;
		  minimumExponent: 1 - anotherInteger;
		  clamp: true;
		  yourself
]

{ #category : 'instance creation' }
DecimalContext class >> precision: anInteger rounding: aSymbol [

	^ self new
		  precision: anInteger;
		  rounding: aSymbol;
		  yourself
]

{ #category : 'accessing' }
DecimalContext class >> signalNames [
	"Answer the names of the eight signals."

	^ SignalClasses collect: [ :each | each signalName ]
]

{ #category : 'accessing' }
DecimalContext >> clamp [

	^ clamp
]

{ #category : 'accessing' }
DecimalContext >> clamp: aBoolean [
	"Whether the exponent of the last digit is limited too, as in the formats of IEEE 754: a large number then gets zeros at its end."

	clamp := aBoolean
]

{ #category : 'signals' }
DecimalContext >> clearSignals [

	signaled := 0
]

{ #category : 'signaling' }
DecimalContext >> divisionByZeroOf: aDecimal result: anotherDecimal [

	signaled := signaled bitOr: DivisionByZero.
	^ (traps anyMask: DivisionByZero)
		  ifFalse: [ anotherDecimal ]
		  ifTrue: [
				  DecimalDivisionByZero new
					  context: self result: anotherDecimal;
					  dividend: aDecimal;
					  signal: 'Division by zero' ]
]

{ #category : 'evaluating' }
DecimalContext >> during: aBlock [
	"Run aBlock with a copy of me as the context of its process, and answer its value. The copy remembers the signals of the block, which may take it as an argument."

	| context |
	context := self copy clearSignals.
	^ DecimalContextVariable value: context during: [ aBlock cull: context ]
]

{ #category : 'signals' }
DecimalContext >> hasSignaled: aSymbol [

	^ signaled anyMask: (self class maskOf: aSymbol)
]

{ #category : 'results' }
DecimalContext >> holdsExponent: anInteger [
	"Tell whether a number whose first digit has this exponent is in my limits, and is not subnormal."

	^ anInteger between: minimumExponent and: maximumExponent
]

{ #category : 'results' }
DecimalContext >> holdsPayload: anInteger [
	"Tell whether a NaN with anInteger as payload fits in my precision. In the formats of IEEE 754 the first digit has no place in a NaN."

	^ anInteger < (DecimalDigits tenTo: self payloadDigits)
]

{ #category : 'traps' }
DecimalContext >> ignore: aSymbol [
	"Only remember the signal, and raise no error."

	traps := traps bitClear: (self class maskOf: aSymbol)
]

{ #category : 'results' }
DecimalContext >> inexactNegative: aBoolean coefficient: anInteger exponent: anotherInteger [
	"Answer the result of an operation that is always called inexact, even when no digit is lost. It gets one digit more than the precision, so that it is rounded."

	| silent digits zeros result signals |
	silent := self silentCopyRounding: self rounding.
	digits := DecimalDigits countIn: anInteger.
	zeros := precision + 1 - digits max: 0.
	result := silent negative: aBoolean coefficient: anInteger * (DecimalDigits tenTo: zeros) exponent: anotherInteger - zeros.
	signals := silent signalBits bitOr: Inexact + Rounded.
	(signals anyMask: Subnormal) ifTrue: [ signals := signals bitOr: Underflow ].
	^ self signal: signals text: 'A power that is not an integer is inexact' result: result
]

{ #category : 'initialization' }
DecimalContext >> initialize [

	super initialize.
	precision := 34.
	rounding := DecimalRounding named: #halfEven.
	maximumExponent := 999999999.
	minimumExponent := -999999999.
	clamp := false.
	traps := InvalidOperation + DivisionByZero + Overflow.
	signaled := 0
]

{ #category : 'signaling' }
DecimalContext >> invalid: aString [
	"Answer the NaN of an operation that has no result. aString says why."

	^ self signal: InvalidOperation text: aString result: (DecimalNaN negative: false signaling: false payload: 0)
]

{ #category : 'signaling' }
DecimalContext >> invalidForNaN: aDecimalNaN [

	^ self signal: InvalidOperation text: 'An operand is a NaN' result: (self quietNaN: aDecimalNaN)
]

{ #category : 'private' }
DecimalContext >> isUndecided: anInteger [
	"Tell whether a small error in anInteger could change how it is rounded. This is so when it ends in zeros, or in a five and zeros, after the precision."

	| excess |
	excess := (DecimalDigits countIn: anInteger) - precision - 1.
	^ excess < 0 or: [ anInteger \\ (5 * (DecimalDigits tenTo: excess)) = 0 ]
]

{ #category : 'results' }
DecimalContext >> largestFinite: aBoolean [
	"Answer the finite number farthest from zero, negative when aBoolean is true."

	^ DecimalFinite negative: aBoolean coefficient: (DecimalDigits tenTo: precision) - 1 exponent: self topExponent
]

{ #category : 'accessing' }
DecimalContext >> maximumExponent [

	^ maximumExponent
]

{ #category : 'accessing' }
DecimalContext >> maximumExponent: anInteger [
	"The largest exponent that a result has in scientific notation: 0 or more."

	(anInteger isInteger and: [ anInteger >= 0 ]) ifFalse: [ ^ self error: 'The maximum exponent is an integer, 0 or more' ].
	maximumExponent := anInteger
]

{ #category : 'accessing' }
DecimalContext >> minimumExponent [

	^ minimumExponent
]

{ #category : 'accessing' }
DecimalContext >> minimumExponent: anInteger [
	"The smallest exponent that a result has in scientific notation before it loses digits: 0 or less."

	(anInteger isInteger and: [ anInteger <= 0 ]) ifFalse: [ ^ self error: 'The minimum exponent is an integer, 0 or less' ].
	minimumExponent := anInteger
]

{ #category : 'private' }
DecimalContext >> namesIn: aMask [

	^ (SignalClasses select: [ :each | aMask anyMask: (self class maskOf: each signalName) ] thenCollect: [ :each | each signalName ])
		  sorted
]

{ #category : 'private' }
DecimalContext >> negative: aBoolean coefficient: anInteger digits: digits exponent: anotherInteger rounding: aDecimalRounding [
	"Discard the last digits, as many as the precision or the smallest exponent asks."

	| newExponent kept remainder unit |
	newExponent := anotherInteger + digits - precision max: self tinyExponent.
	newExponent - anotherInteger > digits
		ifTrue: [ "Everything is discarded, and it is less than a tenth of the last digit. Its size does not matter more."
				kept := 0.
				remainder := 1.
				unit := 10 ]
		ifFalse: [
				unit := DecimalDigits tenTo: newExponent - anotherInteger.
				kept := anInteger quo: unit.
				remainder := anInteger - (kept * unit) ].
	^ self
		  negative: aBoolean
		  coefficient: kept
		  discarding: remainder
		  of: unit
		  exponent: newExponent
		  rounding: aDecimalRounding
]

{ #category : 'results' }
DecimalContext >> negative: aBoolean coefficient: anInteger discarding: aRemainder of: aUnit exponent: anotherInteger [
	"anInteger has as many digits as my precision. Something more is left, aRemainder / aUnit of its last digit."

	^ self
		  negative: aBoolean
		  coefficient: anInteger
		  discarding: aRemainder
		  of: aUnit
		  exponent: anotherInteger
		  rounding: rounding
]

{ #category : 'private' }
DecimalContext >> negative: aBoolean coefficient: anInteger discarding: aRemainder of: aUnit exponent: anotherInteger rounding: aDecimalRounding [
	"Round anInteger, which has as many digits as the precision asks, or fewer when the exponent is the smallest one. What was discarded is aRemainder / aUnit of its last digit."

	| subnormal kept newExponent signals |
	kept := anInteger.
	newExponent := anotherInteger.
	subnormal := newExponent <= self tinyExponent and: [ kept == 0 or: [ (DecimalDigits countIn: kept) < precision ] ].
	signals := Rounded.
	aRemainder == 0 ifFalse: [
			signals := signals + Inexact.
			(aDecimalRounding
				 isAwayFromZero: kept
				 negative: aBoolean
				 discarding: aRemainder
				 of: aUnit) ifTrue: [
					kept := kept + 1.
					kept = (DecimalDigits tenTo: precision) ifTrue: [
							kept := kept quo: 10.
							newExponent := newExponent + 1.
							newExponent > self topExponent ifTrue: [ ^ self overflow: aBoolean rounding: aDecimalRounding ] ] ] ].
	subnormal ifTrue: [
			signals := signals + (aRemainder == 0
				            ifTrue: [ Subnormal ]
				            ifFalse: [ Subnormal + Underflow ]) + (kept = 0
				            ifTrue: [ Clamped ]
				            ifFalse: [ 0 ]) ].
	^ self
		  signal: signals
		  text: 'The result was rounded'
		  result: (DecimalFinite negative: aBoolean coefficient: kept exponent: newExponent)
]

{ #category : 'results' }
DecimalContext >> negative: aBoolean coefficient: anInteger exponent: anotherInteger [
	"Answer the number with this sign, these digits and this exponent, after it is rounded and limited as I ask. Remember or raise the signals that this gives."

	^ self
		  negative: aBoolean
		  coefficient: anInteger
		  exponent: anotherInteger
		  rounding: rounding
]

{ #category : 'results' }
DecimalContext >> negative: aBoolean coefficient: anInteger exponent: anotherInteger rounding: aDecimalRounding [
	"Most results fit as they are, so they are looked at first."

	| digits adjusted |
	digits := DecimalDigits countIn: anInteger.
	adjusted := anotherInteger + digits - 1.
	(digits <= precision and: [
		 adjusted <= maximumExponent and: [ adjusted >= minimumExponent and: [ clamp not or: [ anotherInteger <= self topExponent ] ] ] ])
		ifTrue: [ ^ DecimalFinite negative: aBoolean coefficient: anInteger exponent: anotherInteger ].
	anInteger == 0 ifTrue: [ ^ self negative: aBoolean zeroWithExponent: anotherInteger ].
	adjusted > maximumExponent ifTrue: [ ^ self overflow: aBoolean rounding: aDecimalRounding ].
	^ (adjusted - precision + 1 max: self tinyExponent) > anotherInteger
		  ifTrue: [
				  self
					  negative: aBoolean
					  coefficient: anInteger
					  digits: digits
					  exponent: anotherInteger
					  rounding: aDecimalRounding ]
		  ifFalse: [
				  self
					  negative: aBoolean
					  exactCoefficient: anInteger
					  exponent: anotherInteger
					  subnormal: adjusted < minimumExponent ]
]

{ #category : 'private' }
DecimalContext >> negative: aBoolean exactCoefficient: anInteger exponent: anotherInteger subnormal: isSubnormal [
	"The digits fit, but the number is subnormal, or its exponent must be lowered and its coefficient gets zeros."

	| signals extra |
	signals := isSubnormal
		           ifTrue: [ Subnormal ]
		           ifFalse: [ 0 ].
	extra := clamp
		         ifTrue: [ anotherInteger - self topExponent max: 0 ]
		         ifFalse: [ 0 ].
	extra > 0 ifTrue: [ signals := signals + Clamped ].
	^ self
		  signal: signals
		  text: 'The result is near a limit of the exponent'
		  result:
		  (DecimalFinite negative: aBoolean coefficient: anInteger * (DecimalDigits tenTo: extra) exponent: anotherInteger - extra)
]

{ #category : 'results' }
DecimalContext >> negative: aBoolean zeroWithExponent: anInteger [
	"Answer a zero whose exponent is as near to anInteger as my limits let it."

	| limited |
	limited := (anInteger max: self tinyExponent) min: (clamp
			            ifTrue: [ self topExponent ]
			            ifFalse: [ maximumExponent ]).
	^ self
		  signal: (limited = anInteger
				   ifTrue: [ 0 ]
				   ifFalse: [ Clamped ])
		  text: 'The exponent of a zero is out of the limits'
		  result: (DecimalFinite negative: aBoolean coefficient: 0 exponent: limited)
]

{ #category : 'private' }
DecimalContext >> overflow: aBoolean rounding: aDecimalRounding [

	^ self
		  signal: Overflow + Inexact + Rounded
		  text: 'The result is too large'
		  result: ((aDecimalRounding overflowsToInfinity: aBoolean)
				   ifTrue: [ DecimalInfinity negative: aBoolean ]
				   ifFalse: [ self largestFinite: aBoolean ])
]

{ #category : 'results' }
DecimalContext >> payloadDigits [

	^ clamp
		  ifTrue: [ precision - 1 ]
		  ifFalse: [ precision ]
]

{ #category : 'accessing' }
DecimalContext >> precision [

	^ precision
]

{ #category : 'accessing' }
DecimalContext >> precision: anInteger [
	"How many digits a result has at most: 1 or more."

	(anInteger isInteger and: [ anInteger > 0 ]) ifFalse: [ ^ self error: 'The precision is a positive integer' ].
	precision := anInteger
]

{ #category : 'printing' }
DecimalContext >> printOn: aStream [

	aStream
		nextPutAll: 'DecimalContext precision: ';
		print: precision;
		nextPutAll: ' rounding: ';
		print: rounding mode
]

{ #category : 'private' }
DecimalContext >> quietNaN: aDecimalNaN [
	"Keep the sign, and as many of the last digits of the payload as have a place."

	| payload |
	payload := aDecimalNaN payload.
	(self holdsPayload: payload) ifFalse: [ payload := payload \\ (DecimalDigits tenTo: self payloadDigits) ].
	^ DecimalNaN negative: aDecimalNaN isSigned signaling: false payload: payload
]

{ #category : 'signaling' }
DecimalContext >> record: aSymbol [
	"Remember the signal as if an operation had given it, and raise nothing."

	signaled := signaled bitOr: (self class maskOf: aSymbol)
]

{ #category : 'results' }
DecimalContext >> result: aDecimal inexact: isInexact rounded: isRounded [
	"Answer aDecimal, after I remember or raise that digits were discarded to make it."

	isRounded ifFalse: [ ^ aDecimal ].
	^ self
		  signal: (isInexact
				   ifTrue: [ Inexact + Rounded ]
				   ifFalse: [ Rounded ])
		  text: 'The result was rounded'
		  result: aDecimal
]

{ #category : 'results' }
DecimalContext >> resultForNaN: aDecimalNaN [
	"Answer the quiet NaN that an operation gives when aDecimalNaN is its operand. A signaling NaN makes the operation invalid."

	^ aDecimalNaN isSignalingNaN
		  ifTrue: [ self invalidForNaN: aDecimalNaN ]
		  ifFalse: [ self quietNaN: aDecimalNaN ]
]

{ #category : 'results' }
DecimalContext >> resultOf: aBlock rounding: aDecimalRounding [
	"Answer the rounded result of a function that can only be approximated. aBlock takes how many digits to compute beyond the precision, and answers a number whose last digit is wrong by less than one. When the digits beyond the precision are too near to a place where the rounding changes, more of them are asked for."

	| extra approximation |
	extra := 3.
	[
		approximation := aBlock value: extra.
		self isUndecided: approximation coefficient ] whileTrue: [ extra := extra * 2 ].
	^ self
		  negative: approximation isSigned
		  coefficient: approximation coefficient
		  exponent: approximation exponent
		  rounding: aDecimalRounding
]

{ #category : 'accessing' }
DecimalContext >> rounding [
	"Answer the symbol of the rounding, one of DecimalRounding modes."

	^ rounding mode
]

{ #category : 'accessing' }
DecimalContext >> rounding: aSymbol [

	rounding := DecimalRounding named: aSymbol
]

{ #category : 'private' }
DecimalContext >> roundingRule [

	^ rounding
]

{ #category : 'signaling' }
DecimalContext >> signal: aMask text: aString result: aDecimal [
	"Remember the signals. When one is trapped, raise it as an error, whose handler can resume with aDecimal or another result."

	| trapped |
	aMask = 0 ifTrue: [ ^ aDecimal ].
	signaled := signaled bitOr: aMask.
	trapped := traps bitAnd: aMask.
	trapped = 0 ifTrue: [ ^ aDecimal ].
	^ (SignalClasses at: trapped highBit) new
		  context: self result: aDecimal;
		  signal: aString
]

{ #category : 'private' }
DecimalContext >> signalBits [

	^ signaled
]

{ #category : 'results' }
DecimalContext >> signalNeighbour: aDecimal [
	"Answer aDecimal, the result of next-toward, with the signals that it gives when it is infinite or subnormal."

	aDecimal isInfinite ifTrue: [ ^ self signal: Overflow + Inexact + Rounded text: 'The next number is infinite' result: aDecimal ].
	aDecimal adjustedExponent < minimumExponent ifFalse: [ ^ aDecimal ].
	^ self
		  signal: Underflow + Subnormal + Inexact + Rounded + (aDecimal isZero
				   ifTrue: [ Clamped ]
				   ifFalse: [ 0 ])
		  text: 'The next number is subnormal'
		  result: aDecimal
]

{ #category : 'signals' }
DecimalContext >> signals [
	"Answer the names of the signals given since I was made or told to clearSignals."

	^ self namesIn: signaled
]

{ #category : 'private' }
DecimalContext >> silentCopyRounding: aSymbol [
	"Answer a copy of me that raises no error, for the steps of an operation."

	^ self copy
		  traps: #(  );
		  clearSignals;
		  rounding: aSymbol;
		  yourself
]

{ #category : 'accessing' }
DecimalContext >> tinyExponent [
	"Answer the smallest exponent that the last digit of a result has. The specification calls it Etiny."

	^ minimumExponent - precision + 1
]

{ #category : 'results' }
DecimalContext >> tinyZero: aBoolean [
	"Answer the zero with the smallest exponent, which a division by an infinity gives."

	^ self
		  signal: Clamped
		  text: 'Division by infinity'
		  result: (DecimalFinite negative: aBoolean coefficient: 0 exponent: self tinyExponent)
]

{ #category : 'accessing' }
DecimalContext >> topExponent [
	"Answer the exponent of the last digit of the largest finite number. The specification calls it Etop."

	^ maximumExponent - precision + 1
]

{ #category : 'traps' }
DecimalContext >> trap: aSymbol [

	traps := traps bitOr: (self class maskOf: aSymbol)
]

{ #category : 'traps' }
DecimalContext >> traps [
	"Answer the names of the signals that raise an error."

	^ self namesIn: traps
]

{ #category : 'traps' }
DecimalContext >> traps: aCollection [
	"Raise an error for the signals that aCollection names, and for no other."

	traps := aCollection inject: 0 into: [ :mask :each | mask bitOr: (self class maskOf: each) ]
]

{ #category : 'private' }
DecimalContext >> withMoreDigits: anInteger do: aBlock [
	"Answer the value of aBlock rounded to my precision. aBlock gets a context with anInteger digits more and room for all exponents, for the steps of a function. I get their signals, but for those about the exponent."

	| wide result |
	wide := self copy.
	wide
		clearSignals;
		clamp: false;
		precision: precision + anInteger;
		maximumExponent: 999999999999;
		minimumExponent: -999999999999;
		rounding: #halfEven.
	result := (aBlock value: wide) asDecimalIn: self.
	signaled := signaled bitOr: (wide signalBits bitAnd: InvalidOperation + DivisionByZero + Inexact + Rounded).
	^ result
]
