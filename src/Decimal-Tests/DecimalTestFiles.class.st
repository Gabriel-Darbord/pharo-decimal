"
I give the official test cases of the General Decimal Arithmetic, version 2.62, by Mike Cowlishaw. They are at https://speleotrove.com/decimal/dectest.zip

Their files say ""All rights reserved"" and give no licence, so they are not in this repository. I download the archive once, and refuse it when its checksum is not the one I know.

The archive is kept in the directory that the environment variable DECIMAL_TEST_DATA names, or else in `decimal-test-data`, in the working directory of the image.
"
Class {
	#name : 'DecimalTestFiles',
	#superclass : 'Object',
	#classVars : [
		'Texts'
	],
	#category : 'Decimal-Tests-Files',
	#package : 'Decimal-Tests',
	#tag : 'Files'
}

{ #category : 'private' }
DecimalTestFiles class >> archiveBytes [

	| file bytes |
	file := self directory / 'dectest.zip'.
	file exists
		ifTrue: [ bytes := self check: file binaryReadStream contents ]
		ifFalse: [
				bytes := self check: self download.
				file parent ensureCreateDirectory.
				file binaryWriteStreamDo: [ :stream | stream nextPutAll: bytes ] ].
	^ bytes
]

{ #category : 'private' }
DecimalTestFiles class >> check: aByteArray [

	| found |
	found := (SHA256 hashMessage: aByteArray) hex.
	found = self checksum ifFalse: [ self error: 'The archive of the test cases is another one: its SHA-256 is ' , found ].
	^ aByteArray
]

{ #category : 'accessing' }
DecimalTestFiles class >> checksum [
	"Answer the SHA-256 of the archive."

	^ 'b70a224cd52e82b7a8150aedac5efa2d0cb3941696fd829bdbe674f9f65c3926'
]

{ #category : 'accessing' }
DecimalTestFiles class >> directory [
	"Answer where the test data is kept."

	^ (Smalltalk os environment at: 'DECIMAL_TEST_DATA' ifAbsent: [ nil ])
		  ifNil: [ FileSystem workingDirectory / 'decimal-test-data' ]
		  ifNotNil: [ :path | path asFileReference ]
]

{ #category : 'private' }
DecimalTestFiles class >> download [

	^ ZnClient new
		  url: self url;
		  enforceHttpSuccess: true;
		  get;
		  contents
]

{ #category : 'accessing' }
DecimalTestFiles class >> names [
	"Answer the names of the files with cases, without their extension."

	^ self texts keys sorted
]

{ #category : 'private' }
DecimalTestFiles class >> readTexts [

	| archive texts |
	archive := ZipArchive new readFrom: self archiveBytes readStream.
	texts := Dictionary new.
	archive members do: [ :each |
			(each fileName endsWith: '.decTest') ifTrue: [
				texts at: (each fileName allButLast: 8) put: each contents asString withInternalLineEndings ] ].
	^ texts
]

{ #category : 'class initialization' }
DecimalTestFiles class >> reset [

	<script>
	Texts := nil
]

{ #category : 'accessing' }
DecimalTestFiles class >> textNamed: aString [

	^ self texts at: aString
]

{ #category : 'accessing' }
DecimalTestFiles class >> texts [
	"Answer the text of each file, by its name without the extension."

	^ Texts ifNil: [ Texts := self readTexts ]
]

{ #category : 'accessing' }
DecimalTestFiles class >> url [

	^ 'https://speleotrove.com/decimal/dectest.zip'
]
