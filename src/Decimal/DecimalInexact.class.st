"
Some digits of the result that were not zero were discarded, so the result is not exact.

	(DecimalContext new trap: #inexact) during: [ 1 asDecimal / 3 ].   ""raises me""
"
Class {
	#name : 'DecimalInexact',
	#superclass : 'DecimalError',
	#category : 'Decimal-Signals',
	#package : 'Decimal',
	#tag : 'Signals'
}

{ #category : 'accessing' }
DecimalInexact class >> signalName [

	^ #inexact
]
