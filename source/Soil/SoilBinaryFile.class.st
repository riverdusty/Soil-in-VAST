Class {
	#name : 'SoilBinaryFile',
	#superclass : 'Object',
	#instVars : [
		'stream'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilBinaryFile >> close [

	stream ifNotNil: [stream close. stream := nil]
]

{ #category : 'Not categorized' }
SoilBinaryFile >> flush [

	stream flush
]

{ #category : 'Not categorized' }
SoilBinaryFile >> headerSize [

	^self prefix size
]

{ #category : 'Not categorized' }
SoilBinaryFile >> initializeFilesystem [

	self initializeHeader.
	self initializeStart.
	self flush
]

{ #category : 'Not categorized' }
SoilBinaryFile >> initializeHeader [

	self stream position: 0.
	self stream nextPutAll: self prefix
]

{ #category : 'Not categorized' }
SoilBinaryFile >> initializeStart [
	"subclasses may write reserved bytes after the header"

	^self
]

{ #category : 'Not categorized' }
SoilBinaryFile >> isOpen [

	^stream notNil and: [stream isOpen]
]

{ #category : 'Not categorized' }
SoilBinaryFile >> open [
	"Force the underlying stream to open (the lazy #stream getter opens it).
	 File methods reference the stream ivar directly, so it must be populated
	 before use after a reopen (initializeFilesystem opens it during create)."

	self stream.
	^self
]

{ #category : 'Not categorized' }
SoilBinaryFile >> prefix [

	^self subclassResponsibility
]

{ #category : 'Not categorized' }
SoilBinaryFile >> readHeader [

	| readPrefix |
	stream position: 0.
	readPrefix := stream next: self prefix size.
	readPrefix = self prefix ifFalse: [^self error: 'Soil: incorrect file prefix']
]

{ #category : 'Not categorized' }
SoilBinaryFile >> stream [

	^stream ifNil: [stream := SoilLockableStream path: self path]
]

{ #category : 'Not categorized' }
SoilBinaryFile >> stream: aStream [

	stream := aStream
]
