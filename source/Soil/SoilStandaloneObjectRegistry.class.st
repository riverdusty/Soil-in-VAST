Class {
	#name : 'SoilStandaloneObjectRegistry',
	#superclass : 'Object',
	#instVars : [
		'behaviorDescriptions'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilStandaloneObjectRegistry class >> new [
	"VAST does not auto-send #initialize from #new."

	^super new initialize
]

{ #category : 'Not categorized' }
SoilStandaloneObjectRegistry class >> readFrom: aStream [

	^self new readFrom: aStream
]

{ #category : 'Not categorized' }
SoilStandaloneObjectRegistry >> behaviorDescriptionAt: anInteger [

	^behaviorDescriptions at: anInteger
]

{ #category : 'Not categorized' }
SoilStandaloneObjectRegistry >> behaviorDescriptionWithObjectId: aSoilObjectId andVersion: aVersion [

	^behaviorDescriptions at: aSoilObjectId index
]

{ #category : 'Not categorized' }
SoilStandaloneObjectRegistry >> indexOfBehaviorDescription: aBehavior [

	| index |
	index := 0.
	1 to: behaviorDescriptions size do: [:i |
		(((behaviorDescriptions at: i) behaviorIdentifier) = aBehavior soilBehaviorIdentifier)
			ifTrue: [index := i]].
	index > 0 ifTrue: [^index].
	index := behaviorDescriptions size + 1.
	behaviorDescriptions add: ((SoilBehaviorDescription for: aBehavior)
		objectId: (SoilObjectId segment: 0 index: index);
		yourself).
	^index
]

{ #category : 'Not categorized' }
SoilStandaloneObjectRegistry >> indexOfExternalReference: anObject [

	^0
]

{ #category : 'Not categorized' }
SoilStandaloneObjectRegistry >> initialize [

	behaviorDescriptions := OrderedCollection new
]

{ #category : 'Not categorized' }
SoilStandaloneObjectRegistry >> readFrom: aStream [

	| size |
	size := aStream nextLengthEncodedInteger.
	behaviorDescriptions := OrderedCollection new.
	1 to: size do: [:idx | | nameLen nameBytes className |
		nameLen := aStream nextLengthEncodedInteger.
		nameBytes := ByteArray new: nameLen.
		aStream readInto: nameBytes startingAt: 1 count: nameLen.
		className := (self stringFromBytes: nameBytes) asSymbol.
		behaviorDescriptions add: ((SoilBehaviorDescription for: (Smalltalk at: className))
			objectId: (SoilObjectId segment: 0 index: idx);
			yourself)]
]

{ #category : 'Not categorized' }
SoilStandaloneObjectRegistry >> stringFromBytes: aByteArray [

	| s |
	s := String new: aByteArray size.
	1 to: aByteArray size do: [:i | s at: i put: (Character value: (aByteArray at: i))].
	^s
]

{ #category : 'Not categorized' }
SoilStandaloneObjectRegistry >> writeOn: aStream [

	aStream nextPutLengthEncodedInteger: behaviorDescriptions size.
	behaviorDescriptions do: [:behaviorDescription | | id |
		id := behaviorDescription behaviorIdentifier.
		aStream nextPutLengthEncodedInteger: id size.
		aStream nextBytesPutAll: id]
]
