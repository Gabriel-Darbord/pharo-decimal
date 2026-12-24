Extension { #name : 'DecimalFinite' }

{ #category : '*Decimal-Inspector' }
DecimalFinite >> inspectorRows [
	"The fraction is left out when it has too many digits to build it."

	| rows |
	rows := super inspectorRows
		        add: #coefficient -> coefficient;
		        add: #exponent -> exponent;
		        add: #digits -> (DecimalDigits countIn: coefficient);
		        add: #engineering -> self engineeringString;
		        yourself.
	self hasExactValue ifTrue: [ rows add: #fraction -> self asFraction ].
	rows add: #'smallest format' -> self smallestFormat.
	^ rows
]

{ #category : '*Decimal-Inspector' }
DecimalFinite >> smallestFormat [
	"Answer how many bits the smallest format of IEEE 754 has that holds all my digits and my exponent, or nil when none does."

	^ #( 32 64 128 )
		  detect: [ :width |
				  | context |
				  context := (DecimalFormat binary: width) context.
				  (DecimalDigits countIn: coefficient) <= context precision and: [
					  exponent between: context tinyExponent and: context topExponent ] ]
		  ifNone: [ nil ]
]
