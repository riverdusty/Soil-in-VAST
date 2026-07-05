Class {
	#name : 'SoilVersionedObjectId',
	#superclass : 'SoilObjectId',
	#instVars : [
		'version'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilVersionedObjectId class >> segment: aSegment index: anIndex [

	^self basicNew setSegment: aSegment index: anIndex
]

{ #category : 'Not categorized' }
SoilVersionedObjectId >> objectId [

	^self
]

{ #category : 'Not categorized' }
SoilVersionedObjectId >> version [

	^version
]

{ #category : 'Not categorized' }
SoilVersionedObjectId >> version: anInteger [

	version := anInteger
]
