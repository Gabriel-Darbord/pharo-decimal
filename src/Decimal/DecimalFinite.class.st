"
I am a finite decimal number. My value is my coefficient times ten to the power of my exponent, with a minus sign when I am negative. The number 1.20 has the coefficient 120 and the exponent -2.

	Decimal coefficient: 120 exponent: -2.   ""1.20""
	'1E+3' asDecimal coefficient.   ""1""
	'-0.00' asDecimal isSigned.   ""true""

The exponent costs no memory, however large it is. An operation adds zeros to a coefficient only when they can change the result.
"
Class {
	#name : 'DecimalFinite',
	#superclass : 'Decimal',
	#instVars : [
		'coefficient',
		'exponent'
	],
	#category : 'Decimal-Numbers',
	#package : 'Decimal',
	#tag : 'Numbers'
}

{ #category : 'accessing' }
DecimalFinite class >> exactLimit [
	"Answer the largest exponent for which I am turned into an integer or a fraction. Such an integer has a hundred thousand digits, and takes some hundredths of a second to build."

	^ 100000
]

{ #category : 'instance creation' }
DecimalFinite class >> negative: aBoolean coefficient: anInteger exponent: anotherInteger [

	^ self basicNew setNegative: aBoolean coefficient: anInteger exponent: anotherInteger
]

{ #category : 'accessing' }
DecimalFinite >> adjustedExponent [
	"Answer the power of ten of my first digit, as in scientific notation: 2 for 120.5."

	^ exponent + (DecimalDigits countIn: coefficient) - 1
]

{ #category : 'private' }
DecimalFinite >> approximatePower: aDecimal negative: aBoolean in: aDecimalContext [
	"Answer e to the power of my logarithm times aDecimal."

	| precision largest |
	precision := aDecimalContext precision.
	"No digit of the exponent of e is above this place."
	largest := (DecimalDigits countIn: self adjustedExponent abs + 1) + 1 + aDecimal adjustedExponent.
	largest < (-1 - precision) ifTrue: [
			^ self
				  besideOneIn: aDecimalContext
				  rounding: aDecimalContext roundingRule
				  negative: aBoolean
				  below: self adjustedExponent >= 0 = aDecimal isSigned ].
	^ aDecimalContext
		  resultOf: [ :extra |
				  | digits bits product |
				  digits := precision + extra.
				  bits := DecimalApproximation bitsForDigits: digits + (largest max: 0) + (aDecimal adjustedExponent max: 0).
				  product := (self logarithmBits: bits) * aDecimal coefficient.
				  product := aDecimal exponent >= 0
					             ifTrue: [ product * (DecimalDigits tenTo: aDecimal exponent) ]
					             ifFalse: [ product // (DecimalDigits tenTo: aDecimal exponent negated) ].
				  aDecimal isSigned ifTrue: [ product := product negated ].
				  DecimalApproximation
					  exponentialOf: product
					  bits: bits
					  digits: digits
					  into: [ :number :power | self class negative: aBoolean coefficient: number exponent: power ] ]
		  rounding: aDecimalContext roundingRule
]

{ #category : 'converting' }
DecimalFinite >> asDecimalIn: aDecimalContext [

	^ aDecimalContext negative: negative coefficient: coefficient exponent: exponent
]

{ #category : 'converting' }
DecimalFinite >> asFloat [
	"Answer the Float nearest to me. It is an infinity or zero when I am beyond the numbers that a Float can hold."

	| place |
	place := self adjustedExponent.
	^ coefficient = 0 | (place < -400)
		  ifTrue: [
				  negative
					  ifTrue: [ Float negativeZero ]
					  ifFalse: [ 0.0 ] ]
		  ifFalse: [
				  place > 400
					  ifTrue: [ (DecimalInfinity negative: negative) asFloat ]
					  ifFalse: [ self exactValue asFloat ] ]
]

{ #category : 'converting' }
DecimalFinite >> asFraction [
	"Answer the integer or the reduced fraction equal to me. Nothing is rounded. It is an error when that would take more than a hundred thousand digits."

	^ self hasExactValue
		  ifTrue: [ self exactValue ]
		  ifFalse: [ self tooManyDigits ]
]

{ #category : 'converting' }
DecimalFinite >> asScaledDecimal [
	"Answer the ScaledDecimal equal to me, with as many digits after the point. It is an error when that would take more than a hundred thousand digits, also for a zero."

	exponent negated > self class exactLimit ifTrue: [ ^ self tooManyDigits ].
	^ self asScaledDecimal: (exponent negated max: 0)
]

{ #category : 'private' }
DecimalFinite >> besideOneIn: aDecimalContext rounding: aDecimalRounding negative: aBoolean below: isBelow [
	"Answer the rounded result of a function whose value is so near to one that only its side counts."

	| one |
	one := DecimalDigits tenTo: aDecimalContext precision + 1.
	^ aDecimalContext
		  negative: aBoolean
		  coefficient: (isBelow
				   ifTrue: [ one - 1 ]
				   ifFalse: [ one + 1 ])
		  exponent: -1 - aDecimalContext precision
		  rounding: aDecimalRounding
]

{ #category : 'accessing' }
DecimalFinite >> coefficient [
	"Answer my digits as an integer: 120 for 1.20."

	^ coefficient
]

{ #category : 'private' }
DecimalFinite >> decimalLogarithmIn: aDecimalContext [

	| digits place |
	digits := DecimalDigits countIn: coefficient.
	coefficient = (DecimalDigits tenTo: digits - 1) ifTrue: [
			place := self adjustedExponent.
			^ aDecimalContext
				  negative: place < 0
				  coefficient: place abs
				  exponent: 0
				  rounding: self halfEven ].
	^ self
		  logarithmIn: aDecimalContext
		  place: self logarithmPlace - 1
		  scaling: [ :logarithm :bits | (logarithm bitShift: bits) // (DecimalApproximation logarithmOfTen: bits) ]
]

{ #category : 'private' }
DecimalFinite >> divideBy: aDecimal in: aDecimalContext into: aBlock [
	"Answer the value of aBlock for the integer quotient, and for the digits and the exponent of the remainder, all without a sign. aDecimal is not zero."

	| place gap dividend divisor quotient |
	aDecimal isFinite ifFalse: [ ^ aBlock value: 0 value: coefficient value: exponent ].
	place := exponent min: aDecimal exponent.
	coefficient == 0 ifTrue: [ ^ aBlock value: 0 value: 0 value: place ].
	gap := self adjustedExponent - aDecimal adjustedExponent.
	gap > aDecimalContext precision ifTrue: [ ^ aDecimalContext invalid: 'The quotient has too many digits' ].
	dividend := coefficient * (DecimalDigits tenTo: exponent - place).
	gap < 0 ifTrue: [ ^ aBlock value: 0 value: dividend value: place ].
	divisor := aDecimal coefficient * (DecimalDigits tenTo: aDecimal exponent - place).
	quotient := dividend quo: divisor.
	^ quotient < (DecimalDigits tenTo: aDecimalContext precision)
		  ifTrue: [ aBlock value: quotient value: dividend - (quotient * divisor) value: place ]
		  ifFalse: [ aDecimalContext invalid: 'The quotient has too many digits' ]
]

{ #category : 'private' }
DecimalFinite >> engineeringPoint: anInteger [
	"Answer how many digits come before the point, one to three, so that the exponent is a multiple of three. A zero gets zeros after the point instead, so that its exponent is kept."

	^ coefficient = 0
		  ifTrue: [ anInteger + 1 \\ 3 - 1 ]
		  ifFalse: [ anInteger - 1 \\ 3 + 1 ]
]

{ #category : 'private' }
DecimalFinite >> exactPower: aDecimal digits: anInteger [
	"Answer the power without a sign when it is exact and has at most anInteger digits, else nil. I am a product of twos, fives and a rest, and each of the three is raised on its own. The power is n / d, reduced: the root must be exact for each, and only twos and fives can go below the point."

	| zeros place n d rest twos fives low coefficientOfResult digits |
	zeros := DecimalDigits trailingZerosIn: aDecimal coefficient atMost: aDecimal coefficient highBit.
	place := aDecimal exponent + zeros.
	n := aDecimal coefficient // (DecimalDigits tenTo: zeros).
	place negated > (coefficient highBit + 64) ifTrue: [ ^ nil ].
	d := 1.
	place >= 0
		ifTrue: [ n := n * (DecimalDigits tenTo: place) ]
		ifFalse: [
				| divisor |
				d := DecimalDigits tenTo: place negated.
				divisor := n gcd: d.
				n := n // divisor.
				d := d // divisor ].
	twos := coefficient lowBit - 1.
	rest := coefficient bitShift: twos negated.
	twos := twos + exponent.
	fives := exponent.
	[ rest \\ 5 = 0 ] whileTrue: [
			rest := rest // 5.
			fives := fives + 1 ].
	(twos \\ d = 0 and: [ fives \\ d = 0 ]) ifFalse: [ ^ nil ].
	rest > 1 ifTrue: [
			aDecimal isSigned ifTrue: [ ^ nil ].
			rest := (self exactRoot: d of: rest) ifNil: [ ^ nil ].
			rest highBit - 1 * n > (anInteger * 4) ifTrue: [ ^ nil ].
			rest := rest raisedToInteger: n ].
	aDecimal isSigned ifTrue: [ n := n negated ].
	twos := twos // d * n.
	fives := fives // d * n.
	low := twos min: fives.
	(twos - low > (anInteger * 4) or: [ fives - low > (anInteger * 2) ]) ifTrue: [ ^ nil ].
	coefficientOfResult := (rest bitShift: twos - low) * (5 raisedToInteger: fives - low).
	digits := DecimalDigits countIn: coefficientOfResult.
	digits > anInteger ifTrue: [ ^ nil ].
	zeros := (d = 1 and: [ n > 0 ])
		         ifTrue: [ low - (exponent * n) min: anInteger - digits ]
		         ifFalse: [ 0 ].
	^ self class negative: false coefficient: coefficientOfResult * (DecimalDigits tenTo: zeros) exponent: low - zeros
]

{ #category : 'private' }
DecimalFinite >> exactProductWith: aDecimal [

	aDecimal isFinite ifFalse: [ ^ aDecimal exactProductWith: self ].
	^ self class
		  negative: negative ~~ aDecimal isSigned
		  coefficient: coefficient * aDecimal coefficient
		  exponent: exponent + aDecimal exponent
]

{ #category : 'private' }
DecimalFinite >> exactRoot: anInteger of: aNumber [
	"Answer the integer whose power is aNumber, which is more than one, or nil when there is none."

	| root |
	anInteger = 1 ifTrue: [ ^ aNumber ].
	anInteger > aNumber highBit ifTrue: [ ^ nil ].
	root := aNumber nthRootTruncated: anInteger.
	^ (root raisedToInteger: anInteger) = aNumber ifTrue: [ root ]
]

{ #category : 'private' }
DecimalFinite >> exactValue [
	"Answer the integer or the reduced fraction equal to me."

	| value zeros places twos |
	coefficient == 0 ifTrue: [ ^ 0 ].
	value := negative
		         ifTrue: [ coefficient negated ]
		         ifFalse: [ coefficient ].
	exponent = 0 ifTrue: [ ^ value ].
	exponent > 0 ifTrue: [ ^ value * (DecimalDigits tenTo: exponent) ].
	zeros := DecimalDigits trailingZerosIn: coefficient atMost: exponent negated.
	zeros > 0 ifTrue: [ value := value quo: (DecimalDigits tenTo: zeros) ].
	places := exponent negated - zeros.
	places = 0 ifTrue: [ ^ value ].
	twos := value lowBit - 1 min: places.
	(twos > 0 or: [ value \\ 5 ~= 0 ]) ifFalse: [ ^ value / (DecimalDigits tenTo: places) ].
	"Without a zero at the end, the digits are not a multiple of both 2 and 5, so nothing more can be taken out of the fraction."
	^ Fraction numerator: (value bitShift: twos negated) denominator: ((DecimalDigits tenTo: places) bitShift: twos negated)
]

{ #category : 'accessing' }
DecimalFinite >> exponent [
	"Answer the power of ten of my last digit: -2 for 1.20."

	^ exponent
]

{ #category : 'private' }
DecimalFinite >> exponentialIn: aDecimalContext [

	| place precision limit |
	coefficient = 0 ifTrue: [ ^ Decimal one ].
	place := self adjustedExponent.
	precision := aDecimalContext precision.
	place < (-1 - precision) ifTrue: [
			^ self
				  besideOneIn: aDecimalContext
				  rounding: self halfEven
				  negative: false
				  below: negative ].
	limit := negative
		         ifTrue: [ 1 - aDecimalContext tinyExponent ]
		         ifFalse: [ aDecimalContext maximumExponent + 1 ].
	place > (DecimalDigits countIn: limit * 3) ifTrue: [
			^ aDecimalContext
				  negative: false
				  coefficient: 1
				  exponent: (negative
						   ifTrue: [ limit negated ]
						   ifFalse: [ limit ])
				  rounding: self halfEven ].
	^ aDecimalContext
		  resultOf: [ :extra |
				  | digits bits |
				  digits := precision + extra.
				  bits := DecimalApproximation bitsForDigits: digits + (place max: 0).
				  DecimalApproximation
					  exponentialOf: (self fixedPoint: bits)
					  bits: bits
					  digits: digits
					  into: [ :number :power | self class negative: false coefficient: number exponent: power ] ]
		  rounding: self halfEven
]

{ #category : 'private' }
DecimalFinite >> fixedPoint: bits [
	"Answer me as an integer that stands for a fraction of a power of two."

	| value |
	value := exponent >= 0
		         ifTrue: [ coefficient * (DecimalDigits tenTo: exponent) bitShift: bits ]
		         ifFalse: [ (coefficient bitShift: bits) // (DecimalDigits tenTo: exponent negated) ].
	^ negative
		  ifTrue: [ value negated ]
		  ifFalse: [ value ]
]

{ #category : 'private' }
DecimalFinite >> halfEven [

	^ DecimalRounding named: #halfEven
]

{ #category : 'private' }
DecimalFinite >> hasExactValue [
	"Tell whether the integer or the fraction equal to me is small enough to build. The place of the first digit decides, so that equal numbers give the same answer."

	^ coefficient = 0 or: [ self adjustedExponent abs <= self class exactLimit ]
]

{ #category : 'comparing' }
DecimalFinite >> hash [
	"Answer the hash of the integer or the fraction equal to me. When that would have too many digits to build it, the hash is that of my digits without the zeros at the end, and of their exponent."

	| zeros |
	coefficient = 0 ifTrue: [ ^ 0 hash ].
	self hasExactValue ifTrue: [ ^ self exactValue hash ].
	zeros := DecimalDigits trailingZerosIn: coefficient atMost: coefficient highBit.
	^ (coefficient // (DecimalDigits tenTo: zeros)) hash bitXor: (exponent + zeros) hash
]

{ #category : 'private' }
DecimalFinite >> integerRounded: aSymbol [

	| digits |
	coefficient = 0 ifTrue: [ ^ 0 ].
	self adjustedExponent > self class exactLimit ifTrue: [ ^ self tooManyDigits ].
	digits := (self withExponent: 0 rounding: (DecimalRounding named: aSymbol)) coefficient.
	^ negative
		  ifTrue: [ digits negated ]
		  ifFalse: [ digits ]
]

{ #category : 'private' }
DecimalFinite >> integralIn: aDecimalContext signaling: aBoolean [

	| result |
	exponent >= 0 ifTrue: [ ^ self ].
	result := self withExponent: 0 rounding: aDecimalContext roundingRule.
	^ aDecimalContext result: result inexact: (result magnitudeOrderFrom: self) ~= 0 rounded: (aBoolean and: [ coefficient ~= 0 ])
]

{ #category : 'testing' }
DecimalFinite >> isFinite [

	^ true
]

{ #category : 'testing' }
DecimalFinite >> isIntegral [

	^ coefficient = 0 or: [
			  exponent >= 0 or: [
				  self adjustedExponent >= 0 and: [ (DecimalDigits trailingZerosIn: coefficient atMost: exponent negated) = exponent negated ] ] ]
]

{ #category : 'testing' }
DecimalFinite >> isNormalIn: aDecimalContext [

	^ coefficient ~= 0 and: [ self adjustedExponent >= aDecimalContext minimumExponent ]
]

{ #category : 'private' }
DecimalFinite >> isOddIntegral [

	^ coefficient ~= 0 and: [ exponent <= 0 and: [ (coefficient // (DecimalDigits tenTo: exponent negated)) odd ] ]
]

{ #category : 'private' }
DecimalFinite >> isOne [

	^ (self magnitudeOrderFrom: Decimal one) = 0
]

{ #category : 'testing' }
DecimalFinite >> isPowerOfTwo [

	^ negative not and: [ self isIntegral and: [ exponent <= 0 and: [ self truncated isPowerOfTwo ] ] ]
]

{ #category : 'testing' }
DecimalFinite >> isSubnormalIn: aDecimalContext [

	^ coefficient ~= 0 and: [ self adjustedExponent < aDecimalContext minimumExponent ]
]

{ #category : 'testing' }
DecimalFinite >> isZero [

	^ coefficient == 0
]

{ #category : 'private' }
DecimalFinite >> lastDigits: anInteger [
	"Answer my last digits, anInteger of them at most."

	^ (DecimalDigits countIn: coefficient) > anInteger
		  ifTrue: [ coefficient \\ (DecimalDigits tenTo: anInteger) ]
		  ifFalse: [ coefficient ]
]

{ #category : 'private' }
DecimalFinite >> leadingExponentIn: aDecimalContext [

	^ coefficient = 0
		  ifTrue: [ aDecimalContext divisionByZeroOf: self result: (DecimalInfinity negative: true) ]
		  ifFalse: [ self adjustedExponent asDecimal asDecimalIn: aDecimalContext ]
]

{ #category : 'private' }
DecimalFinite >> logarithmBits: bits [
	"Answer my natural logarithm as an integer that stands for a fraction of a power of two."

	| digits |
	digits := DecimalDigits countIn: coefficient.
	^ DecimalApproximation
		  logarithmOf: coefficient
		  digits: digits
		  place: exponent + digits - 1
		  bits: bits
]

{ #category : 'private' }
DecimalFinite >> logarithmIn: aDecimalContext place: anInteger scaling: aBlock [

	^ aDecimalContext
		  resultOf: [ :extra |
				  | places bits number |
				  places := aDecimalContext precision + extra - anInteger max: 1.
				  bits := (DecimalApproximation bitsForDigits: places) + self adjustedExponent abs highBit + 8.
				  number := DecimalApproximation scaled: (aBlock value: (self logarithmBits: bits) value: bits) bits: bits digits: places.
				  self class negative: number < 0 coefficient: number abs exponent: places negated ]
		  rounding: self halfEven
]

{ #category : 'private' }
DecimalFinite >> logarithmPlace [
	"Answer a place that the first digit of my natural logarithm reaches at least. Near one, the logarithm is about as large as the distance to one."

	| place |
	place := self adjustedExponent.
	^ (place between: -1 and: 0)
		  ifTrue: [ (DecimalDigits countIn: (coefficient - (DecimalDigits tenTo: exponent negated)) abs) + exponent - 2 ]
		  ifFalse: [ (DecimalDigits countIn: place abs) - 1 ]
]

{ #category : 'private' }
DecimalFinite >> logicalBits: anInteger [

	| digits |
	(negative or: [ exponent ~= 0 ]) ifTrue: [ ^ nil ].
	digits := coefficient printString.
	(digits allSatisfy: [ :each | '01' includes: each ]) ifFalse: [ ^ nil ].
	^ Integer readFrom: (digits last: (digits size min: anInteger)) base: 2
]

{ #category : 'private' }
DecimalFinite >> longOver: divisor negative: aBoolean exponent: ideal in: aDecimalContext [
	"Divide once, with one digit more than the precision."

	| shift dividend scaled quotient |
	dividend := coefficient.
	scaled := divisor.
	shift := (DecimalDigits countIn: divisor) - (DecimalDigits countIn: dividend) + aDecimalContext precision + 1.
	shift >= 0
		ifTrue: [ dividend := dividend * (DecimalDigits tenTo: shift) ]
		ifFalse: [ scaled := divisor * (DecimalDigits tenTo: shift negated) ].
	quotient := dividend quo: scaled.
	^ self
		  quotient: quotient
		  isExact: quotient * scaled = dividend
		  shift: shift
		  negative: aBoolean
		  exponent: ideal
		  in: aDecimalContext
]

{ #category : 'private' }
DecimalFinite >> magnitudeOrderFrom: aDecimal [
	"Compare without the signs. When the exponents are not close, the first digits are compared by their place before any zero is added, so that a large exponent costs nothing."

	| other gap |
	other := aDecimal coefficient.
	gap := exponent - aDecimal exponent.
	(gap = 0 or: [ coefficient == 0 or: [ other == 0 ] ]) ifTrue: [ ^ (coefficient - other) sign ].
	(gap abs > 12 and: [ self adjustedExponent ~= aDecimal adjustedExponent ]) ifTrue: [
		^ (self adjustedExponent - aDecimal adjustedExponent) sign ].
	^ gap > 0
		  ifTrue: [ (coefficient * (DecimalDigits tenTo: gap) - other) sign ]
		  ifFalse: [ (coefficient - (other * (DecimalDigits tenTo: gap negated))) sign ]
]

{ #category : 'private' }
DecimalFinite >> magnitudeRaisedTo: aDecimal negative: aBoolean in: aDecimalContext [
	"Answer the power without my sign, and with the sign that aBoolean tells. aDecimal is not zero."

	| grows place limit exact |
	coefficient = 0 ifTrue: [
			^ aDecimal isSigned
				  ifTrue: [ DecimalInfinity negative: aBoolean ]
				  ifFalse: [ self class negative: aBoolean coefficient: 0 exponent: 0 ] ].
	self isOne ifTrue: [ ^ self oneRaisedTo: aDecimal negative: aBoolean in: aDecimalContext ].
	grows := self adjustedExponent >= 0 = aDecimal isSigned not.
	aDecimal isInfinite ifTrue: [
			^ grows
				  ifTrue: [ DecimalInfinity negative: aBoolean ]
				  ifFalse: [ self class negative: aBoolean coefficient: 0 exponent: 0 ] ].
	place := self logarithmPlace + aDecimal adjustedExponent.
	limit := grows
		         ifTrue: [ aDecimalContext maximumExponent + 1 ]
		         ifFalse: [ aDecimalContext tinyExponent - 1 ].
	place - 1 >= (DecimalDigits countIn: limit abs) ifTrue: [ ^ aDecimalContext negative: aBoolean coefficient: 1 exponent: limit ].
	exact := self exactPower: aDecimal digits: aDecimalContext precision + 1.
	exact ifNil: [ ^ self approximatePower: aDecimal negative: aBoolean in: aDecimalContext ].
	^ aDecimal isIntegral
		  ifTrue: [ aDecimalContext negative: aBoolean coefficient: exact coefficient exponent: exact exponent ]
		  ifFalse: [ aDecimalContext inexactNegative: aBoolean coefficient: exact coefficient exponent: exact exponent ]
]

{ #category : 'private' }
DecimalFinite >> magnitudeTotalOrderFrom: aDecimal [
	"Of two numbers with the same value, the one with the larger exponent comes last."

	| order |
	aDecimal isFinite ifFalse: [ ^ -1 ].
	order := self magnitudeOrderFrom: aDecimal.
	^ order = 0
		  ifTrue: [ exponent - aDecimal exponent ]
		  ifFalse: [ order ]
]

{ #category : 'private' }
DecimalFinite >> naturalLogarithmIn: aDecimalContext [

	self isOne ifTrue: [ ^ Decimal zero ].
	^ self logarithmIn: aDecimalContext place: self logarithmPlace scaling: [ :logarithm :bits | logarithm ]
]

{ #category : 'private' }
DecimalFinite >> nearRemainderBy: aDecimal in: aDecimalContext [

	aDecimal isZero ifTrue: [ ^ aDecimalContext invalid: 'A division by zero has no remainder' ].
	^ self divideBy: aDecimal in: aDecimalContext into: [ :quotient :rest :place |
			  | order divisor nearest |
			  order := (self class negative: false coefficient: rest * 2 exponent: place) orderFrom: aDecimal copyAbs.
			  (order > 0 or: [ order = 0 and: [ quotient odd ] ])
				  ifFalse: [ aDecimalContext negative: negative coefficient: rest exponent: place ]
				  ifTrue: [
						  divisor := aDecimal coefficient * (DecimalDigits tenTo: aDecimal exponent - place).
						  nearest := quotient + 1.
						  nearest = (DecimalDigits tenTo: aDecimalContext precision)
							  ifTrue: [ aDecimalContext invalid: 'The quotient has too many digits' ]
							  ifFalse: [ aDecimalContext negative: negative not coefficient: divisor - rest exponent: place ] ] ]
]

{ #category : 'testing' }
DecimalFinite >> numberClassIn: aDecimalContext [

	| name |
	name := coefficient = 0
		        ifTrue: [ 'Zero' ]
		        ifFalse: [
				        (self isSubnormalIn: aDecimalContext)
					        ifTrue: [ 'Subnormal' ]
					        ifFalse: [ 'Normal' ] ].
	^ (negative
		   ifTrue: [ '-' ]
		   ifFalse: [ '+' ]) , name
]

{ #category : 'private' }
DecimalFinite >> oneRaisedTo: aDecimal negative: aBoolean in: aDecimalContext [
	"The result is one. An integer power gives it as many zeros after the point as a multiplication does, and another power as many as the precision allows."

	| factor place smallest result |
	smallest := 1 - aDecimalContext precision.
	aDecimal isIntegral ifFalse: [
			result := self class negative: aBoolean coefficient: (DecimalDigits tenTo: smallest negated) exponent: smallest.
			^ aDecimalContext result: result inexact: true rounded: true ].
	factor := aDecimal isSigned
		          ifTrue: [ 0 ]
		          ifFalse: [
				          aDecimal adjustedExponent > 20
					          ifTrue: [ aDecimalContext precision ]
					          ifFalse: [ aDecimal truncated min: aDecimalContext precision ] ].
	place := exponent * factor max: smallest.
	result := self class negative: aBoolean coefficient: (DecimalDigits tenTo: place negated) exponent: place.
	^ aDecimalContext result: result inexact: false rounded: exponent * factor < smallest
]

{ #category : 'private' }
DecimalFinite >> orderFrom: aDecimal [

	| sign |
	aDecimal isFinite ifFalse: [ ^ (aDecimal orderFrom: self) negated ].
	(negative = aDecimal isSigned or: [ coefficient == 0 and: [ aDecimal isZero ] ]) ifFalse: [ ^ self signOfOne ].
	sign := self magnitudeOrderFrom: aDecimal.
	^ negative
		  ifTrue: [ sign negated ]
		  ifFalse: [ sign ]
]

{ #category : 'private' }
DecimalFinite >> orderFromFraction: aFraction [
	"Answer -1, 0 or 1 as orderFrom: does. The places of the first digits are enough when they are far apart."

	| place mine other |
	(coefficient = 0 or: [ negative ~~ (aFraction numerator < 0) ]) ifTrue: [
			^ coefficient = 0
				  ifTrue: [ aFraction numerator sign negated ]
				  ifFalse: [ self signOfOne ] ].
	place := (DecimalDigits countIn: aFraction numerator abs) - (DecimalDigits countIn: aFraction denominator).
	self adjustedExponent > place ifTrue: [ ^ self signOfOne ].
	self adjustedExponent < (place - 1) ifTrue: [ ^ self signOfOne negated ].
	mine := coefficient * aFraction denominator.
	other := aFraction numerator abs.
	exponent > 0
		ifTrue: [ mine := mine * (DecimalDigits tenTo: exponent) ]
		ifFalse: [ other := other * (DecimalDigits tenTo: exponent negated) ].
	^ (mine - other) sign * self signOfOne
]

{ #category : 'private' }
DecimalFinite >> over: aDecimal in: aDecimalContext [

	| sign ideal divisor |
	sign := negative ~~ aDecimal isSigned.
	aDecimal isFinite ifFalse: [ ^ aDecimalContext tinyZero: sign ].
	aDecimal isZero ifTrue: [ ^ self overZero: sign in: aDecimalContext ].
	ideal := exponent - aDecimal exponent.
	coefficient == 0 ifTrue: [ ^ aDecimalContext negative: sign coefficient: 0 exponent: ideal ].
	divisor := aDecimal coefficient.
	^ (coefficient isLarge or: [ divisor >= (DecimalDigits tenTo: 12) or: [ aDecimalContext precision > 72 ] ])
		  ifTrue: [
				  self
					  longOver: divisor
					  negative: sign
					  exponent: ideal
					  in: aDecimalContext ]
		  ifFalse: [
				  self
					  shortOver: divisor
					  negative: sign
					  exponent: ideal
					  in: aDecimalContext ]
]

{ #category : 'private' }
DecimalFinite >> overZero: aBoolean in: aDecimalContext [

	^ coefficient = 0
		  ifTrue: [ aDecimalContext invalid: 'Zero divided by zero' ]
		  ifFalse: [ aDecimalContext divisionByZeroOf: self result: (DecimalInfinity negative: aBoolean) ]
]

{ #category : 'private' }
DecimalFinite >> plainInteger [

	exponent = 0 ifFalse: [ ^ nil ].
	^ negative
		  ifTrue: [ coefficient negated ]
		  ifFalse: [ coefficient ]
]

{ #category : 'private' }
DecimalFinite >> plus: aDecimal negative: aBoolean in: aDecimalContext [
	"Add aDecimal, taken as negative when aBoolean is true, so that a subtraction is an addition too."

	| other otherExponent gap mine sum |
	aDecimal isFinite ifFalse: [ ^ aDecimal withSign: aBoolean ].
	other := aDecimal coefficient.
	otherExponent := aDecimal exponent.
	(coefficient == 0 or: [ other == 0 ]) ifTrue: [ ^ self plusWithZero: aDecimal negative: aBoolean in: aDecimalContext ].
	mine := coefficient.
	gap := exponent - otherExponent.
	gap = 0 ifFalse: [
			gap abs > (aDecimalContext precision + 40) ifTrue: [ ^ self plusFar: aDecimal negative: aBoolean in: aDecimalContext ].
			gap > 0
				ifTrue: [ mine := mine * (DecimalDigits tenTo: gap) ]
				ifFalse: [ other := other * (DecimalDigits tenTo: gap negated) ] ].
	negative == aBoolean ifTrue: [
		^ aDecimalContext negative: negative coefficient: mine + other exponent: (exponent min: otherExponent) ].
	sum := mine - other.
	sum == 0 ifTrue: [
		^ aDecimalContext
			  negative: aDecimalContext roundingRule makesZeroNegative
			  coefficient: 0
			  exponent: (exponent min: otherExponent) ].
	^ sum > 0
		  ifTrue: [ aDecimalContext negative: negative coefficient: sum exponent: (exponent min: otherExponent) ]
		  ifFalse: [ aDecimalContext negative: aBoolean coefficient: sum negated exponent: (exponent min: otherExponent) ]
]

{ #category : 'private' }
DecimalFinite >> plus: anInteger over: aDivisor in: aDecimalContext [
	"Add the fraction, and round the exact sum once. When one of us is so much smaller that only its sign counts, a larger number with that sign takes its place, and no long row of zeros is made."

	| place mine smallest exact sum |
	coefficient = 0 ifTrue: [
			^ ((self class negative: anInteger < 0 coefficient: anInteger abs exponent: 0) over: aDivisor asDecimal in: aDecimalContext)
				  add: self
				  in: aDecimalContext ].
	place := (DecimalDigits countIn: anInteger abs) - (DecimalDigits countIn: aDivisor).
	smallest := (exponent min: self adjustedExponent - aDecimalContext precision) - 2.
	place < smallest ifTrue: [
		^ self add: (self class negative: anInteger < 0 coefficient: 1 exponent: smallest) in: aDecimalContext ].
	smallest := place - aDecimalContext precision - (DecimalDigits countIn: aDivisor) - 5.
	mine := self adjustedExponent < smallest
		        ifTrue: [ self class negative: negative coefficient: 1 exponent: smallest ]
		        ifFalse: [ self ].
	exact := mine exponent min: 0.
	sum := mine coefficient * (DecimalDigits tenTo: mine exponent - exact) * aDivisor.
	negative ifTrue: [ sum := sum negated ].
	sum := anInteger * (DecimalDigits tenTo: exact negated) + sum.
	^ sum = 0
		  ifTrue: [ self subtract: self in: aDecimalContext ]
		  ifFalse: [ (self class negative: sum < 0 coefficient: sum abs exponent: exact) over: aDivisor asDecimal in: aDecimalContext ]
]

{ #category : 'private' }
DecimalFinite >> plusFar: aDecimal negative: aBoolean in: aDecimalContext [
	"The exponents are far apart. When the smaller number is beyond every digit that counts, a one just after them has the same effect, and no long row of zeros is made."

	| high low place |
	high := self.
	low := aDecimal withSign: aBoolean.
	exponent < aDecimal exponent ifTrue: [
			high := low.
			low := self ].
	place := high exponent + ((DecimalDigits countIn: high coefficient) - aDecimalContext precision - 2 min: -1).
	low adjustedExponent < place ifTrue: [ low := self class negative: low isSigned coefficient: 1 exponent: place ].
	high := self class
		        negative: high isSigned
		        coefficient: high coefficient * (DecimalDigits tenTo: high exponent - low exponent)
		        exponent: low exponent.
	^ high plus: low negative: low isSigned in: aDecimalContext
]

{ #category : 'private' }
DecimalFinite >> plusWithZero: aDecimal negative: aBoolean in: aDecimalContext [
	"One of us is zero, or both. The exponent of the result is the smaller one, as far as the precision has place for the zeros."

	| place number numberIsNegative |
	place := exponent min: aDecimal exponent.
	(coefficient = 0 and: [ aDecimal isZero ]) ifTrue: [
			^ aDecimalContext
				  negative: (negative = aBoolean
						   ifTrue: [ negative ]
						   ifFalse: [ aDecimalContext roundingRule makesZeroNegative ])
				  coefficient: 0
				  exponent: place ].
	coefficient = 0
		ifTrue: [
				number := aDecimal.
				numberIsNegative := aBoolean ]
		ifFalse: [
				number := self.
				numberIsNegative := negative ].
	place := place max: number exponent - aDecimalContext precision - 1.
	^ aDecimalContext
		  negative: numberIsNegative
		  coefficient: number coefficient * (DecimalDigits tenTo: number exponent - place)
		  exponent: place
]

{ #category : 'private' }
DecimalFinite >> positiveSquareRootIn: aDecimalContext [
	"Take the root of an integer with enough digits, and an even exponent. When something is left, a last digit that is 0 or 5 grows by one, so that the rounding that follows is right."

	| square shift isExact root |
	coefficient = 0 ifTrue: [ ^ aDecimalContext negative: negative coefficient: 0 exponent: exponent // 2 ].
	square := exponent even
		          ifTrue: [ coefficient ]
		          ifFalse: [ coefficient * 10 ].
	shift := aDecimalContext precision + 1 - ((DecimalDigits countIn: square) + 1 // 2).
	isExact := true.
	shift >= 0
		ifTrue: [ square := square * (DecimalDigits tenTo: 2 * shift) ]
		ifFalse: [
				| unit kept |
				unit := DecimalDigits tenTo: -2 * shift.
				kept := square // unit.
				isExact := kept * unit = square.
				square := kept ].
	root := DecimalDigits squareRootOf: square.
	(isExact and: [ root * root = square ]) ifTrue: [
			^ aDecimalContext
				  negative: false
				  coefficient: (shift >= 0
						   ifTrue: [ root // (DecimalDigits tenTo: shift) ]
						   ifFalse: [ root * (DecimalDigits tenTo: shift negated) ])
				  exponent: exponent // 2
				  rounding: self halfEven ].
	root \\ 5 = 0 ifTrue: [ root := root + 1 ].
	^ aDecimalContext
		  negative: false
		  coefficient: root
		  exponent: exponent // 2 - shift
		  rounding: self halfEven
]

{ #category : 'private' }
DecimalFinite >> printDigits: digits pointAfter: anInteger on: aStream [

	anInteger <= 0 ifTrue: [
			aStream nextPutAll: '0.'.
			anInteger negated timesRepeat: [ aStream nextPut: $0 ].
			^ aStream nextPutAll: digits ].
	anInteger >= digits size ifTrue: [
			aStream nextPutAll: digits.
			^ anInteger - digits size timesRepeat: [ aStream nextPut: $0 ] ].
	aStream
		next: anInteger putAll: digits startingAt: 1;
		nextPut: $.;
		next: digits size - anInteger putAll: digits startingAt: anInteger + 1
]

{ #category : 'printing' }
DecimalFinite >> printOn: aStream engineering: aBoolean [
	"The point goes after the first digits when an exponent is written. A plain form is used when the exponent is not positive and at most five zeros follow the point."

	| digits left point |
	digits := coefficient printString.
	left := digits size + exponent.
	point := (exponent <= 0 and: [ left > -6 ])
		         ifTrue: [ left ]
		         ifFalse: [
				         aBoolean
					         ifTrue: [ self engineeringPoint: left ]
					         ifFalse: [ 1 ] ].
	negative ifTrue: [ aStream nextPut: $- ].
	self printDigits: digits pointAfter: point on: aStream.
	left = point ifTrue: [ ^ self ].
	aStream nextPut: $E.
	left > point ifTrue: [ aStream nextPut: $+ ].
	aStream print: left - point
]

{ #category : 'printing' }
DecimalFinite >> printOn: aStream showingDecimalPlaces: anInteger [
	"Print me with anInteger digits after the point, never with an exponent. As for the other numbers of Pharo, a half is rounded away from zero."

	| rounded digits |
	(coefficient ~= 0 and: [ self adjustedExponent > self class exactLimit ]) ifTrue: [ ^ self tooManyDigits ].
	rounded := self withExponent: (anInteger max: 0) negated rounding: (DecimalRounding named: #halfUp).
	(negative and: [ rounded isZero not ]) ifTrue: [ aStream nextPut: $- ].
	digits := rounded coefficient printString.
	self printDigits: digits pointAfter: digits size - (anInteger max: 0) on: aStream
]

{ #category : 'private' }
DecimalFinite >> quantizeLike: aDecimal in: aDecimalContext [

	^ aDecimal isInfinite
		  ifTrue: [ aDecimalContext invalid: 'An infinity has no exponent to take' ]
		  ifFalse: [ self quantizeTo: aDecimal exponent rounding: aDecimalContext roundingRule in: aDecimalContext ]
]

{ #category : 'private' }
DecimalFinite >> quantizeTo: anInteger rounding: aDecimalRounding in: aDecimalContext [

	| result |
	(anInteger between: aDecimalContext tinyExponent and: aDecimalContext maximumExponent) ifFalse: [
		^ aDecimalContext invalid: 'The exponent is out of the limits' ].
	(coefficient == 0 or: [
		 self adjustedExponent <= aDecimalContext maximumExponent and: [ self adjustedExponent - anInteger < aDecimalContext precision ] ])
		ifFalse: [ ^ aDecimalContext invalid: 'The result has too many digits' ].
	result := self withExponent: anInteger rounding: aDecimalRounding.
	(result adjustedExponent <= aDecimalContext maximumExponent and: [
		 (DecimalDigits countIn: result coefficient) <= aDecimalContext precision ]) ifFalse: [
		^ aDecimalContext invalid: 'The result has too many digits' ].
	result := result asDecimalIn: aDecimalContext.
	^ (coefficient == 0 or: [ anInteger <= exponent ])
		  ifTrue: [ result ]
		  ifFalse: [ aDecimalContext result: result inexact: (result magnitudeOrderFrom: self) ~= 0 rounded: true ]
]

{ #category : 'private' }
DecimalFinite >> quantumKey [

	^ exponent
]

{ #category : 'private' }
DecimalFinite >> quotient: anInteger isExact: isExact shift: shift negative: aBoolean exponent: ideal in: aDecimalContext [
	"The coefficient was divided after it got shift zeros. When the quotient is exact, take off the zeros that this put at its end. When something is left after it, a last digit 1 stands for it, so that the rounding that follows is right."

	| zeros |
	isExact ifFalse: [ ^ aDecimalContext negative: aBoolean coefficient: anInteger * 10 + 1 exponent: ideal - shift - 1 ].
	zeros := DecimalDigits trailingZerosIn: anInteger atMost: shift.
	^ aDecimalContext negative: aBoolean coefficient: (anInteger quo: (DecimalDigits tenTo: zeros)) exponent: ideal - shift + zeros
]

{ #category : 'private' }
DecimalFinite >> quotientBy: aNumber rounded: aSymbol [
	"Answer the integer near the exact quotient, on the side that aSymbol tells."

	| other place gap quotient dividend divisor isNegative |
	(aNumber isFraction and: [ aNumber isInteger not ]) ifTrue: [
		^ (self exactProductWith: aNumber denominator asDecimal) quotientBy: aNumber numerator rounded: aSymbol ].
	other := aNumber asDecimalOperand.
	other isFinite ifFalse: [ ^ self quotientBy: other withoutDigits: aSymbol ].
	other isZero ifTrue: [ ^ self overZero: negative ~~ other isSigned in: DecimalContext current ].
	coefficient = 0 ifTrue: [ ^ 0 ].
	gap := self adjustedExponent - other adjustedExponent.
	gap > self class exactLimit ifTrue: [ ^ self tooManyDigits ].
	place := exponent - other exponent.
	dividend := coefficient.
	divisor := other coefficient.
	gap < -1
		ifTrue: [ "The quotient is less than a tenth, and one tenth is rounded in the same way."
				dividend := 1.
				divisor := 10 ]
		ifFalse: [
				place > 0
					ifTrue: [ dividend := dividend * (DecimalDigits tenTo: place) ]
					ifFalse: [ divisor := divisor * (DecimalDigits tenTo: place negated) ] ].
	isNegative := negative ~~ other isSigned.
	quotient := dividend // divisor.
	(quotient * divisor < dividend and: [
			 (DecimalRounding named: aSymbol)
				 isAwayFromZero: quotient
				 negative: isNegative
				 discarding: dividend - (quotient * divisor)
				 of: divisor ]) ifTrue: [ quotient := quotient + 1 ].
	^ isNegative
		  ifTrue: [ quotient negated ]
		  ifFalse: [ quotient ]
]

{ #category : 'private' }
DecimalFinite >> remainderBy: aDecimal in: aDecimalContext [

	aDecimal isZero ifTrue: [ ^ aDecimalContext invalid: 'A division by zero has no remainder' ].
	^ self
		  divideBy: aDecimal
		  in: aDecimalContext
		  into: [ :quotient :rest :place | aDecimalContext negative: negative coefficient: rest exponent: place ]
]

{ #category : 'private' }
DecimalFinite >> rotatedBy: anInteger precision: anotherInteger [

	| digits places split |
	digits := self lastDigits: anotherInteger.
	places := anInteger \\ anotherInteger.
	split := DecimalDigits tenTo: anotherInteger - places.
	^ self class
		  negative: negative
		  coefficient: digits \\ split * (DecimalDigits tenTo: places) + (digits // split)
		  exponent: exponent
]

{ #category : 'private' }
DecimalFinite >> scaledBy: anInteger in: aDecimalContext [

	^ aDecimalContext negative: negative coefficient: coefficient exponent: exponent + anInteger
]

{ #category : 'initialization' }
DecimalFinite >> setNegative: aBoolean coefficient: anInteger exponent: anotherInteger [

	negative := aBoolean.
	coefficient := anInteger.
	exponent := anotherInteger
]

{ #category : 'private' }
DecimalFinite >> shiftedBy: anInteger precision: anotherInteger [

	| digits |
	digits := self lastDigits: anotherInteger.
	digits := anInteger < 0
		          ifTrue: [ digits // (DecimalDigits tenTo: anInteger negated) ]
		          ifFalse: [ digits * (DecimalDigits tenTo: anInteger) \\ (DecimalDigits tenTo: anotherInteger) ].
	^ self class negative: negative coefficient: digits exponent: exponent
]

{ #category : 'private' }
DecimalFinite >> shortOver: divisor negative: aBoolean exponent: ideal in: aDecimalContext [
	"Divide as one does by hand, but with a group of digits at each step. My coefficient is a small integer and divisor has at most 12 digits, so each step computes with small integers, of up to 18 digits. The digits found go in groups of 18 to head, the only number that can be a large integer.
	With a precision of more than 72 digits, one division of large integers takes less time."

	| precision count head group place digits shift rest step next |
	precision := aDecimalContext precision.
	count := DecimalDigits countIn: divisor.
	shift := (precision + count + 1 min: 18) - (DecimalDigits countIn: coefficient) max: 0.
	rest := coefficient * (DecimalDigits tenTo: shift).
	group := rest quo: divisor.
	rest := rest - (group * divisor).
	place := digits := DecimalDigits countIn: group.
	head := 0.
	[ rest == 0 or: [ digits >= precision ] ] whileFalse: [
			place = 18 ifTrue: [
					head := head * (DecimalDigits tenTo: 18) + group.
					group := place := 0 ].
			step := 18 - (count max: place) min: precision - digits.
			rest := rest * (DecimalDigits tenTo: step).
			next := rest quo: divisor.
			rest := rest - (next * divisor).
			group := group * (DecimalDigits tenTo: step) + next.
			place := place + step.
			digits := digits + step.
			shift := shift + step ].
	head == 0 ifFalse: [ group := head * (DecimalDigits tenTo: place) + group ].
	(rest == 0 or: [ digits > precision or: [ (aDecimalContext holdsExponent: ideal - shift + digits - 1) not ] ]) ifTrue: [
			^ self
				  quotient: group
				  isExact: rest == 0
				  shift: shift
				  negative: aBoolean
				  exponent: ideal
				  in: aDecimalContext ].
	^ aDecimalContext
		  negative: aBoolean
		  coefficient: group
		  discarding: rest
		  of: divisor
		  exponent: ideal - shift
]

{ #category : 'testing' }
DecimalFinite >> sign [

	^ coefficient = 0
		  ifTrue: [ 0 ]
		  ifFalse: [ self signOfOne ]
]

{ #category : 'private' }
DecimalFinite >> signOfZeroIn: aDecimalContext else: aBoolean [

	coefficient = 0 ifFalse: [ ^ aBoolean ].
	^ aBoolean and: [ aDecimalContext roundingRule makesZeroNegative ]
]

{ #category : 'private' }
DecimalFinite >> signed: aBoolean in: aDecimalContext [

	^ aDecimalContext negative: aBoolean coefficient: coefficient exponent: exponent
]

{ #category : 'private' }
DecimalFinite >> times: aDecimal in: aDecimalContext [

	aDecimal isFinite ifFalse: [ ^ aDecimal times: self in: aDecimalContext ].
	^ aDecimalContext
		  negative: negative ~~ aDecimal isSigned
		  coefficient: coefficient * aDecimal coefficient
		  exponent: exponent + aDecimal exponent
]

{ #category : 'private' }
DecimalFinite >> tooManyDigits [

	^ self error: 'The result has too many digits. Only a decimal number can hold it.'
]

{ #category : 'rounding' }
DecimalFinite >> trimmed [

	^ self withoutTrailingZerosUpTo: (exponent > 0
			   ifTrue: [ exponent + (DecimalDigits countIn: coefficient) ]
			   ifFalse: [ 0 ])
]

{ #category : 'private' }
DecimalFinite >> wholeQuotientBy: aDecimal in: aDecimalContext [

	| sign |
	sign := negative ~~ aDecimal isSigned.
	aDecimal isZero ifTrue: [ ^ self overZero: sign in: aDecimalContext ].
	aDecimal isInfinite ifTrue: [ ^ self class negative: sign coefficient: 0 exponent: 0 ].
	^ self
		  divideBy: aDecimal
		  in: aDecimalContext
		  into: [ :quotient :rest :place | aDecimalContext negative: sign coefficient: quotient exponent: 0 ]
]

{ #category : 'private' }
DecimalFinite >> withExponent: anInteger rounding: aDecimalRounding [
	"Answer me with anInteger as exponent, whatever the number of digits that takes. Nothing is signaled."

	| drop unit kept rest |
	drop := anInteger - exponent.
	(drop = 0 or: [ coefficient == 0 ]) ifTrue: [ ^ self class negative: negative coefficient: coefficient exponent: anInteger ].
	drop < 0 ifTrue: [
		^ self class negative: negative coefficient: coefficient * (DecimalDigits tenTo: drop negated) exponent: anInteger ].
	drop > (DecimalDigits countIn: coefficient)
		ifTrue: [ "What is discarded is less than a tenth of the last digit, and one tenth has the same effect."
				kept := 0.
				rest := 1.
				unit := 10 ]
		ifFalse: [
				unit := DecimalDigits tenTo: drop.
				kept := coefficient quo: unit.
				rest := coefficient - (kept * unit) ].
	(rest ~~ 0 and: [
			 aDecimalRounding
				 isAwayFromZero: kept
				 negative: negative
				 discarding: rest
				 of: unit ]) ifTrue: [ kept := kept + 1 ].
	^ self class negative: negative coefficient: kept exponent: anInteger
]

{ #category : 'private' }
DecimalFinite >> withSign: aBoolean [

	^ negative == aBoolean
		  ifTrue: [ self ]
		  ifFalse: [ self class negative: aBoolean coefficient: coefficient exponent: exponent ]
]

{ #category : 'private' }
DecimalFinite >> withoutTrailingZerosIn: aDecimalContext [

	^ self withoutTrailingZerosUpTo: (aDecimalContext clamp
			   ifTrue: [ aDecimalContext topExponent ]
			   ifFalse: [ aDecimalContext maximumExponent ])
]

{ #category : 'private' }
DecimalFinite >> withoutTrailingZerosUpTo: anInteger [
	"Answer me without the zeros at my end, as long as my exponent is not more than anInteger. A zero is 0 then."

	| zeros |
	coefficient == 0 ifTrue: [ ^ self class negative: negative coefficient: 0 exponent: 0 ].
	exponent >= anInteger ifTrue: [ ^ self ].
	zeros := DecimalDigits trailingZerosIn: coefficient atMost: anInteger - exponent.
	^ self class negative: negative coefficient: (coefficient quo: (DecimalDigits tenTo: zeros)) exponent: exponent + zeros
]

{ #category : 'private' }
DecimalFinite >> wordIn: aDecimalFormat [

	^ aDecimalFormat wordNegative: negative coefficient: coefficient exponent: exponent
]
