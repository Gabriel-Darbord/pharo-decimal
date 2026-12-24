"
I am one of the eight signals of the General Decimal Arithmetic, as an error. An operation raises me when its context traps me; otherwise the context only remembers my name.

I know the result that the operation has when I am not trapped, and the context. Resuming me goes on with that result:

	[ 1 asDecimal / 0 ] on: ZeroDivide do: [ :error | error resume ].   ""Infinity""
"
Trait {
	#name : 'TDecimalSignal',
	#instVars : [
		'context',
		'result'
	],
	#category : 'Decimal-Signals',
	#package : 'Decimal',
	#tag : 'Signals'
}

{ #category : 'accessing' }
TDecimalSignal classSide >> signalName [
	"Answer the name under which a context traps and remembers me."

	^ self explicitRequirement
]

{ #category : 'accessing' }
TDecimalSignal >> context [
	"Answer the context in which the operation ran."

	^ context
]

{ #category : 'accessing' }
TDecimalSignal >> context: aDecimalContext result: aDecimal [

	context := aDecimalContext.
	result := aDecimal
]

{ #category : 'exception description' }
TDecimalSignal >> defaultResumeValue [

	^ result
]

{ #category : 'testing' }
TDecimalSignal >> isResumable [

	^ true
]

{ #category : 'accessing' }
TDecimalSignal >> result [
	"Answer the number that the operation gives when I am not trapped."

	^ result
]

{ #category : 'accessing' }
TDecimalSignal >> signalName [

	^ self class signalName
]
