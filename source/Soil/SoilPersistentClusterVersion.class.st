Class {
	#name : 'SoilPersistentClusterVersion',
	#superclass : 'SoilClusterRecord',
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilPersistentClusterVersion >> behaviorDescriptionWithObjectId: anObjectId andVersion: aVersion [

	^transaction resolveBehaviorAt: anObjectId version: aVersion
]

{ #category : 'Not categorized' }
SoilPersistentClusterVersion >> materializeObject [

	^self materializeObjectUsing: transaction newMaterializer
]

{ #category : 'Not categorized' }
SoilPersistentClusterVersion >> materializeObjectUsing: aMaterializer [

	object := aMaterializer
		stream: (SoilReadStream on: bytes);
		externalObjectRegistry: self;
		materialize.
	^object
]

{ #category : 'Not categorized' }
SoilPersistentClusterVersion >> readFrom: aStream [

	| numRefs objSize numBehaviors numIndexIds |
	position := aStream position.
	version := aStream nextLengthEncodedInteger.
	previousVersionPosition := aStream nextLengthEncodedInteger.
	numBehaviors := aStream nextLengthEncodedInteger.
	behaviorDescriptions := OrderedCollection new.
	1 to: numBehaviors do: [:n |
		behaviorDescriptions add: ((SoilVersionedObjectId segment: 0 index: aStream nextLengthEncodedInteger)
			version: aStream nextLengthEncodedInteger)].
	numRefs := aStream nextLengthEncodedInteger.
	references := OrderedCollection new.
	1 to: numRefs do: [:n | references add: (SoilObjectId readFrom: aStream)].
	numIndexIds := aStream nextLengthEncodedInteger.
	indexIds := OrderedCollection new.
	1 to: numIndexIds do: [:n | | idSize |
		idSize := aStream next.
		indexIds add: (aStream next: idSize)].
	objSize := aStream nextLengthEncodedInteger.
	bytes := aStream next: objSize
]
