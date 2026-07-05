Class {
	#name : 'SoilObjectFile',
	#superclass : 'SoilSegmentFile',
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilObjectFile >> appendBytes: aCollection [
	"Append aCollection at end of file; answer the position it was written at."

	| position |
	position := stream size.
	stream position: position.
	stream nextPutAll: aCollection.
	stream flush.
	^position
]

{ #category : 'Not categorized' }
SoilObjectFile >> basicAtPosition: anInteger length: length [

	stream position: anInteger.
	^stream next: length
]

{ #category : 'Not categorized' }
SoilObjectFile >> initializeFilesystem [

	super initializeFilesystem.
	self writeContentsToDisk
]

{ #category : 'Not categorized' }
SoilObjectFile >> initializeStart [
	"reserve the bytes between the header and the first record (segment
	 version area); records are appended after recordStart"

	stream position: self headerSize.
	stream nextPutAll: (ByteArray new: self recordStart - self headerSize)
]

{ #category : 'Not categorized' }
SoilObjectFile >> nameAtPosition: aPosition [
	"Read a length-encoded name blob written by #at:putName:. Answer bytes."

	| len |
	self stream position: aPosition.
	len := self stream nextLengthEncodedInteger.
	^self stream next: len
]

{ #category : 'Not categorized' }
SoilObjectFile >> path [

	^path ifNil: [(segment path / 'objects') pathString]
]

{ #category : 'Not categorized' }
SoilObjectFile >> prefix [
	"ByteArray of 'SOIL|OBJECT ' (12 bytes) - a literal so we need no String extension."

	^#[83 79 73 76 124 79 66 74 69 67 84 32]
]

{ #category : 'Not categorized' }
SoilObjectFile >> recordAtPosition: aPosition [

	self stream position: aPosition.
	^SoilPersistentClusterVersion readFrom: self stream
]

{ #category : 'Not categorized' }
SoilObjectFile >> recordStart [

	^(segment notNil and: [segment id = 0])
		ifTrue: [self headerSize + 16]
		ifFalse: [self headerSize + 8]
]

{ #category : 'Not categorized' }
SoilObjectFile >> size [

	^stream size
]

{ #category : 'Not categorized' }
SoilObjectFile >> versionSize [

	^8
]

{ #category : 'Not categorized' }
SoilObjectFile >> writeContentsToDisk [

	self isOpen ifTrue: [stream sync]
]
