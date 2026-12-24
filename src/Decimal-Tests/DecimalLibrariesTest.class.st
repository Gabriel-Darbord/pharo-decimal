"
I check the bytes of random numbers against those that other libraries write.

The script `scripts/random_formats.py` writes them to a file, with `bson` for the binary encoding and decNumber for the packed one. The environment variable `DECIMAL_RANDOM_FORMATS` gives the path of the file. Without it my test is skipped.
"
Class {
	#name : 'DecimalLibrariesTest',
	#superclass : 'DecimalCasesTest',
	#category : 'Decimal-Tests-Files',
	#package : 'Decimal-Tests',
	#tag : 'Files'
}

{ #category : 'private' }
DecimalLibrariesTest >> isRight: anArray [

	| bytes format |
	bytes := ByteArray readHexFrom: anArray second.
	format := anArray first = 'binary'
		          ifTrue: [ DecimalFormat binary: bytes size * 8 ]
		          ifFalse: [ DecimalFormat packed: bytes size * 8 ].
	^ (format decode: bytes) printString = anArray third and: [ (format encode: anArray third asDecimal) hex = anArray fourth ]
]

{ #category : 'tests' }
DecimalLibrariesTest >> testRandomFormats [
	"Each line has the encoding, some bytes, their number, and the bytes that this number is written to."

	| path failures |
	path := OSEnvironment current at: 'DECIMAL_RANDOM_FORMATS' ifAbsent: [ ^ self skip: 'DECIMAL_RANDOM_FORMATS names no file' ].
	failures := OrderedCollection new.
	path asFileReference contents linesDo: [ :line |
		(line isEmpty or: [ self isRight: line substrings ]) ifFalse: [ failures add: line ] ].
	self assert: failures isEmpty description: [
			'{1} numbers failed. {2}' format: {
					failures size.
					(String lf join: (failures first: (failures size min: 20))) } ]
]
