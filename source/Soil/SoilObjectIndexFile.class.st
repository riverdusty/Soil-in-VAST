Class {
	#name : 'SoilObjectIndexFile',
	#superclass : 'SoilSegmentFile',
	#instVars : [
		'currentLastObjectIndex'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilObjectIndexFile >> at: index [

	stream position: (self indexPositionAt: index).
	^(stream next: self objectIndexSize) soilAsInteger
]

{ #category : 'Not categorized' }
SoilObjectIndexFile >> at: index putPosition: position [

	(position > 0) ifFalse: [^self error: 'Soil: object index position must be > 0'].
	stream position: (self indexPositionAt: index).
	stream nextPutAll: (position asByteArrayOfSize: self objectIndexSize).
	stream flush
]

{ #category : 'Not categorized' }
SoilObjectIndexFile >> basicLastObjectIndex: anInteger [

	stream position: self headerSize.
	stream nextPutAll: (anInteger asByteArrayOfSize: self objectIndexSize).
	stream flush
]

{ #category : 'Not categorized' }
SoilObjectIndexFile >> indexPositionAt: anInteger [

	(anInteger > 0) ifFalse: [^self error: 'Soil: object index must be > 0'].
	^self headerSize + self objectIndexSize + (anInteger - 1 * self objectIndexSize)
]

{ #category : 'Not categorized' }
SoilObjectIndexFile >> initializeStart [

	currentLastObjectIndex := 0.
	self basicLastObjectIndex: 0.
	self at: 1 putPosition: 1
]

{ #category : 'Not categorized' }
SoilObjectIndexFile >> lastObjectIndex [

	stream position: self headerSize.
	^(stream next: self objectIndexSize) soilAsInteger
]

{ #category : 'Not categorized' }
SoilObjectIndexFile >> lastObjectIndex: anInteger [

	self basicLastObjectIndex: anInteger.
	currentLastObjectIndex := anInteger
]

{ #category : 'Not categorized' }
SoilObjectIndexFile >> nextIndex [

	^self lastObjectIndex + 1
]

{ #category : 'Not categorized' }
SoilObjectIndexFile >> objectIndexSize [

	^8
]

{ #category : 'Not categorized' }
SoilObjectIndexFile >> path [

	^path ifNil: [(segment path / 'index') pathString]
]

{ #category : 'Not categorized' }
SoilObjectIndexFile >> positionAt: anInteger [

	stream position: (self indexPositionAt: anInteger).
	^(stream next: self objectIndexSize) soilAsInteger
]

{ #category : 'Not categorized' }
SoilObjectIndexFile >> prefix [
	"ByteArray of 'SOIL|OBJECT INDEX' (17 bytes)."

	^#[83 79 73 76 124 79 66 74 69 67 84 32 73 78 68 69 88]
]
