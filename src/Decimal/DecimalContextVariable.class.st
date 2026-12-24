"
I hold the decimal context of each process. A process that asks for its context before it has one gets a copy of the default context, so no two processes share one.

Use the messages of the class DecimalContext instead of me:

	DecimalContext current precision
"
Class {
	#name : 'DecimalContextVariable',
	#superclass : 'ProcessLocalVariable',
	#category : 'Decimal-Context',
	#package : 'Decimal',
	#tag : 'Context'
}

{ #category : 'evaluating' }
DecimalContextVariable class >> value: aDecimalContext during: aBlock [

	^ self soleInstance value: aDecimalContext during: aBlock
]

{ #category : 'accessing' }
DecimalContextVariable >> default [
	"Keep the context in the process, so that it remembers its signals and what is changed in it."

	| context |
	context := DecimalContext default.
	self value: context.
	^ context
]

{ #category : 'evaluating' }
DecimalContextVariable >> value: aDecimalContext during: aBlock [

	| process previous |
	process := Processor activeProcess.
	previous := process psValueAt: index.
	process psValueAt: index put: aDecimalContext.
	^ aBlock ensure: [ process psValueAt: index put: previous ]
]
