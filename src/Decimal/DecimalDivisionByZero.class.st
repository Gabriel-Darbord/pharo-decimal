"
A finite number that is not zero was divided by zero. When I am not trapped, the result is an infinity. As a ZeroDivide, I am handled like the one of the other numbers of Pharo.

	[ 1 asDecimal / 0 ] on: ZeroDivide do: [ :error | error result ].   ""Infinity""
"
Class {
	#name : 'DecimalDivisionByZero',
	#superclass : 'ZeroDivide',
	#traits : 'TDecimalSignal',
	#classTraits : 'TDecimalSignal classTrait',
	#category : 'Decimal-Signals',
	#package : 'Decimal',
	#tag : 'Signals'
}

{ #category : 'accessing' }
DecimalDivisionByZero class >> signalName [

	^ #divisionByZero
]
