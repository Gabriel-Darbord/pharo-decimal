"
The result is subnormal and not exact: it was too close to zero for the exponents of the context.
"
Class {
	#name : 'DecimalUnderflow',
	#superclass : 'DecimalError',
	#category : 'Decimal-Signals',
	#package : 'Decimal',
	#tag : 'Signals'
}

{ #category : 'accessing' }
DecimalUnderflow class >> signalName [

	^ #underflow
]
