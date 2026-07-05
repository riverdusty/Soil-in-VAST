Class {
	#name : 'SoilNewClusterVersion',
	#superclass : 'SoilClusterRecord',
	#instVars : [
		'externalObjects'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilNewClusterVersion class >> new [

	^super new initialize
]

{ #category : 'Not categorized' }
SoilNewClusterVersion >> addObject: anObject reference: anObjectId [

	externalObjects add: anObject.
	references add: anObjectId
]

{ #category : 'Not categorized' }
SoilNewClusterVersion >> behaviorDescriptionWithObjectId: anObjectId andVersion: aVersion [

	^transaction resolveBehaviorAt: anObjectId version: aVersion
]

{ #category : 'Not categorized' }
SoilNewClusterVersion >> indexOfBehaviorDescription: aClass [
	"Answer the 1-based list index of aClass's behavior description, adding it
	 (allocating a meta id via the transaction) if not present."

	| idx |
	idx := 0.
	1 to: behaviorDescriptions size do: [:i |
		((behaviorDescriptions at: i) behaviorIdentifier = aClass name asString) ifTrue: [idx := i]].
	idx > 0 ifTrue: [^idx].
	behaviorDescriptions add: (transaction behaviorDescriptionFor: aClass).
	^behaviorDescriptions size
]

{ #category : 'Not categorized' }
SoilNewClusterVersion >> indexOfExternalReference: anObject [
	"If anObject is a separate cluster root, answer its 1-based reference index."

	| existing record |
	(anObject == object) ifTrue: [^0].
	existing := externalObjects identityIndexOf: anObject.
	(existing > 0) ifTrue: [^existing].
	record := transaction objectIndex at: anObject ifAbsent: [nil].
	record ifNil: [^0].
	self addObject: record object reference: record objectId.
	^references size
]

{ #category : 'Not categorized' }
SoilNewClusterVersion >> initialize [

	super initialize.
	externalObjects := SoilObjectTable new
]

{ #category : 'Not categorized' }
SoilNewClusterVersion >> serialize [

	| ws |
	bytes ifNil: [self serializeObject].
	ws := SoilWriteStream new.
	self serializeOn: ws.
	^ws contents
]

{ #category : 'Not categorized' }
SoilNewClusterVersion >> serializeObject [

	| ws ser |
	ws := SoilWriteStream new.
	ser := transaction newSerializer.
	ser stream: ws; externalObjectRegistry: self.
	ser serialize: object.
	bytes := ws contents.
	^bytes
]

{ #category : 'Not categorized' }
SoilNewClusterVersion >> serializeOn: aStream [

	bytes ifNil: [self serializeObject].
	aStream nextPutLengthEncodedInteger: version.
	aStream nextPutLengthEncodedInteger: previousVersionPosition.
	aStream nextPutLengthEncodedInteger: behaviorDescriptions size.
	behaviorDescriptions do: [:behavior |
		aStream nextPutLengthEncodedInteger: behavior objectId index.
		aStream nextPutLengthEncodedInteger: behavior version].
	aStream nextPutLengthEncodedInteger: references size.
	references do: [:ref | ref writeOn: aStream].
	aStream nextPutLengthEncodedInteger: indexIds size.
	indexIds do: [:indexId |
		aStream nextPut: indexId size.
		aStream nextBytesPutAll: indexId].
	aStream nextPutLengthEncodedInteger: bytes size.
	aStream nextBytesPutAll: bytes
]
