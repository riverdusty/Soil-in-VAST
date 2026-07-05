Class {
	#name : 'SoilObjectId',
	#superclass : 'Object',
	#instVars : [
		'segment',
		'index'
	],
	#classVars : [
		'RootObjectId'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilObjectId class >> readFrom: aStream [
	"2-byte segment + 6-byte index, big-endian."

	| seg idx |
	seg := (aStream next: 2) soilAsInteger.
	idx := (aStream next: 6) soilAsInteger.
	^self segment: seg index: idx
]

{ #category : 'Not categorized' }
SoilObjectId class >> root [

	^RootObjectId ifNil: [RootObjectId := self basicNew setSegment: 1 index: 1]
]

{ #category : 'Not categorized' }
SoilObjectId class >> segment: segmentId index: anIndex [

	(segmentId = 1 and: [anIndex = 1]) ifTrue: [^self root].
	^self basicNew setSegment: segmentId index: anIndex
]

{ #category : 'Not categorized' }
SoilObjectId >> = anObject [

	(anObject isKindOf: SoilObjectId) ifFalse: [^false].
	^segment = anObject segment and: [index = anObject index]
]

{ #category : 'Not categorized' }
SoilObjectId >> asByteArray [

	^(segment asByteArrayOfSize: 2), (index asByteArrayOfSize: 6)
]

{ #category : 'Not categorized' }
SoilObjectId >> asSoilObjectProxy [

	^SoilObjectProxy new objectId: self; yourself
]

{ #category : 'Not categorized' }
SoilObjectId >> hash [

	^segment hash bitXor: index hash
]

{ #category : 'Not categorized' }
SoilObjectId >> index [

	^index
]

{ #category : 'Not categorized' }
SoilObjectId >> isInitialized [

	^index > 0
]

{ #category : 'Not categorized' }
SoilObjectId >> isMeta [

	^segment = 0
]

{ #category : 'Not categorized' }
SoilObjectId >> isRemoved [

	^segment = 0 and: [index = 0]
]

{ #category : 'Not categorized' }
SoilObjectId >> printOn: aStream [

	aStream nextPutAll: 'ObjectId('; print: segment; nextPutAll: ':'; print: index; nextPutAll: ')'
]

{ #category : 'Not categorized' }
SoilObjectId >> segment [

	^segment
]

{ #category : 'Not categorized' }
SoilObjectId >> setIndex: anInteger [

	index := anInteger
]

{ #category : 'Not categorized' }
SoilObjectId >> setSegment: aSegment index: anIndex [

	segment := aSegment.
	index := anIndex
]

{ #category : 'Not categorized' }
SoilObjectId >> writeOn: aStream [

	aStream nextPutAll: (segment asByteArrayOfSize: 2).
	aStream nextPutAll: (index asByteArrayOfSize: 6)
]
