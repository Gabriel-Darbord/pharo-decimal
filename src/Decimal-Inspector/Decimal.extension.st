Extension { #name : 'Decimal' }

{ #category : '*Decimal-Inspector' }
Decimal >> inspectDecimalIn: aSpecBuilder [
	"The pane of the Inspector: the parts of the number, one in each row."

	<inspectorPresentationOrder: 30 title: 'Decimal'>
	| builder |
	builder := StSimpleInspectorBuilder on: aSpecBuilder.
	self inspectorRows do: [ :row | builder key: row key value: row value ].
	^ builder table
]

{ #category : '*Decimal-Inspector' }
Decimal >> inspectorRows [
	"Answer what the pane of the Inspector shows, as associations of a name and a value."

	^ OrderedCollection new
		  add: #self -> self;
		  add: #class -> self numberClass;
		  yourself
]
