Extension { #name : 'Decimal' }

{ #category : '*Decimal-JSON' }
Decimal class >> fromSton: stonReader [

	| text |
	text := stonReader parseListSingleton.
	^ (text isString ifTrue: [ self readWhole: text ]) ifNil: [ stonReader error: 'the text of a decimal number expected' ]
]

{ #category : '*Decimal-JSON' }
Decimal >> neoJsonOn: neoJSONWriter [
	"NeoJSON sends me this to write a number. The message for integers prints any number as it is, where the one for floats can round it."

	self isFinite ifFalse: [ ^ neoJSONWriter error: 'JSON has no ' , self printString ].
	neoJSONWriter writeInteger: self
]

{ #category : '*Decimal-JSON' }
Decimal class >> stonName [
	"The same name for all my subclasses, so that they can change."

	^ #Decimal
]

{ #category : '*Decimal-JSON' }
Decimal >> stonOn: stonWriter [
	"In JSON I am a number with all my digits, and in STON the text of one: Decimal['19.990']. A number in STON is a float for its reader. The message for integers prints any number as it is."

	stonWriter jsonMode ifFalse: [ ^ stonWriter writeObject: self listSingleton: self printString ].
	self isFinite ifFalse: [ ^ stonWriter error: 'JSON has no ' , self printString ].
	stonWriter writeInteger: self
]
