"
I show how amounts of money are computed with decimal numbers: a tax, an invoice, and an amount shared in parts. The page docs/money.md explains the same computations.
"
Class {
	#name : 'DecimalMoneyTest',
	#superclass : 'TestCase',
	#category : 'Decimal-Tests-Numbers',
	#package : 'Decimal-Tests',
	#tag : 'Numbers'
}

{ #category : 'private' }
DecimalMoneyTest >> share: aDecimal among: anInteger [
	"Answer anInteger amounts whose sum is aDecimal. They differ by one unit of the last digit at most, and the first ones get what is left over."

	| units unit |
	unit := Decimal coefficient: 1 exponent: aDecimal exponent.
	units := aDecimal coefficient.
	^ (1 to: anInteger) collect: [ :index | unit * (units // anInteger + (index <= (units \\ anInteger)) asBit) ]
]

{ #category : 'tests' }
DecimalMoneyTest >> testInvoiceWhoseLinesGiveItsSum [
	"Each line is rounded before it is added. The sum of the exact lines is 0.01 less, and the reader of the invoice could not find it again."

	| lines rounded |
	lines := #( '3 0.335' '1 7.055' '2 1.115' ) collect: [ :line |
			         | parts |
			         parts := line substrings collect: [ :each | each asDecimal ].
			         parts first * parts last ].
	rounded := lines collect: [ :each | each roundedTo: 2 mode: #halfUp ].
	self assert: (rounded collect: [ :each | each printString ]) equals: #( '1.01' '7.06' '2.23' ).
	self assert: rounded sum printString equals: '10.30'.
	self assert: (lines sum roundedTo: 2 mode: #halfUp) printString equals: '10.29'
]

{ #category : 'tests' }
DecimalMoneyTest >> testShareAnAmount [

	| shares |
	shares := self share: '100.00' asDecimal among: 3.
	self assert: (shares collect: [ :each | each printString ] as: Array) equals: #( '33.34' '33.33' '33.33' ).
	self assert: shares sum printString equals: '100.00'.
	self assert: (self share: '0.05' asDecimal among: 7) sum equals: '0.05' asDecimal
]

{ #category : 'tests' }
DecimalMoneyTest >> testTax [

	| price tax |
	price := '19.99' asDecimal.
	tax := price * '0.055' asDecimal roundedTo: 2 mode: #halfUp.
	self assert: tax printString equals: '1.10'.
	self assert: (price + tax) printString equals: '21.09'.
	"The price before the tax, from the price that the customer pays."
	self assert: ('21.09' asDecimal / '1.055' asDecimal roundedTo: 2 mode: #halfUp) printString equals: '19.99'
]
