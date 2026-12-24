Extension { #name : 'DecimalNaN' }

{ #category : '*Decimal-Inspector' }
DecimalNaN >> inspectorRows [

	^ super inspectorRows
		  add: #payload -> payload;
		  yourself
]
