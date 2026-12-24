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

{ #category : 'arithmetic' }
Decimal >> * aNumber [

	^ (aNumber isNumber and: [ aNumber isDecimal ])
		  ifTrue: [ self multiply: aNumber in: DecimalContext current ]
		  ifFalse: [ self adapt: aNumber andSend: #* ]
]

{ #category : 'arithmetic' }
Decimal >> + aNumber [
	"Answer the sum, rounded as the context of the process asks."

	^ (aNumber isNumber and: [ aNumber isDecimal ])
		  ifTrue: [ self add: aNumber in: DecimalContext current ]
		  ifFalse: [ self adapt: aNumber andSend: #+ ]
]

{ #category : 'arithmetic' }
Decimal >> - aNumber [

	^ (aNumber isNumber and: [ aNumber isDecimal ])
		  ifTrue: [ self subtract: aNumber in: DecimalContext current ]
		  ifFalse: [ self adapt: aNumber andSend: #- ]
]

{ #category : 'arithmetic' }
Decimal >> / aNumber [

	^ (aNumber isNumber and: [ aNumber isDecimal ])
		  ifTrue: [ self divide: aNumber in: DecimalContext current ]
		  ifFalse: [ self adapt: aNumber andSend: #/ ]
]

{ #category : 'arithmetic' }
Decimal >> // aNumber [
	"Answer the Integer below the quotient, or equal to it. No digit of it is lost, whatever the precision of the context. See divideInteger: for the operation of the specification."

	^ aNumber isNumber
		  ifTrue: [ self quotientBy: aNumber rounded: #floor ]
		  ifFalse: [ aNumber adaptToNumber: self andSend: #'//' ]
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

{ #category : 'arithmetic' }
Decimal >> \\ aNumber [
	"Answer what // leaves. It has the sign of aNumber. The exact value is rounded once."

	^ aNumber isNumber
		  ifTrue: [ self minus: self // aNumber times: aNumber ]
		  ifFalse: [ aNumber adaptToNumber: self andSend: #'\\' ]
]

{ #category : 'arithmetic' }
Decimal >> abs [

	^ self absIn: DecimalContext current
]

{ #category : 'arithmetic' }
Decimal >> absIn: aDecimalContext [

	^ self in: aDecimalContext do: [ self signed: (self signOfZeroIn: aDecimalContext else: false) in: aDecimalContext ]
]

{ #category : 'private' }
Decimal >> adapt: anObject andCompare: aSymbol [

	^ anObject isNumber
		  ifTrue: [ anObject adaptToDecimal: self andCompare: aSymbol ]
		  ifFalse: [ anObject adaptToNumber: self andSend: aSymbol ]
]

{ #category : 'private' }
Decimal >> adapt: anObject andSend: aSymbol [
	"Let anObject, which is not a decimal number, answer the result."

	^ anObject isNumber
		  ifTrue: [ anObject adaptToDecimal: self andSend: aSymbol ]
		  ifFalse: [ anObject adaptToNumber: self andSend: aSymbol ]
]

{ #category : 'converting' }
Decimal >> adaptToFloat: aFloat andCompare: aSymbol [

	^ aFloat asDecimal perform: aSymbol with: self
]

{ #category : 'converting' }
Decimal >> adaptToFloat: aFloat andSend: aSymbol [
	"A Float is seldom the number that a person wrote, so it takes no part in decimal arithmetic without a decision."

	^ aFloat asDecimalOperand
]

{ #category : 'converting' }
Decimal >> adaptToFraction: aFraction andCompare: aSymbol [

	^ self isNaN
		  ifTrue: [ Decimal one perform: aSymbol with: self ]
		  ifFalse: [ (self orderFromFraction: aFraction) negated perform: aSymbol with: 0 ]
]

{ #category : 'converting' }
Decimal >> adaptToFraction: aFraction andSend: aSymbol [
	"The exact result is rounded once. For an operation without its own rule, the fraction becomes a decimal number first."

	| context |
	context := DecimalContext current.
	aSymbol = #+ ifTrue: [ ^ self addFraction: aFraction in: context ].
	aSymbol = #- ifTrue: [ ^ self copyNegate addFraction: aFraction in: context ].
	aSymbol = #* ifTrue: [ ^ self multiply: aFraction numerator by: aFraction denominator in: context ].
	aSymbol = #/ ifTrue: [ ^ self divideFraction: aFraction in: context ].
	^ aFraction asDecimal perform: aSymbol with: self
]

{ #category : 'converting' }
Decimal >> adaptToInteger: anInteger andCompare: aSymbol [

	^ anInteger asDecimal perform: aSymbol with: self
]

{ #category : 'converting' }
Decimal >> adaptToInteger: anInteger andSend: aSymbol [

	^ anInteger asDecimal perform: aSymbol with: self
]

{ #category : 'arithmetic' }
Decimal >> add: aNumber [

	^ self add: aNumber in: DecimalContext current
]

{ #category : 'arithmetic' }
Decimal >> add: aNumber in: aDecimalContext [

	^ self with: aNumber in: aDecimalContext do: [ :other | self plus: other negative: other isSigned in: aDecimalContext ]
]

{ #category : 'private' }
Decimal >> addFraction: aFraction in: aDecimalContext [

	^ self in: aDecimalContext do: [ self plus: aFraction numerator over: aFraction denominator in: aDecimalContext ]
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

{ #category : 'converting' }
Decimal >> asDecimalOperand [

	^ self
]

{ #category : 'converting' }
Decimal >> asFraction [

	^ self error: 'An infinity or a NaN is not a fraction'
]

{ #category : 'converting' }
Decimal >> asTrueFraction [

	^ self asFraction
]

{ #category : 'truncation and round off' }
Decimal >> ceiling [

	^ self integerRounded: #ceiling
]

{ #category : 'private' }
Decimal >> choose: aNumber in: aDecimalContext by: aBlock [
	"Answer myself when aBlock answers true for the operand, else the operand."

	| other nan |
	other := aNumber asDecimalOperand.
	nan := self nanWith: other.
	nan ifNotNil: [
			nan isSignalingNaN ifTrue: [ ^ aDecimalContext resultForNaN: nan ].
			self isNaN ifFalse: [ ^ self asDecimalIn: aDecimalContext ].
			other isNaN ifFalse: [ ^ other asDecimalIn: aDecimalContext ].
			^ aDecimalContext resultForNaN: nan ].
	^ ((aBlock value: other)
		   ifTrue: [ self ]
		   ifFalse: [ other ]) asDecimalIn: aDecimalContext
]

{ #category : 'comparing' }
Decimal >> compare: aNumber [

	^ self compare: aNumber in: DecimalContext current
]

{ #category : 'comparing' }
Decimal >> compare: aNumber in: aDecimalContext [
	"Answer -1, 0 or 1 as a decimal number, when I am less than, equal to or more than aNumber, or a NaN when one of us is a NaN."

	^ self with: aNumber in: aDecimalContext do: [ :other | (self orderFrom: other) asDecimal ]
]

{ #category : 'comparing' }
Decimal >> compareSignal: aNumber [

	^ self compareSignal: aNumber in: DecimalContext current
]

{ #category : 'comparing' }
Decimal >> compareSignal: aNumber in: aDecimalContext [
	"Compare as compare:in: does, but a quiet NaN is an invalid operation too."

	| other |
	other := aNumber asDecimalOperand.
	^ (self nanWith: other) ifNil: [ (self orderFrom: other) asDecimal ] ifNotNil: [ :nan | aDecimalContext invalidForNaN: nan ]
]

{ #category : 'comparing' }
Decimal >> compareTotal: aNumber [
	"Answer -1, 0 or 1 as a decimal number for the total order of the specification, where only the same numbers with the same exponent are equal: 1.20 is before 1.2, and minus zero before zero. The NaNs have their place at both ends."

	^ (self totalOrderFrom: aNumber asDecimalOperand) asDecimal
]

{ #category : 'comparing' }
Decimal >> compareTotalMagnitude: aNumber [
	"Compare as compareTotal: does, without the signs."

	^ self copyAbs compareTotal: aNumber asDecimalOperand copyAbs
]

{ #category : 'signs' }
Decimal >> copyAbs [
	"Answer me without my sign. Nothing is rounded, and a NaN is as good as a number."

	^ self withSign: false
]

{ #category : 'signs' }
Decimal >> copyNegate [
	"Answer me with the other sign. Nothing is rounded, and a NaN is as good as a number."

	^ self withSign: negative not
]

{ #category : 'signs' }
Decimal >> copySign: aNumber [
	"Answer me with the sign of aNumber. Nothing is rounded, and a NaN is as good as a number."

	^ self withSign: aNumber asDecimalOperand isSigned
]

{ #category : 'private' }
Decimal >> decimalLogarithmIn: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'arithmetic' }
Decimal >> divide: aNumber [

	^ self divide: aNumber in: DecimalContext current
]

{ #category : 'arithmetic' }
Decimal >> divide: aNumber in: aDecimalContext [

	^ self with: aNumber in: aDecimalContext do: [ :other | self over: other in: aDecimalContext ]
]

{ #category : 'private' }
Decimal >> divideFraction: aFraction in: aDecimalContext [
	"Answer aFraction divided by me."

	^ self
		  in: aDecimalContext
		  do: [ aFraction numerator asDecimal over: (self exactProductWith: aFraction denominator asDecimal) in: aDecimalContext ]
]

{ #category : 'arithmetic' }
Decimal >> divideInteger: aNumber [

	^ self divideInteger: aNumber in: DecimalContext current
]

{ #category : 'arithmetic' }
Decimal >> divideInteger: aNumber in: aDecimalContext [
	"Answer the integer part of the quotient, cut towards zero. It is an invalid operation when it has more digits than the precision."

	^ self with: aNumber in: aDecimalContext do: [ :other | self wholeQuotientBy: other in: aDecimalContext ]
]

{ #category : 'printing' }
Decimal >> engineeringString [
	"Answer my text in engineering notation, where the exponent is a multiple of three: 12.5E+3 rather than 1.25E+4."

	^ String streamContents: [ :stream | self printOn: stream engineering: true ]
]

{ #category : 'testing' }
Decimal >> even [

	^ self isIntegral and: [ self isOddIntegral not ]
]

{ #category : 'private' }
Decimal >> exactProductWith: aDecimal [
	"Answer the product with all its digits, or nil when zero is multiplied by an infinity."

	^ self subclassResponsibility
]

{ #category : 'functions' }
Decimal >> exp [

	^ self expIn: DecimalContext current
]

{ #category : 'functions' }
Decimal >> expIn: aDecimalContext [
	"Answer e to the power of me, rounded to the nearest number and half to even, whatever the rounding of the context."

	^ self in: aDecimalContext do: [ self exponentialIn: aDecimalContext ]
]

{ #category : 'private' }
Decimal >> exponentialIn: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'private' }
Decimal >> fitting: aFormatContext in: aDecimalContext [
	"Answer me rounded to a format, as aDecimalContext rounds. aDecimalContext gets the signals."

	| silent result |
	silent := aFormatContext silentCopyRounding: aDecimalContext rounding.
	result := self asDecimalIn: silent.
	^ aDecimalContext signal: silent signalBits text: 'The number does not fit in the format' result: result
]

{ #category : 'truncation and round off' }
Decimal >> floor [

	^ self integerRounded: #floor
]

{ #category : 'arithmetic' }
Decimal >> fusedMultiply: aNumber add: anotherNumber [

	^ self fusedMultiply: aNumber add: anotherNumber in: DecimalContext current
]

{ #category : 'arithmetic' }
Decimal >> fusedMultiply: aNumber add: anotherNumber in: aDecimalContext [
	"Answer myself times aNumber plus anotherNumber, rounded only once."

	| other nan product |
	other := aNumber asDecimalOperand.
	nan := self nanWith: other.
	nan ifNotNil: [
			nan isSignalingNaN ifTrue: [ ^ aDecimalContext resultForNaN: nan ].
			^ nan add: anotherNumber in: aDecimalContext ].
	product := self exactProductWith: other.
	^ product ifNil: [ aDecimalContext invalid: 'Infinity times zero' ] ifNotNil: [ product add: anotherNumber in: aDecimalContext ]
]

{ #category : 'comparing' }
Decimal >> hash [
	"Equal numbers have the same hash, also those of the other classes."

	^ self subclassResponsibility
]

{ #category : 'private' }
Decimal >> in: aDecimalContext do: aBlock [
	"Answer the value of aBlock. A NaN answers itself instead."

	^ aBlock value
]

{ #category : 'private' }
Decimal >> integerRounded: aSymbol [
	"Answer the integer near me on the side that aSymbol tells, whatever the context."

	^ self error: 'An infinity or a NaN has no integer part'
]

{ #category : 'private' }
Decimal >> integralIn: aDecimalContext signaling: aBoolean [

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
Decimal >> isIntegral [
	"Tell whether my value is an integer, as that of 1.00 and 1E+3 is."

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

{ #category : 'testing' }
Decimal >> isNormalIn: aDecimalContext [
	"Tell whether I am finite, not zero, and with an exponent that the context allows without a loss of digits."

	^ false
]

{ #category : 'private' }
Decimal >> isOddIntegral [
	"Tell whether the integer that I am equal to is odd."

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
Decimal >> isPowerOfTwo [

	^ false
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
Decimal >> isSubnormalIn: aDecimalContext [
	"Tell whether I am finite, not zero, and closer to zero than every normal number of the context."

	^ false
]

{ #category : 'testing' }
Decimal >> isZero [

	^ false
]

{ #category : 'private' }
Decimal >> leadingExponentIn: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'functions' }
Decimal >> ln [

	^ self lnIn: DecimalContext current
]

{ #category : 'functions' }
Decimal >> lnIn: aDecimalContext [
	"Answer my natural logarithm, rounded to the nearest number and half to even, whatever the rounding of the context."

	^ self in: aDecimalContext do: [ self logarithmIn: aDecimalContext or: [ self naturalLogarithmIn: aDecimalContext ] ]
]

{ #category : 'functions' }
Decimal >> log [

	^ self log10
]

{ #category : 'functions' }
Decimal >> log10 [

	^ self log10In: DecimalContext current
]

{ #category : 'functions' }
Decimal >> log10In: aDecimalContext [
	"Answer my logarithm in base 10, rounded to the nearest number and half to even, whatever the rounding of the context. For a power of ten it is an integer."

	^ self in: aDecimalContext do: [ self logarithmIn: aDecimalContext or: [ self decimalLogarithmIn: aDecimalContext ] ]
]

{ #category : 'functions' }
Decimal >> log: aNumber [
	"Answer my logarithm in the base aNumber. It is computed with ten digits more and then rounded."

	^ DecimalContext current
		  withMoreDigits: 10
		  do: [ :context | (self lnIn: context) divide: (aNumber asDecimalOperand lnIn: context) in: context ]
]

{ #category : 'private' }
Decimal >> logarithmIn: aDecimalContext or: aBlock [
	"Answer the value of aBlock when I am more than zero."

	self isZero ifTrue: [ ^ DecimalInfinity negative: true ].
	^ negative
		  ifTrue: [ aDecimalContext invalid: 'The logarithm of a negative number' ]
		  ifFalse: aBlock
]

{ #category : 'exponent' }
Decimal >> logb [

	^ self logbIn: DecimalContext current
]

{ #category : 'exponent' }
Decimal >> logbIn: aDecimalContext [
	"Answer the exponent that I have in scientific notation, as a decimal number: 250 gives 2."

	^ self in: aDecimalContext do: [ self leadingExponentIn: aDecimalContext ]
]

{ #category : 'private' }
Decimal >> logical: aNumber in: aDecimalContext do: aBlock [
	"Read the digits 0 and 1 as the bits of an integer, and write the bits that aBlock answers as digits."

	| mine others |
	mine := self logicalBits: aDecimalContext precision.
	others := aNumber asDecimalOperand logicalBits: aDecimalContext precision.
	(mine isNil or: [ others isNil ]) ifTrue: [
		^ aDecimalContext invalid: 'A logical operand has only the digits 0 and 1, no sign and no exponent' ].
	^ ((aBlock value: mine value: others) printStringBase: 2) asDecimal
]

{ #category : 'digits' }
Decimal >> logicalAnd: aNumber [

	^ self logicalAnd: aNumber in: DecimalContext current
]

{ #category : 'digits' }
Decimal >> logicalAnd: aNumber in: aDecimalContext [
	"Answer the digits that are 1 in both of us. The digits of a logical operand are 0 or 1, and it has no sign and no exponent."

	^ self logical: aNumber in: aDecimalContext do: [ :mine :others | mine bitAnd: others ]
]

{ #category : 'private' }
Decimal >> logicalBits: anInteger [
	"Answer my last digits, anInteger of them at most, as the bits of an integer. Answer nil when I am not a logical operand."

	^ nil
]

{ #category : 'digits' }
Decimal >> logicalInvert [

	^ self logicalInvertIn: DecimalContext current
]

{ #category : 'digits' }
Decimal >> logicalInvertIn: aDecimalContext [
	"Answer each digit of the precision changed: 0 to 1, and 1 to 0."

	^ self logical: Decimal zero in: aDecimalContext do: [ :mine :others | (1 bitShift: aDecimalContext precision) - 1 bitXor: mine ]
]

{ #category : 'digits' }
Decimal >> logicalOr: aNumber [

	^ self logicalOr: aNumber in: DecimalContext current
]

{ #category : 'digits' }
Decimal >> logicalOr: aNumber in: aDecimalContext [

	^ self logical: aNumber in: aDecimalContext do: [ :mine :others | mine bitOr: others ]
]

{ #category : 'digits' }
Decimal >> logicalXor: aNumber [

	^ self logicalXor: aNumber in: DecimalContext current
]

{ #category : 'digits' }
Decimal >> logicalXor: aNumber in: aDecimalContext [

	^ self logical: aNumber in: aDecimalContext do: [ :mine :others | mine bitXor: others ]
]

{ #category : 'private' }
Decimal >> magnitudeOrderThenTotalOrderFrom: aDecimal [

	| order |
	order := self copyAbs orderFrom: aDecimal copyAbs.
	^ order = 0
		  ifTrue: [ self totalOrderFrom: aDecimal ]
		  ifFalse: [ order ]
]

{ #category : 'private' }
Decimal >> magnitudeRaisedTo: aDecimal negative: aBoolean in: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'private' }
Decimal >> magnitudeTotalOrderFrom: aDecimal [
	"Compare with aDecimal, which has the same rank, without the signs."

	^ self subclassResponsibility
]

{ #category : 'comparing' }
Decimal >> max: aNumber [
	"Answer the larger one. Among decimal numbers and integers it is the operation of the specification, for which a NaN gives way to a number."

	^ (aNumber isNumber and: [ aNumber isDecimal or: [ aNumber isInteger ] ])
		  ifTrue: [ self max: aNumber in: DecimalContext current ]
		  ifFalse: [ super max: aNumber ]
]

{ #category : 'comparing' }
Decimal >> max: aNumber in: aDecimalContext [
	"Answer the larger one, rounded as the context asks. A quiet NaN gives way to a number. Of two equal numbers I take the one that comes last in the total order."

	^ self choose: aNumber in: aDecimalContext by: [ :other | (self orderWithTotalOrderFrom: other) >= 0 ]
]

{ #category : 'comparing' }
Decimal >> maxMagnitude: aNumber [

	^ self maxMagnitude: aNumber in: DecimalContext current
]

{ #category : 'comparing' }
Decimal >> maxMagnitude: aNumber in: aDecimalContext [
	"Answer the one farther from zero. When both are as far, answer their maximum."

	^ self choose: aNumber in: aDecimalContext by: [ :other | (self magnitudeOrderThenTotalOrderFrom: other) >= 0 ]
]

{ #category : 'comparing' }
Decimal >> min: aNumber [

	^ (aNumber isNumber and: [ aNumber isDecimal or: [ aNumber isInteger ] ])
		  ifTrue: [ self min: aNumber in: DecimalContext current ]
		  ifFalse: [ super min: aNumber ]
]

{ #category : 'comparing' }
Decimal >> min: aNumber in: aDecimalContext [
	"Answer the smaller one, rounded as the context asks. A quiet NaN gives way to a number. Of two equal numbers I take the one that comes first in the total order."

	^ self choose: aNumber in: aDecimalContext by: [ :other | (self orderWithTotalOrderFrom: other) < 0 ]
]

{ #category : 'comparing' }
Decimal >> minMagnitude: aNumber [

	^ self minMagnitude: aNumber in: DecimalContext current
]

{ #category : 'comparing' }
Decimal >> minMagnitude: aNumber in: aDecimalContext [
	"Answer the one closer to zero. When both are as close, answer their minimum."

	^ self choose: aNumber in: aDecimalContext by: [ :other | (self magnitudeOrderThenTotalOrderFrom: other) < 0 ]
]

{ #category : 'arithmetic' }
Decimal >> minus [

	^ self minusIn: DecimalContext current
]

{ #category : 'private' }
Decimal >> minus: anInteger times: aNumber [

	| context |
	context := DecimalContext current.
	anInteger = 0 ifTrue: [ ^ self plusIn: context ].
	(aNumber isFraction and: [ aNumber isInteger not ]) ifTrue: [ ^ self - (anInteger * aNumber) ].
	^ aNumber asDecimalOperand fusedMultiply: anInteger negated add: self in: context
]

{ #category : 'arithmetic' }
Decimal >> minusIn: aDecimalContext [
	"Answer 0 - myself. Minus zero is an answer only when the rounding is #floor. See copyNegate, which only changes the sign."

	^ self in: aDecimalContext do: [ self signed: (self signOfZeroIn: aDecimalContext else: negative not) in: aDecimalContext ]
]

{ #category : 'arithmetic' }
Decimal >> multiply: aNumber [

	^ self multiply: aNumber in: DecimalContext current
]

{ #category : 'private' }
Decimal >> multiply: anInteger by: aDivisor in: aDecimalContext [
	"Answer me times anInteger / aDivisor. The divisor is more than zero."

	^ self in: aDecimalContext do: [ (self exactProductWith: anInteger asDecimal) over: aDivisor asDecimal in: aDecimalContext ]
]

{ #category : 'arithmetic' }
Decimal >> multiply: aNumber in: aDecimalContext [

	^ self with: aNumber in: aDecimalContext do: [ :other | self times: other in: aDecimalContext ]
]

{ #category : 'private' }
Decimal >> nanWith: aDecimal [
	"Answer the NaN that an operation on both of us gives, or nil when neither of us is one."

	^ aDecimal isNaN ifTrue: [ aDecimal ]
]

{ #category : 'private' }
Decimal >> naturalLogarithmIn: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'private' }
Decimal >> nearRemainderBy: aDecimal in: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'arithmetic' }
Decimal >> negated [

	^ self minusIn: DecimalContext current
]

{ #category : 'private' }
Decimal >> neighbourIn: aDecimalContext negative: aBoolean [

	| silent rounded |
	silent := aDecimalContext silentCopyRounding: (aBoolean
			           ifTrue: [ #floor ]
			           ifFalse: [ #ceiling ]).
	(self isInfinite and: [ negative = aBoolean ]) ifTrue: [ ^ self ].
	self isInfinite ifTrue: [ ^ silent largestFinite: negative ].
	rounded := self asDecimalIn: silent.
	(rounded orderFrom: self) = 0 ifFalse: [ ^ rounded ].
	^ self add: (DecimalFinite negative: aBoolean coefficient: 1 exponent: silent tinyExponent - 1) in: silent
]

{ #category : 'neighbours' }
Decimal >> nextMinus [

	^ self nextMinusIn: DecimalContext current
]

{ #category : 'neighbours' }
Decimal >> nextMinusIn: aDecimalContext [
	"Answer the largest number of the precision that is less than me. It gives no signal, but for a signaling NaN."

	^ self in: aDecimalContext do: [ self neighbourIn: aDecimalContext negative: true ]
]

{ #category : 'neighbours' }
Decimal >> nextPlus [

	^ self nextPlusIn: DecimalContext current
]

{ #category : 'neighbours' }
Decimal >> nextPlusIn: aDecimalContext [
	"Answer the smallest number of the precision that is more than me. It gives no signal, but for a signaling NaN."

	^ self in: aDecimalContext do: [ self neighbourIn: aDecimalContext negative: false ]
]

{ #category : 'neighbours' }
Decimal >> nextToward: aNumber [

	^ self nextToward: aNumber in: DecimalContext current
]

{ #category : 'neighbours' }
Decimal >> nextToward: aNumber in: aDecimalContext [
	"Answer the number of the precision that is next to me in the direction of aNumber."

	^ self with: aNumber in: aDecimalContext do: [ :other |
			  | order |
			  order := self orderFrom: other.
			  order = 0
				  ifTrue: [ self copySign: other ]
				  ifFalse: [ aDecimalContext signalNeighbour: (self neighbourIn: aDecimalContext negative: order > 0) ] ]
]

{ #category : 'functions' }
Decimal >> nthRoot: anInteger [

	^ anInteger = 1
		  ifTrue: [ self plus ]
		  ifFalse: [ self raisedToFraction: 1 / anInteger ]
]

{ #category : 'testing' }
Decimal >> numberClass [

	^ self numberClassIn: DecimalContext current
]

{ #category : 'testing' }
Decimal >> numberClassIn: aDecimalContext [
	"Answer the text of the specification for what I am, such as '+Normal', '-Zero', '+Subnormal', '-Infinity' or 'sNaN'."

	^ self subclassResponsibility
]

{ #category : 'testing' }
Decimal >> odd [
	"A number that is not an integer is neither even nor odd."

	^ self isIntegral and: [ self isOddIntegral ]
]

{ #category : 'private' }
Decimal >> orderFrom: aDecimal [
	"Answer -1, 0 or 1 when I am less than, equal to or more than aDecimal. Neither of us is a NaN."

	^ self subclassResponsibility
]

{ #category : 'private' }
Decimal >> orderFromFraction: aFraction [

	^ self subclassResponsibility
]

{ #category : 'private' }
Decimal >> orderWithTotalOrderFrom: aDecimal [

	| order |
	order := self orderFrom: aDecimal.
	^ order = 0
		  ifTrue: [ self totalOrderFrom: aDecimal ]
		  ifFalse: [ order ]
]

{ #category : 'private' }
Decimal >> over: aDecimal in: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'private' }
Decimal >> plainInteger [
	"Answer the integer that I am when my exponent is 0, else nil."

	^ nil
]

{ #category : 'arithmetic' }
Decimal >> plus [

	^ self plusIn: DecimalContext current
]

{ #category : 'private' }
Decimal >> plus: aDecimal negative: aBoolean in: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'private' }
Decimal >> plus: anInteger over: aDivisor in: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'arithmetic' }
Decimal >> plusIn: aDecimalContext [
	"Answer 0 + myself, which is me rounded as the context asks."

	^ self in: aDecimalContext do: [ self signed: (self signOfZeroIn: aDecimalContext else: negative) in: aDecimalContext ]
]

{ #category : 'private' }
Decimal >> positiveSquareRootIn: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'functions' }
Decimal >> power: aNumber [

	^ self power: aNumber in: DecimalContext current
]

{ #category : 'functions' }
Decimal >> power: aNumber in: aDecimalContext [
	"Answer me raised to the power of aNumber, rounded as the context asks. The result is right to its last digit. A negative number can only be raised to an integer."

	^ self with: aNumber in: aDecimalContext do: [ :other |
			  | whole |
			  whole := other isIntegral.
			  other isZero
				  ifTrue: [
						  self isZero
							  ifTrue: [ aDecimalContext invalid: 'Zero to the power of zero' ]
							  ifFalse: [ Decimal one ] ]
				  ifFalse: [
						  (negative and: [ whole not and: [ self isZero not ] ])
							  ifTrue: [ aDecimalContext invalid: 'A negative number to a power that is not an integer' ]
							  ifFalse: [
							  self magnitudeRaisedTo: other negative: (negative and: [ whole and: [ other isOddIntegral ] ]) in: aDecimalContext ] ] ]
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

{ #category : 'rounding' }
Decimal >> quantize: aNumber [

	^ self quantize: aNumber in: DecimalContext current
]

{ #category : 'rounding' }
Decimal >> quantize: aNumber in: aDecimalContext [
	"Answer my value with the exponent of aNumber: 2.17 quantized to 0.1 is 2.2. It is an invalid operation when this needs more digits than the precision."

	^ self with: aNumber in: aDecimalContext do: [ :other | self quantizeLike: other in: aDecimalContext ]
]

{ #category : 'private' }
Decimal >> quantizeLike: aDecimal in: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'private' }
Decimal >> quantizeTo: anInteger rounding: aDecimalRounding in: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'private' }
Decimal >> quantumKey [

	^ self subclassResponsibility
]

{ #category : 'arithmetic' }
Decimal >> quo: aNumber [
	"Answer the integer part of the quotient as an Integer. No digit of it is lost, whatever the precision of the context."

	^ self quotientBy: aNumber rounded: #down
]

{ #category : 'private' }
Decimal >> quotientBy: aNumber rounded: aSymbol [

	^ self integerRounded: aSymbol
]

{ #category : 'private' }
Decimal >> quotientBy: aDecimal withoutDigits: aSymbol [
	"Divide by an infinity, whose quotient is nearer to zero than any number, or by a NaN."

	aDecimal isNaN ifTrue: [ ^ aDecimal integerRounded: aSymbol ].
	self isZero ifTrue: [ ^ 0 ].
	^ (DecimalFinite negative: negative ~~ aDecimal isSigned coefficient: 1 exponent: -1) integerRounded: aSymbol
]

{ #category : 'functions' }
Decimal >> raisedTo: aNumber [
	"Answer me to the power of aNumber. Zero to the power of zero is an invalid operation, as the specification says."

	^ (aNumber isFraction and: [ aNumber isInteger not ])
		  ifTrue: [ self raisedToFraction: aNumber ]
		  ifFalse: [ self power: aNumber ]
]

{ #category : 'functions' }
Decimal >> raisedToFraction: aFraction [
	"It is computed with ten digits more and then rounded. A negative number has a root when the denominator is odd."

	| root |
	(negative and: [ aFraction denominator odd ]) ifFalse: [
		^ DecimalContext current withMoreDigits: 10 do: [ :context | self power: (aFraction asDecimalIn: context) in: context ] ].
	root := self copyNegate raisedToFraction: aFraction.
	^ aFraction numerator odd
		  ifTrue: [ root copyNegate ]
		  ifFalse: [ root ]
]

{ #category : 'functions' }
Decimal >> raisedToInteger: anInteger [

	^ self power: anInteger
]

{ #category : 'private' }
Decimal >> rankInTotalOrder [
	"Answer 0 for a number, 1 for a signaling NaN and 2 for a quiet one."

	^ 0
]

{ #category : 'rounding' }
Decimal >> reduce [

	^ self reduceIn: DecimalContext current
]

{ #category : 'rounding' }
Decimal >> reduceIn: aDecimalContext [
	"Answer my value without zeros at its end: 1.200 gives 1.2 and 1200 gives 1.2E+3."

	^ self in: aDecimalContext do: [ (self asDecimalIn: aDecimalContext) withoutTrailingZerosIn: aDecimalContext ]
]

{ #category : 'arithmetic' }
Decimal >> rem: aNumber [
	"Answer what quo: leaves. It has my sign. The exact value is rounded once."

	^ self minus: (self quo: aNumber) times: aNumber
]

{ #category : 'arithmetic' }
Decimal >> remainder: aNumber [

	^ self remainder: aNumber in: DecimalContext current
]

{ #category : 'arithmetic' }
Decimal >> remainder: aNumber in: aDecimalContext [
	"Answer what divideInteger:in: leaves. It has my sign."

	^ self with: aNumber in: aDecimalContext do: [ :other | self remainderBy: other in: aDecimalContext ]
]

{ #category : 'private' }
Decimal >> remainderBy: aDecimal in: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'arithmetic' }
Decimal >> remainderNear: aNumber [

	^ self remainderNear: aNumber in: DecimalContext current
]

{ #category : 'arithmetic' }
Decimal >> remainderNear: aNumber in: aDecimalContext [
	"Answer what is left when the quotient is the integer nearest to the exact one, and even when two are as near. It is at most half of aNumber, and may have the other sign."

	^ self with: aNumber in: aDecimalContext do: [ :other | self nearRemainderBy: other in: aDecimalContext ]
]

{ #category : 'digits' }
Decimal >> rotate: aNumber [

	^ self rotate: aNumber in: DecimalContext current
]

{ #category : 'digits' }
Decimal >> rotate: aNumber in: aDecimalContext [
	"Answer me with my digits moved by aNumber places, to the left when it is positive. What leaves the precision at one end comes in at the other."

	^ self with: aNumber in: aDecimalContext do: [ :other |
			  self
				  withInteger: other
				  upTo: aDecimalContext precision
				  in: aDecimalContext
				  do: [ :places | self rotatedBy: places precision: aDecimalContext precision ] ]
]

{ #category : 'private' }
Decimal >> rotatedBy: anInteger precision: anotherInteger [

	^ self subclassResponsibility
]

{ #category : 'truncation and round off' }
Decimal >> round: anInteger [
	"Answer me with anInteger digits after the point, rounded as the context asks."

	^ self roundedTo: anInteger
]

{ #category : 'truncation and round off' }
Decimal >> roundDownTo: aNumber [

	^ (self quotientBy: aNumber rounded: #floor) asDecimal * aNumber
]

{ #category : 'truncation and round off' }
Decimal >> roundTo: aNumber [
	"Answer the multiple of aNumber nearest to me. Half a multiple is rounded away from zero."

	^ (self quotientBy: aNumber rounded: #halfUp) asDecimal * aNumber
]

{ #category : 'rounding' }
Decimal >> roundToIntegralExact [

	^ self roundToIntegralExactIn: DecimalContext current
]

{ #category : 'rounding' }
Decimal >> roundToIntegralExactIn: aDecimalContext [
	"Answer me rounded to an integer, as a decimal number. #inexact and #rounded are signaled as usual. The precision has no part in it."

	^ self in: aDecimalContext do: [ self integralIn: aDecimalContext signaling: true ]
]

{ #category : 'rounding' }
Decimal >> roundToIntegralValue [

	^ self roundToIntegralValueIn: DecimalContext current
]

{ #category : 'rounding' }
Decimal >> roundToIntegralValueIn: aDecimalContext [
	"Answer me rounded to an integer, as a decimal number, without any signal for it. The precision has no part in it."

	^ self in: aDecimalContext do: [ self integralIn: aDecimalContext signaling: false ]
]

{ #category : 'truncation and round off' }
Decimal >> roundUpTo: aNumber [

	^ (self quotientBy: aNumber rounded: #ceiling) asDecimal * aNumber
]

{ #category : 'truncation and round off' }
Decimal >> rounded [
	"Answer the nearest Integer. As for the other numbers of Pharo, a half is rounded away from zero. See roundToIntegralValue for the rounding of the context."

	^ self integerRounded: #halfUp
]

{ #category : 'rounding' }
Decimal >> roundedTo: anInteger [
	"Answer me with anInteger digits after the point, rounded as the context of the process asks."

	^ self roundedTo: anInteger mode: DecimalContext current rounding
]

{ #category : 'rounding' }
Decimal >> roundedTo: anInteger mode: aSymbol [
	"Answer me with anInteger digits after the point, rounded in the way that aSymbol names: '2.345' asDecimal roundedTo: 2 mode: #halfEven. With a negative integer, the tens, the hundreds and so on are rounded. It is an invalid operation when the result has more digits than the precision of the context."

	| context |
	context := DecimalContext current.
	^ self in: context do: [ self quantizeTo: anInteger negated rounding: (DecimalRounding named: aSymbol) in: context ]
]

{ #category : 'exponent' }
Decimal >> sameQuantum: aNumber [
	"Tell whether both of us have the same exponent. Two infinities do, and two NaNs."

	^ self quantumKey = aNumber asDecimalOperand quantumKey
]

{ #category : 'exponent' }
Decimal >> scaleB: aNumber [

	^ self scaleB: aNumber in: DecimalContext current
]

{ #category : 'exponent' }
Decimal >> scaleB: aNumber in: aDecimalContext [
	"Answer me with aNumber, an integer, added to my exponent."

	^ self with: aNumber in: aDecimalContext do: [ :other |
			  | limit |
			  limit := aDecimalContext maximumExponent + aDecimalContext precision * 2.
			  self
				  withInteger: other
				  upTo: limit
				  in: aDecimalContext
				  do: [ :shift | self scaledBy: shift in: aDecimalContext ] ]
]

{ #category : 'private' }
Decimal >> scaledBy: anInteger in: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'printing' }
Decimal >> scientificString [
	"Answer my text in scientific notation, the same as printString."

	^ String streamContents: [ :stream | self printOn: stream engineering: false ]
]

{ #category : 'digits' }
Decimal >> shift: aNumber [

	^ self shift: aNumber in: DecimalContext current
]

{ #category : 'digits' }
Decimal >> shift: aNumber in: aDecimalContext [
	"Answer me with my digits moved by aNumber places, to the left when it is positive. Zeros come in, and what leaves the precision is lost."

	^ self with: aNumber in: aDecimalContext do: [ :other |
			  self
				  withInteger: other
				  upTo: aDecimalContext precision
				  in: aDecimalContext
				  do: [ :places | self shiftedBy: places precision: aDecimalContext precision ] ]
]

{ #category : 'private' }
Decimal >> shiftedBy: anInteger precision: anotherInteger [

	^ self subclassResponsibility
]

{ #category : 'testing' }
Decimal >> signBit [
	"Answer 1 when I have a minus, as -0 has too."

	^ negative asBit
]

{ #category : 'private' }
Decimal >> signOfOne [

	^ negative
		  ifTrue: [ -1 ]
		  ifFalse: [ 1 ]
]

{ #category : 'private' }
Decimal >> signOfZeroIn: aDecimalContext else: aBoolean [
	"Answer whether the result is negative: aBoolean, but for a zero, which is what 0 + myself gives."

	^ aBoolean
]

{ #category : 'private' }
Decimal >> signed: aBoolean in: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'functions' }
Decimal >> sqrt [

	^ self squareRoot
]

{ #category : 'functions' }
Decimal >> squareRoot [

	^ self squareRootIn: DecimalContext current
]

{ #category : 'functions' }
Decimal >> squareRootIn: aDecimalContext [
	"Answer my square root, rounded to the nearest number and half to even, whatever the rounding of the context. It is an invalid operation when I am negative."

	^ self in: aDecimalContext do: [
			  (negative and: [ self isZero not ])
				  ifTrue: [ aDecimalContext invalid: 'The square root of a negative number' ]
				  ifFalse: [ self positiveSquareRootIn: aDecimalContext ] ]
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

{ #category : 'arithmetic' }
Decimal >> subtract: aNumber [

	^ self subtract: aNumber in: DecimalContext current
]

{ #category : 'arithmetic' }
Decimal >> subtract: aNumber in: aDecimalContext [

	^ self with: aNumber in: aDecimalContext do: [ :other | self plus: other negative: other isSigned not in: aDecimalContext ]
]

{ #category : 'private' }
Decimal >> times: aDecimal in: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'private' }
Decimal >> totalOrderFrom: aDecimal [

	| order |
	negative = aDecimal isSigned ifFalse: [ ^ self signOfOne ].
	order := self rankInTotalOrder - aDecimal rankInTotalOrder.
	order = 0 ifTrue: [ order := self magnitudeTotalOrderFrom: aDecimal ].
	^ order sign * self signOfOne
]

{ #category : 'rounding' }
Decimal >> trimmed [
	"Answer my value without zeros at the end of its fraction: 1.200 gives 1.2, and 1200 stays. With a positive exponent every zero at the end goes. Nothing is rounded."

	^ self
]

{ #category : 'truncation and round off' }
Decimal >> truncateTo: aNumber [

	^ (self quotientBy: aNumber rounded: #down) asDecimal * aNumber
]

{ #category : 'truncation and round off' }
Decimal >> truncated [
	"Answer my integer part as an Integer. Nothing is lost but what comes after the point."

	^ self integerRounded: #down
]

{ #category : 'private' }
Decimal >> wholeQuotientBy: aDecimal in: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'private' }
Decimal >> with: aNumber in: aDecimalContext do: aBlock [
	"Answer the value of aBlock for the operand aNumber, or the NaN that the operation gives when one of us is a NaN."

	| other |
	other := aNumber asDecimalOperand.
	^ (self nanWith: other) ifNil: [ aBlock value: other ] ifNotNil: [ :nan | aDecimalContext resultForNaN: nan ]
]

{ #category : 'private' }
Decimal >> withInteger: aDecimal upTo: aLimit in: aDecimalContext do: aBlock [
	"Answer the value of aBlock for the integer that aDecimal is. It is an invalid operation when it has an exponent other than 0, or is farther from zero than aLimit."

	| value |
	value := aDecimal plainInteger.
	^ (value isNotNil and: [ value abs <= aLimit ])
		  ifTrue: [ aBlock value: value ]
		  ifFalse: [ aDecimalContext invalid: 'The second operand must be an integer that is not too large' ]
]

{ #category : 'private' }
Decimal >> withSign: aBoolean [

	^ self subclassResponsibility
]

{ #category : 'private' }
Decimal >> withoutTrailingZerosIn: aDecimalContext [

	^ self subclassResponsibility
]

{ #category : 'private' }
Decimal >> wordIn: aDecimalFormat [

	^ self subclassResponsibility
]
