"
I read a text in the format of the official test cases, https://speleotrove.com/decimal/dtfile.html, and give its cases one after the other.

A line is a comment, a case, or a setting of the context for the cases that follow it, such as `precision: 9`.

	| cases |
	cases := OrderedCollection new.
	DecimalTestScript new casesIn: 'precision: 3
	divx001 divide 1 3 -> 0.333 Inexact Rounded' do: [ :each | cases add: each ].
	cases first failure
"
Class {
	#name : 'DecimalTestScript',
	#superclass : 'Object',
	#instVars : [
		'context'
	],
	#category : 'Decimal-Tests-Files',
	#package : 'Decimal-Tests',
	#tag : 'Files'
}

{ #category : 'reading' }
DecimalTestScript >> casesIn: aString do: aBlock [

	aString linesDo: [ :line |
			| tokens |
			tokens := self tokensIn: line.
			tokens ifNotEmpty: [
					(tokens first endsWith: ':')
						ifTrue: [ self set: tokens first asLowercase to: tokens second ]
						ifFalse: [ aBlock value: (DecimalTestCase tokens: tokens context: context copy clearSignals) ] ] ]
]

{ #category : 'initialization' }
DecimalTestScript >> initialize [

	super initialize.
	context := DecimalContext extendedDefault: 9
]

{ #category : 'private' }
DecimalTestScript >> quotedTokenIn: aStream [

	| quote token |
	quote := aStream next.
	token := aStream upTo: quote.
	[ aStream peekFor: quote ] whileTrue: [ token := token , quote asString , (aStream upTo: quote) ].
	^ token
]

{ #category : 'private' }
DecimalTestScript >> roundingNamed: aString [

	^ aString
		  caseOf: {
				  ([ 'half_even' ] -> [ #halfEven ]).
				  ([ 'half_up' ] -> [ #halfUp ]).
				  ([ 'half_down' ] -> [ #halfDown ]).
				  ([ '05up' ] -> [ #zeroFiveUp ]) }
		  otherwise: [ aString asSymbol ]
]

{ #category : 'private' }
DecimalTestScript >> set: aName to: aValue [

	aName = 'precision:' ifTrue: [ ^ context precision: aValue asInteger ].
	aName = 'maxexponent:' ifTrue: [ ^ context maximumExponent: aValue asInteger ].
	aName = 'minexponent:' ifTrue: [ ^ context minimumExponent: aValue asInteger ].
	aName = 'clamp:' ifTrue: [ ^ context clamp: aValue = '1' ].
	aName = 'rounding:' ifTrue: [ ^ context rounding: (self roundingNamed: aValue asLowercase) ].
	(#( 'version:' 'extended:' 'dectest:' ) includes: aName) ifFalse: [ self error: 'Unknown setting ' , aName ]
]

{ #category : 'private' }
DecimalTestScript >> tokensIn: aString [
	"Answer the parts between the blanks. A quoted part may have blanks, and its quote written twice stands for one. Two hyphens begin a comment."

	| stream tokens |
	stream := aString readStream.
	tokens := OrderedCollection new.
	[
		stream skipSeparators.
		stream atEnd ] whileFalse: [
			| token |
			('''"' includes: stream peek)
				ifTrue: [ token := self quotedTokenIn: stream ]
				ifFalse: [
						token := stream upToAnyOf: '	 '.
						(token beginsWith: '--') ifTrue: [ ^ tokens ] ].
			tokens add: token ].
	^ tokens
]
