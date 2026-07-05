Class {
	#name : 'SoilSerializer',
	#superclass : 'SoilBasicSerializer',
	#instVars : [
		'clusterRoot',
		'objectIdTable',
		'externalObjectRegistry',
		'soil'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilSerializer class >> new [
	"VAST does not auto-send #initialize from #new."

	^super new initialize
]

{ #category : 'Not categorized' }
SoilSerializer class >> serializeToBytes: anObject [

	^(self on: SoilWriteStream new) serialize: anObject
]

{ #category : 'Not categorized' }
SoilSerializer >> externalObjectRegistry: anObject [

	externalObjectRegistry := anObject

]

{ #category : 'Not categorized' }
SoilSerializer >> initialize [

	objectIdTable := SoilObjectTable new
]

{ #category : 'Not categorized' }
SoilSerializer >> nextPutArray: anArray [

	self nextPutByte: TypeCodeArray.
	self nextPutLengthEncodedInteger: anArray size.
	1 to: anArray size do: [:i | (anArray at: i) theNonSoilProxy soilSerialize: self]
]

{ #category : 'Not categorized' }
SoilSerializer >> nextPutAssociation: anAssociation [

	self nextPutByte: TypeCodeAssociation.
	anAssociation key theNonSoilProxy soilSerialize: self.
	anAssociation value theNonSoilProxy soilSerialize: self
]

{ #category : 'Not categorized' }
SoilSerializer >> nextPutClass: aClass [

	self nextPutByte: TypeCodeClass.
	self basicNextPutString: aClass soilBehaviorIdentifier asString
]

{ #category : 'Not categorized' }
SoilSerializer >> nextPutDictionary: aDictionary [

	self nextPutByte: TypeCodeDictionary.
	self nextPutLengthEncodedInteger: aDictionary size.
	aDictionary keysAndValuesDo: [:key :value |
		key theNonSoilProxy soilSerialize: self.
		value theNonSoilProxy soilSerialize: self]
]

{ #category : 'Not categorized' }
SoilSerializer >> nextPutExternalReference: anInteger [

	self nextPutByte: TypeCodeExternalReference.
	self nextPutLengthEncodedInteger: anInteger
]

{ #category : 'Not categorized' }
SoilSerializer >> nextPutIdentityDictionary: aDictionary [

	self nextPutByte: TypeCodeIdentityDictionary.
	self nextPutLengthEncodedInteger: aDictionary size.
	aDictionary keysAndValuesDo: [:key :value |
		key theNonSoilProxy soilSerialize: self.
		value theNonSoilProxy soilSerialize: self]
]

{ #category : 'Not categorized' }
SoilSerializer >> nextPutInternalReference: anInteger [

	self nextPutByte: TypeCodeInternalReference.
	self nextPutLengthEncodedInteger: anInteger
]

{ #category : 'Not categorized' }
SoilSerializer >> nextPutObjectType [

	self nextPutByte: TypeCodeObject
]

{ #category : 'Not categorized' }
SoilSerializer >> nextPutOrderedCollection: aCollection [

	self nextPutByte: TypeCodeOrderedCollection.
	self nextPutLengthEncodedInteger: aCollection size.
	aCollection do: [:each | each theNonSoilProxy soilSerialize: self]
]

{ #category : 'Not categorized' }
SoilSerializer >> registerObject: anObject ifAbsent: aBlock [
	"Register for identity sharing; emit an external reference when the object
	 is a separate cluster root (known to the external object registry)."

	| index externalIndex |
	objectIdTable isEmpty ifTrue: [
		objectIdTable add: anObject.
		^aBlock value].
	index := objectIdTable identityIndexOf: anObject.
	(index > 0) ifTrue: [
		self nextPutInternalReference: index.
		^self].
	externalIndex := externalObjectRegistry
		ifNil: [0]
		ifNotNil: [externalObjectRegistry indexOfExternalReference: anObject].
	(anObject ~~ clusterRoot and: [externalIndex > 0])
		ifTrue: [self nextPutExternalReference: externalIndex]
		ifFalse: [
			objectIdTable add: anObject.
			aBlock value]
]

{ #category : 'Not categorized' }
SoilSerializer >> serialize: anObject [

	| objectToSerialize |
	objectToSerialize := anObject soilSerializationReplacement.
	clusterRoot := objectToSerialize.
	clusterRoot soilSerialize: self.
	^stream contents
]

{ #category : 'Not categorized' }
SoilSerializer >> serializeBehaviorDescriptionFor: anObject [

	| index |
	index := externalObjectRegistry indexOfBehaviorDescription: anObject class.
	self nextPutObjectType.
	self nextPutLengthEncodedInteger: index.
	^externalObjectRegistry behaviorDescriptionAt: index
]

{ #category : 'Not categorized' }
SoilSerializer >> soil [

	^soil
]

{ #category : 'Not categorized' }
SoilSerializer >> soil: anObject [

	soil := anObject
]
