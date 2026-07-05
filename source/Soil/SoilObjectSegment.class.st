Class {
	#name : 'SoilObjectSegment',
	#superclass : 'Object',
	#instVars : [
		'id',
		'objectRepository',
		'objectFile',
		'indexFile'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilObjectSegment class >> new [

	^super new initialize
]

{ #category : 'Not categorized' }
SoilObjectSegment >> at: index [
	"Answer the persistent cluster record at index, or nil if unwritten."

	| pos rec |
	pos := indexFile positionAt: index.
	(pos = 0 or: [pos = 1]) ifTrue: [^nil].
	rec := objectFile recordAtPosition: pos.
	rec objectId: (SoilObjectId segment: id index: index).
	^rec
]

{ #category : 'Not categorized' }
SoilObjectSegment >> at: index putBytes: bytes [
	"Append bytes and map index to the append position. Answer the position."

	| pos |
	pos := objectFile appendBytes: bytes.
	indexFile at: index putPosition: pos.
	^pos
]

{ #category : 'Not categorized' }
SoilObjectSegment >> at: index putName: aString [
	"Store a class-name blob in the meta segment at index."

	| ws pos nameBytes |
	nameBytes := self stringToBytes: aString.
	ws := SoilWriteStream new.
	ws nextPutLengthEncodedInteger: nameBytes size.
	ws nextBytesPutAll: nameBytes.
	pos := objectFile appendBytes: ws contents.
	indexFile at: index putPosition: pos
]

{ #category : 'Not categorized' }
SoilObjectSegment >> close [

	objectFile ifNotNil: [objectFile close].
	indexFile ifNotNil: [indexFile close]
]

{ #category : 'Not categorized' }
SoilObjectSegment >> flush [

	objectFile ifNotNil: [objectFile flush].
	indexFile ifNotNil: [indexFile flush]
]

{ #category : 'Not categorized' }
SoilObjectSegment >> id [

	^id ifNil: [1]
]

{ #category : 'Not categorized' }
SoilObjectSegment >> id: anInteger [

	id := anInteger
]

{ #category : 'Not categorized' }
SoilObjectSegment >> initialize [

	^self
]

{ #category : 'Not categorized' }
SoilObjectSegment >> initializeFilesystem [

	self path ensureCreateDirectory.
	objectFile := SoilObjectFile new segment: self; yourself.
	objectFile initializeFilesystem.
	indexFile := SoilObjectIndexFile new segment: self; yourself.
	indexFile initializeFilesystem
]

{ #category : 'Not categorized' }
SoilObjectSegment >> isMeta [

	^id = 0
]

{ #category : 'Not categorized' }
SoilObjectSegment >> lastObjectIndex [

	^indexFile lastObjectIndex
]

{ #category : 'Not categorized' }
SoilObjectSegment >> lastObjectIndex: anInteger [

	indexFile lastObjectIndex: anInteger
]

{ #category : 'Not categorized' }
SoilObjectSegment >> nameAt: index [
	"Answer the class name String stored at meta index, or nil."

	| pos bytes |
	pos := indexFile positionAt: index.
	(pos = 0 or: [pos = 1]) ifTrue: [^nil].
	bytes := objectFile nameAtPosition: pos.
	^self stringFromBytes: bytes
]

{ #category : 'Not categorized' }
SoilObjectSegment >> newObjectId [
	"An uninitialized object id (index 0) in this segment."

	^SoilObjectId segment: self id index: 0
]

{ #category : 'Not categorized' }
SoilObjectSegment >> newObjectIndex [
	"Allocate and answer the next object index in this segment."

	| i |
	i := indexFile lastObjectIndex + 1.
	indexFile lastObjectIndex: i.
	^i
]

{ #category : 'Not categorized' }
SoilObjectSegment >> objectRepository: aRepository [

	objectRepository := aRepository
]

{ #category : 'Not categorized' }
SoilObjectSegment >> open [

	objectFile := SoilObjectFile new segment: self; yourself.
	objectFile open.
	indexFile := SoilObjectIndexFile new segment: self; yourself.
	indexFile open
]

{ #category : 'Not categorized' }
SoilObjectSegment >> path [

	^objectRepository path / 'segments' / self id asString
]

{ #category : 'Not categorized' }
SoilObjectSegment >> soil [

	^objectRepository soil
]

{ #category : 'Not categorized' }
SoilObjectSegment >> stringFromBytes: aByteArray [

	| s |
	s := String new: aByteArray size.
	1 to: aByteArray size do: [:i | s at: i put: (Character value: (aByteArray at: i))].
	^s
]

{ #category : 'Not categorized' }
SoilObjectSegment >> stringToBytes: aString [

	| b |
	b := ByteArray new: aString size.
	1 to: aString size do: [:i | b at: i put: (aString at: i) asInteger].
	^b
]
