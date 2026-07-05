Class {
	#name : 'SoilBehaviorDescription',
	#superclass : 'Object',
	#instVars : [
		'instVarNames',
		'behaviorIdentifier',
		'objectId',
		'classLayout',
		'version',
		'objectClass',
		'current'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilBehaviorDescription class >> for: aClass [

	^self new initializeFromBehavior: aClass
]

{ #category : 'Not categorized' }
SoilBehaviorDescription class >> meta [
	"The self-describing behavior description (meta object id 0:2). Referenced
	 by cluster-local behavior index 0."

	^(self for: self)
		objectId: (SoilObjectId segment: 0 index: 2);
		yourself
]

{ #category : 'Not categorized' }
SoilBehaviorDescription >> basicNew [

	^self objectClass basicNew
]

{ #category : 'Not categorized' }
SoilBehaviorDescription >> beFirstVersion [

	version := 1
]

{ #category : 'Not categorized' }
SoilBehaviorDescription >> behaviorIdentifier [

	^behaviorIdentifier
]

{ #category : 'Not categorized' }
SoilBehaviorDescription >> initializeFromBehavior: aClass [

	behaviorIdentifier := aClass soilBehaviorIdentifier.
	instVarNames := aClass soilPersistentInstVars.
	classLayout := aClass soilClassLayoutToken.
	version := 1.
	current := true.
	objectClass := aClass
]

{ #category : 'Not categorized' }
SoilBehaviorDescription >> instVarNames [

	^instVarNames
]

{ #category : 'Not categorized' }
SoilBehaviorDescription >> newObjectWith: aMaterializer [
	"Create an instance and fill its named instance variables from the stream,
	 matching stored ivar names to the current class's slots by name."

	| object names |
	object := self objectClass basicNew.
	aMaterializer registerObject: object.
	names := self objectClass allInstVarNames.
	instVarNames do: [:ivarName | | value idx |
		value := aMaterializer nextSoilObject.
		idx := names indexOf: ivarName.
		idx > 0 ifTrue: [object instVarAt: idx put: value]].
	^object
]

{ #category : 'Not categorized' }
SoilBehaviorDescription >> objectClass [

	^objectClass ifNil: [objectClass := Smalltalk at: behaviorIdentifier asSymbol]
]

{ #category : 'Not categorized' }
SoilBehaviorDescription >> objectId [

	^objectId
]

{ #category : 'Not categorized' }
SoilBehaviorDescription >> objectId: aSoilObjectId [

	objectId := aSoilObjectId
]

{ #category : 'Not categorized' }
SoilBehaviorDescription >> printOn: aStream [

	aStream nextPutAll: 'behavior: '; nextPutAll: behaviorIdentifier asString
]

{ #category : 'Not categorized' }
SoilBehaviorDescription >> version [

	^version
]

{ #category : 'Not categorized' }
SoilBehaviorDescription >> version: anInteger [

	version := anInteger
]
