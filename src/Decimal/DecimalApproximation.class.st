"
I compute exponentials and logarithms for decimal numbers, to as many digits as I am asked for. All my methods are on the class side.

I work with integers that stand for a fraction of a power of two: with 10 bits, 1024 is one. The result of a method is wrong by a few of these units at most, so the callers ask for more bits than they need. They then look whether the digits after the last one leave a doubt about the rounding, and ask again with more digits when they do.

	DecimalApproximation bitsForDigits: 3.   ""31""
	(DecimalApproximation logarithmOfTen: 100) >> 97.   ""18""

The logarithms of 2 and 10 are kept, with the most bits that were ever asked for. They are replaced together, in one assignment, so that a process never sees the one without the other.
"
Class {
	#name : 'DecimalApproximation',
	#superclass : 'Object',
	#classVars : [
		'Logarithms'
	],
	#category : 'Decimal-Numbers',
	#package : 'Decimal',
	#tag : 'Numbers'
}

{ #category : 'private' }
DecimalApproximation class >> areaTangentOfInverse: anInteger bits: bits [
	"Answer the inverse hyperbolic tangent of 1 / anInteger: x + x^3/3 + x^5/5 + ..."

	| power square sum divisor |
	power := (1 bitShift: bits) // anInteger.
	square := anInteger * anInteger.
	sum := power.
	divisor := 3.
	[
		power := power // square.
		power > 0 ] whileTrue: [
			sum := sum + (power // divisor).
			divisor := divisor + 2 ].
	^ sum
]

{ #category : 'accessing' }
DecimalApproximation class >> bitsForDigits: anInteger [
	"Answer how many bits hold anInteger decimal digits after the point, with some more for the errors of the last ones."

	^ (anInteger * 3402 bitShift: -10) + 22
]

{ #category : 'computing' }
DecimalApproximation class >> exponentialOf: anInteger bits: bits [
	"Answer e to the power of anInteger, which stands for a number from 0 to 4. The number is halved many times, so that few terms of the series are needed, and the sum is squared as many times."

	| halvings working term sum divisor |
	halvings := (bits sqrt * 0.7) ceiling + 2.
	working := bits + halvings + 8.
	term := anInteger bitShift: 8.
	sum := (1 bitShift: working) + term.
	divisor := 2.
	[
		term := (term * (anInteger bitShift: 8) bitShift: working negated) // divisor.
		term > 0 ] whileTrue: [
			sum := sum + term.
			divisor := divisor + 1 ].
	halvings timesRepeat: [ sum := sum * sum bitShift: working negated ].
	^ sum bitShift: bits - working
]

{ #category : 'computing' }
DecimalApproximation class >> exponentialOf: anInteger bits: bits digits: digits into: aBlock [
	"Answer the value of aBlock for the coefficient, of about so many digits, and the exponent of e to the power of anInteger, which stands for any number. The error is less than one in the last digit of the coefficient."

	| ten exponent leading |
	ten := self logarithmOfTen: bits.
	exponent := anInteger // ten.
	leading := self exponentialOf: anInteger - (exponent * ten) bits: bits.
	^ aBlock value: (self scaled: leading bits: bits digits: digits - 1) value: exponent - digits + 1
]

{ #category : 'computing' }
DecimalApproximation class >> logarithmOf: anInteger bits: bits [
	"Answer the natural logarithm of anInteger, which stands for a number from 1 to 10. The logarithm of the nearest Float is right to some fifty bits. What it misses is the logarithm of a number very near to 1, which needs few terms."

	| guess rest ratio square term sum divisor one |
	one := 1 bitShift: bits.
	guess := ((anInteger bitShift: 60 - bits) / (1 bitShift: 60)) asFloat ln.
	guess := (guess * (1 bitShift: 52)) truncated bitShift: bits - 52.
	rest := (anInteger bitShift: bits) // (self exponentialOf: guess bits: bits) - one.
	ratio := (rest bitShift: bits) quo: 2 * one + rest.
	square := ratio * ratio bitShift: bits negated.
	term := ratio.
	sum := ratio.
	divisor := 3.
	[
		term := term * square quo: one.
		term = 0 ] whileFalse: [
			sum := sum + (term quo: divisor).
			divisor := divisor + 2 ].
	^ guess + (2 * sum)
]

{ #category : 'computing' }
DecimalApproximation class >> logarithmOf: coefficient digits: digits place: anInteger bits: bits [
	"Answer the natural logarithm of the decimal number with this coefficient, of so many digits, and with anInteger as the exponent of its first digit."

	| leading |
	leading := (coefficient bitShift: bits) // (DecimalDigits tenTo: digits - 1).
	^ (self logarithmOf: leading bits: bits) + (anInteger * (self logarithmOfTen: bits))
]

{ #category : 'constants' }
DecimalApproximation class >> logarithmOfTen: bits [

	^ (self logarithms: bits) at: 2
]

{ #category : 'private' }
DecimalApproximation class >> logarithms: bits [
	"Answer the logarithms of 2 and 10. They are sums of the area tangents of small fractions, which need few terms."

	| known working a b c |
	known := Logarithms ifNil: [ #( 0 0 0 ) ].
	known first < bits ifTrue: [
			working := bits * 5 // 4 + 64.
			a := self areaTangentOfInverse: 31 bits: working.
			b := self areaTangentOfInverse: 49 bits: working.
			c := self areaTangentOfInverse: 161 bits: working.
			known := {
				         (working - 32).
				         (14 * a + (10 * b) + (6 * c) bitShift: -32).
				         (46 * a + (34 * b) + (20 * c) bitShift: -32) }.
			Logarithms := known ].
	^ {
		  (known second bitShift: bits - known first).
		  (known third bitShift: bits - known first) }
]

{ #category : 'computing' }
DecimalApproximation class >> scaled: anInteger bits: bits digits: digits [
	"Answer the number that anInteger stands for, times ten to the power of digits, as the nearest integer."

	^ anInteger * (DecimalDigits tenTo: digits) + (1 bitShift: bits - 1) bitShift: bits negated
]
