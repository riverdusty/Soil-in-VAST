Class {
	#name : 'SoilClusterRecord',
	#superclass : 'Object',
	#instVars : [
		'object',
		'transaction',
		'objectId',
		'references',
		'bytes',
		'previousVersionPosition',
		'version',
		'behaviorDescriptions',
		'indexIds',
		'position'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilClusterRecord class >> new [

	^super new initialize
]

{ #category : 'Not categorized' }
SoilClusterRecord class >> readFrom: aStream [

	^self new readFrom: aStream
]

{ #category : 'Not categorized' }
SoilClusterRecord >> behaviorDescriptionAt: anInteger [

	anInteger = 0 ifTrue: [^SoilBehaviorDescription meta].
	^behaviorDescriptions at: anInteger
]

{ #category : 'Not categorized' }
SoilClusterRecord >> behaviorDescriptions [

	^behaviorDescriptions
]

{ #category : 'Not categorized' }
SoilClusterRecord >> bytes [

	^bytes
]

{ #category : 'Not categorized' }
SoilClusterRecord >> bytes: aByteArray [

	bytes := aByteArray
]

{ #category : 'Not categorized' }
SoilClusterRecord >> hasPreviousVersion [

	^previousVersionPosition > 0
]

{ #category : 'Not categorized' }
SoilClusterRecord >> indexIds [

	^indexIds
]

{ #category : 'Not categorized' }
SoilClusterRecord >> initialize [

	behaviorDescriptions := OrderedCollection new.
	references := OrderedCollection new.
	indexIds := OrderedCollection new.
	previousVersionPosition := 0.
	version := 1
]

{ #category : 'Not categorized' }
SoilClusterRecord >> object [

	^object
]

{ #category : 'Not categorized' }
SoilClusterRecord >> object: anObject [

	object := anObject
]

{ #category : 'Not categorized' }
SoilClusterRecord >> objectId [

	^objectId
]

{ #category : 'Not categorized' }
SoilClusterRecord >> objectId: anObjectId [

	objectId := anObjectId
]

{ #category : 'Not categorized' }
SoilClusterRecord >> position [

	^position
]

{ #category : 'Not categorized' }
SoilClusterRecord >> position: anInteger [

	position := anInteger
]

{ #category : 'Not categorized' }
SoilClusterRecord >> previousVersionPosition [

	^previousVersionPosition
]

{ #category : 'Not categorized' }
SoilClusterRecord >> referenceAt: anInteger [

	^references at: anInteger
]

{ #category : 'Not categorized' }
SoilClusterRecord >> references [

	^references
]

{ #category : 'Not categorized' }
SoilClusterRecord >> transaction [

	^transaction
]

{ #category : 'Not categorized' }
SoilClusterRecord >> transaction: aTransaction [

	transaction := aTransaction
]

{ #category : 'Not categorized' }
SoilClusterRecord >> version [

	^version
]

{ #category : 'Not categorized' }
SoilClusterRecord >> version: anInteger [

	version := anInteger
]
