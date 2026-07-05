Class {
	#name : 'SoilObjectRepository',
	#superclass : 'Object',
	#instVars : [
		'soil',
		'path',
		'metaSegment',
		'segments'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilObjectRepository class >> new [

	^super new initialize
]

{ #category : 'Not categorized' }
SoilObjectRepository >> at: anObjectId [

	^(self segmentAt: anObjectId segment) at: anObjectId index
]

{ #category : 'Not categorized' }
SoilObjectRepository >> at: anObjectId putBytes: bytes [

	^(self segmentAt: anObjectId segment) at: anObjectId index putBytes: bytes
]

{ #category : 'Not categorized' }
SoilObjectRepository >> close [

	metaSegment ifNotNil: [metaSegment close].
	self segments do: [:seg | seg close]
]

{ #category : 'Not categorized' }
SoilObjectRepository >> firstSegment [

	^self segments first
]

{ #category : 'Not categorized' }
SoilObjectRepository >> flush [

	metaSegment flush.
	self segments do: [:seg | seg flush]
]

{ #category : 'Not categorized' }
SoilObjectRepository >> initialize [

	segments := OrderedCollection new
]

{ #category : 'Not categorized' }
SoilObjectRepository >> initializeFilesystem [

	| firstSeg |
	(self path / 'segments') ensureCreateDirectory.
	segments := OrderedCollection new.
	metaSegment := SoilObjectSegment new id: 0; objectRepository: self; yourself.
	metaSegment initializeFilesystem.
	metaSegment lastObjectIndex: 0.
	firstSeg := SoilObjectSegment new id: 1; objectRepository: self; yourself.
	firstSeg initializeFilesystem.
	firstSeg lastObjectIndex: 1.
	segments add: firstSeg
]

{ #category : 'Not categorized' }
SoilObjectRepository >> loadSegments [

	| segDir |
	segDir := self path / 'segments'.
	segments := OrderedCollection new.
	metaSegment := nil.
	(segDir directories asSortedCollection: [:a :b | a basename asNumber <= b basename asNumber]) do: [:dir |
		| segId seg |
		segId := dir basename asNumber.
		seg := SoilObjectSegment new id: segId; objectRepository: self; yourself.
		seg open.
		segId = 0
			ifTrue: [metaSegment := seg]
			ifFalse: [segments add: seg]].
	^segments
]

{ #category : 'Not categorized' }
SoilObjectRepository >> metaSegment [

	^metaSegment
]

{ #category : 'Not categorized' }
SoilObjectRepository >> newObjectId [
	"An uninitialized object id (index 0) in the first data segment; the index
	 is allocated at commit time."

	^self firstSegment newObjectId
]

{ #category : 'Not categorized' }
SoilObjectRepository >> path [

	^path ifNil: [path := soil pathReference]
]

{ #category : 'Not categorized' }
SoilObjectRepository >> path: aReference [

	path := aReference
]

{ #category : 'Not categorized' }
SoilObjectRepository >> segmentAt: anInteger [

	^anInteger = 0
		ifTrue: [metaSegment]
		ifFalse: [self segments at: anInteger]
]

{ #category : 'Not categorized' }
SoilObjectRepository >> segments [

	^segments
]

{ #category : 'Not categorized' }
SoilObjectRepository >> soil [

	^soil
]

{ #category : 'Not categorized' }
SoilObjectRepository >> soil: aSoil [

	soil := aSoil
]
