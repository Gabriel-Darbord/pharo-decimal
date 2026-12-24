"
I am the common class of the signals of decimal numbers, but for the division by zero, which is a ZeroDivide of Pharo. To handle them all, handle ArithmeticError.
"
Class {
	#name : 'DecimalError',
	#superclass : 'ArithmeticError',
	#traits : 'TDecimalSignal',
	#classTraits : 'TDecimalSignal classTrait',
	#category : 'Decimal-Signals',
	#package : 'Decimal',
	#tag : 'Signals'
}

{ #category : 'accessing' }
DecimalError class >> signalName [

	^ self subclassResponsibility
]
