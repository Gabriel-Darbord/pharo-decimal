"
Some digits of the result were discarded, zeros included.

	(DecimalContext precision: 2) during: [ :context | '1.00' asDecimal + 0. context hasSignaled: #rounded ].   ""true""
"
Class {
	#name : 'DecimalRounded',
	#superclass : 'DecimalError',
	#category : 'Decimal-Signals',
	#package : 'Decimal',
	#tag : 'Signals'
}

{ #category : 'accessing' }
DecimalRounded class >> signalName [

	^ #rounded
]
