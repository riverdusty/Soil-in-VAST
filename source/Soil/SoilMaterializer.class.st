Class {
	#name : 'SoilMaterializer',
	#superclass : 'SoilBasicMaterializer',
	#instVars : [
		'objects',
		'externalObjectRegistry',
		'soil'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilMaterializer class >> new [
	"VAST does not auto-send #initialize from #new."

	^super new initialize
]

{ #category : 'Not categorized' }
SoilMaterializer >> externalObjectRegistry: anObject [

	externalObjectRegistry := anObject
]

{ #category : 'Not categorized' }
SoilMaterializer >> initialize [

	objects := OrderedCollection new
]

{ #category : 'Not categorized' }
SoilMaterializer >> materializeFromBytes: aByteArray [

	stream := SoilReadStream on: aByteArray.
	^self materialize
]

{ #category : 'Not categorized' }
SoilMaterializer >> materializeType: byte [

	byte = TypeCodeObject ifTrue: [^self newObject].
	byte = TypeCodeUndefined ifTrue: [^nil].
	byte = TypeCodeTrue ifTrue: [^true].
	byte = TypeCodeFalse ifTrue: [^false].
	byte = TypeCodePositiveInteger ifTrue: [^self nextLargePositiveInteger].
	byte = TypeCodeNegativeInteger ifTrue: [^self nextLargeNegativeInteger].
	byte = TypeCodeFloat ifTrue: [^self nextFloat: Float].
	byte = TypeCodeCharacter ifTrue: [^self nextCharacter].
	byte = TypeCodeArray ifTrue: [^self nextArray: Array].
	byte = TypeCodeOrderedCollection ifTrue: [^self nextOrderedCollection: OrderedCollection].
	byte = TypeCodeByteArray ifTrue: [^self registerObject: (self nextByteArray: ByteArray)].
	byte = TypeCodeString ifTrue: [^self nextString].
	byte = TypeCodeSymbol ifTrue: [^self nextSymbol].
	byte = TypeCodeAssociation ifTrue: [^self nextAssociation: Association].
	byte = TypeCodeDictionary ifTrue: [^self nextDictionary: Dictionary].
	byte = TypeCodeIdentityDictionary ifTrue: [^self nextDictionary: IdentityDictionary].
	byte = TypeCodeInternalReference ifTrue: [^self nextInternalReference].
	byte = TypeCodeExternalReference ifTrue: [^self nextExternalReference].
	byte = TypeCodeClass ifTrue: [^self nextClass].
	^self error: 'Soil: unsupported type code ', byte printString
]

{ #category : 'Not categorized' }
SoilMaterializer >> newObject [

	^self nextBehaviorDescription newObjectWith: self
]

{ #category : 'Not categorized' }
SoilMaterializer >> nextArray: aClass [

	| array size |
	size := self nextLengthEncodedInteger.
	array := aClass new: size.
	self registerObject: array.
	1 to: size do: [:i | array at: i put: self nextSoilObject].
	^array
]

{ #category : 'Not categorized' }
SoilMaterializer >> nextAssociation: aClass [

	| association |
	association := aClass key: nil value: nil.
	self registerObject: association.
	association key: self nextSoilObject.
	association value: self nextSoilObject.
	^association
]

{ #category : 'Not categorized' }
SoilMaterializer >> nextBehaviorDescription [
	"Two-step: read the cluster-local list index, get the (versioned) behavior
	 reference, then resolve it to a real description via the external registry
	 (the standalone registry or the persistent cluster record + transaction)."

	| behaviorIndex desc |
	behaviorIndex := self nextLengthEncodedInteger.
	behaviorIndex = 0 ifTrue: [^SoilBehaviorDescription meta].
	desc := externalObjectRegistry behaviorDescriptionAt: behaviorIndex.
	^externalObjectRegistry behaviorDescriptionWithObjectId: desc objectId andVersion: desc version
]

{ #category : 'Not categorized' }
SoilMaterializer >> nextClass [

	^Smalltalk at: self basicNextString asSymbol ifAbsent: [nil]
]

{ #category : 'Not categorized' }
SoilMaterializer >> nextDictionary: aClass [

	| size dict |
	size := self nextLengthEncodedInteger.
	dict := aClass new: (size max: 1).
	self registerObject: dict.
	size timesRepeat: [ | key |
		key := self nextSoilObject.
		dict at: key put: self nextSoilObject].
	^dict
]

{ #category : 'Not categorized' }
SoilMaterializer >> nextExternalReference [
	"Read a reference-list index and answer a lazy proxy for that object id."

	| index oid |
	index := self nextLengthEncodedInteger.
	oid := externalObjectRegistry referenceAt: index.
	^externalObjectRegistry transaction proxyForObjectId: oid
]

{ #category : 'Not categorized' }
SoilMaterializer >> nextFloat: aClass [

	| float |
	float := super nextFloat: aClass.
	self registerObject: float.
	^float
]

{ #category : 'Not categorized' }
SoilMaterializer >> nextInternalReference [

	^objects at: self nextLengthEncodedInteger
]

{ #category : 'Not categorized' }
SoilMaterializer >> nextLargeNegativeInteger [

	| integer |
	integer := super nextLargeNegativeInteger.
	integer soilIsImmediate ifFalse: [self registerObject: integer].
	^integer
]

{ #category : 'Not categorized' }
SoilMaterializer >> nextLargePositiveInteger [

	| integer |
	integer := super nextLargePositiveInteger.
	integer soilIsImmediate ifFalse: [self registerObject: integer].
	^integer
]

{ #category : 'Not categorized' }
SoilMaterializer >> nextOrderedCollection: aClass [

	| size collection |
	size := self nextLengthEncodedInteger.
	collection := aClass new: (size max: 1).
	self registerObject: collection.
	size timesRepeat: [collection addLast: self nextSoilObject].
	^collection
]

{ #category : 'Not categorized' }
SoilMaterializer >> nextSoilObject [

	| byte object |
	byte := self nextByte.
	object := self materializeType: byte.
	self materializedObject: object.
	^object soilMaterializationReplacement
]

{ #category : 'Not categorized' }
SoilMaterializer >> nextString [

	^self registerObject: super nextString
]

{ #category : 'Not categorized' }
SoilMaterializer >> registerObject: anObject [

	objects add: anObject.
	^anObject
]

{ #category : 'Not categorized' }
SoilMaterializer >> soil [

	^soil
]

{ #category : 'Not categorized' }
SoilMaterializer >> soil: anObject [

	soil := anObject
]
