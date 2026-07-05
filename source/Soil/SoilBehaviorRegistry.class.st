Class {
	#name : 'SoilBehaviorRegistry',
	#superclass : 'Object',
	#instVars : [
		'soil',
		'nameToIndex'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilBehaviorRegistry class >> new [

	^super new initialize
]

{ #category : 'Not categorized' }
SoilBehaviorRegistry >> classNameAtIndex: anInteger [

	^soil objectRepository metaSegment nameAt: anInteger
]

{ #category : 'Not categorized' }
SoilBehaviorRegistry >> indexForClass: aClass [
	"Answer the meta index for aClass, allocating and persisting one if new."

	| name |
	name := aClass name asString.
	^nameToIndex at: name ifAbsent: [ | meta i |
		meta := soil objectRepository metaSegment.
		i := meta newObjectIndex.
		meta at: i putName: name.
		nameToIndex at: name put: i.
		i]
]

{ #category : 'Not categorized' }
SoilBehaviorRegistry >> initialize [

	nameToIndex := Dictionary new
]

{ #category : 'Not categorized' }
SoilBehaviorRegistry >> initializeFilesystem [

	nameToIndex := Dictionary new
]

{ #category : 'Not categorized' }
SoilBehaviorRegistry >> loadFromMeta [

	| meta |
	nameToIndex := Dictionary new.
	meta := soil objectRepository metaSegment.
	1 to: meta lastObjectIndex do: [:i | | name |
		name := meta nameAt: i.
		name ifNotNil: [nameToIndex at: name put: i]]
]

{ #category : 'Not categorized' }
SoilBehaviorRegistry >> open [

	self loadFromMeta
]

{ #category : 'Not categorized' }
SoilBehaviorRegistry >> soil: aSoil [

	soil := aSoil
]
