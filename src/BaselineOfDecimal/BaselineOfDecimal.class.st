"
I say what the project is made of, for Metacello.

	Metacello new
		baseline: 'Decimal';
		repository: 'github://Gabriel-Darbord/pharo-decimal:main/src';
		load.

This loads the numbers, how STON reads and writes them, and their pane in the Inspector. It needs nothing but Pharo. The other groups are:

- `Core`: the same without the pane.
- `WithNeoJSON`: the same as without a group, NeoJSON at the version that I name, and a reader for it.
- `Tests`: all of it, with the tests.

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
			spec baseline: 'NeoJSON' with: [
					spec
						repository: 'github://svenvc/NeoJSON:11e274dd96dc9636cab90929937b7cd09719de7c/repository';
						loads: 'core' ].
			spec
				package: 'Decimal';
				package: 'Decimal-JSON' with: [ spec requires: 'Decimal' ];
				package: 'Decimal-Inspector' with: [ spec requires: #( 'Decimal' ) ];
				package: 'Decimal-NeoJSON' with: [ spec requires: #( 'Decimal-JSON' 'NeoJSON' ) ];
				package: 'Decimal-Tests' with: [ spec requires: #( 'Decimal-JSON' 'Decimal-Inspector' ) ];
				package: 'Decimal-NeoJSON-Tests' with: [ spec requires: #( 'Decimal-NeoJSON' 'Decimal-Tests' ) ].
			spec
				group: 'Core' with: #( 'Decimal' 'Decimal-JSON' );
				group: 'default' with: #( 'Core' 'Decimal-Inspector' );
				group: 'WithNeoJSON' with: #( 'default' 'Decimal-NeoJSON' );
				group: 'Tests' with: #( 'WithNeoJSON' 'Decimal-Tests' 'Decimal-NeoJSON-Tests' ) ]
]
