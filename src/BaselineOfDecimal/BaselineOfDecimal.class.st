"
I say what the project is made of, for Metacello.

	Metacello new
		baseline: 'Decimal';
		repository: 'github://Gabriel-Darbord/pharo-decimal:main/src';
		load.

This loads the numbers, and their pane in the Inspector. The group `Core` loads the numbers alone. The group `Tests` adds the tests.
"
Class {
	#name : 'BaselineOfDecimal',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfDecimal',
	#package : 'BaselineOfDecimal'
}

{ #category : 'baselines' }
BaselineOfDecimal >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec
				package: 'Decimal';
				package: 'Decimal-Inspector' with: [ spec requires: #( 'Decimal' ) ];
				package: 'Decimal-Tests' with: [ spec requires: #( 'Decimal' 'Decimal-Inspector' ) ].
			spec
				group: 'Core' with: #( 'Decimal' );
				group: 'default' with: #( 'Core' 'Decimal-Inspector' );
				group: 'Tests' with: #( 'default' 'Decimal-Tests' ) ]
]
