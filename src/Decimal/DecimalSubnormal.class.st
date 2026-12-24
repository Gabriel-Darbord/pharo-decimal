"
The result, before it was rounded, was not zero and smaller than the smallest normal number of the context. It may have fewer digits than the precision.
"
Class {
	#name : 'DecimalSubnormal',
	#superclass : 'DecimalError',
	#category : 'Decimal-Signals',
	#package : 'Decimal',
	#tag : 'Signals'
}

{ #category : 'accessing' }
DecimalSubnormal class >> signalName [

	^ #subnormal
]
