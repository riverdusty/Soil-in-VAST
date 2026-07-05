Class {
	#name : 'SoilTransaction',
	#superclass : 'Object',
	#instVars : [
		'soil',
		'root',
		'objectMap',
		'idMap'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilTransaction class >> new [

	^super new soilInit
]

{ #category : 'Not categorized' }
SoilTransaction >> abort [

	^self
]

{ #category : 'Not categorized' }
SoilTransaction >> addClusterObject: anObject [
	"Register anObject as a cluster root (allocating an uninitialized id);
	 answer its object id. Idempotent for already-registered objects."

	| record |
	record := objectMap at: anObject ifAbsent: [nil].
	record ifNotNil: [^record objectId].
	record := self atObjectId: self newObjectId putObject: anObject.
	^record objectId
]

{ #category : 'Not categorized' }
SoilTransaction >> atObjectId: anObjectId putObject: anObject [

	| record |
	record := SoilNewClusterVersion new.
	record objectId: anObjectId; object: anObject; transaction: self.
	objectMap at: anObject put: record.
	^record
]

{ #category : 'Not categorized' }
SoilTransaction >> behaviorDescriptionFor: aClass [
	"Answer a current behavior description for aClass with its meta object id."

	| idx |
	idx := soil behaviorRegistry indexForClass: aClass.
	^(SoilBehaviorDescription for: aClass)
		objectId: (SoilObjectId segment: 0 index: idx);
		yourself
]

{ #category : 'Not categorized' }
SoilTransaction >> commit [
	"Serialize every cluster record (discovering new roots along the way),
	 allocate object ids, then write all records."

	| processed pending |
	processed := IdentityDictionary new.
	[(pending := objectMap values reject: [:r | processed includesKey: r]) isEmpty] whileFalse: [
		pending do: [:r | r serializeObject. processed at: r put: true]].
	objectMap values do: [:r |
		r objectId isInitialized ifFalse: [self initializeObjectId: r objectId]].
	objectMap values do: [:r |
		soil objectRepository at: r objectId putBytes: r serialize].
	soil objectRepository flush.
	^self
]

{ #category : 'Not categorized' }
SoilTransaction >> initializeObjectId: anObjectId [

	| segment |
	segment := soil objectRepository segmentAt: anObjectId segment.
	anObjectId setIndex: segment newObjectIndex
]

{ #category : 'Not categorized' }
SoilTransaction >> makeRoot: anObject [
	"Ensure anObject is a distinct cluster root; answer its object id."

	| oid |
	oid := self addClusterObject: anObject theNonSoilProxy.
	anObject soilClusterRootIn: self.
	^oid
]

{ #category : 'Not categorized' }
SoilTransaction >> newMaterializer [

	^SoilMaterializer new soil: soil; yourself
]

{ #category : 'Not categorized' }
SoilTransaction >> newObjectId [

	^soil objectRepository newObjectId
]

{ #category : 'Not categorized' }
SoilTransaction >> newSerializer [

	^SoilSerializer new soil: soil; yourself
]

{ #category : 'Not categorized' }
SoilTransaction >> objectIndex [

	^objectMap
]

{ #category : 'Not categorized' }
SoilTransaction >> objectWithId: anObjectId [
	"Materialize (once) and answer the object stored under anObjectId."

	| record |
	idMap at: anObjectId ifAbsent: [nil].
	(idMap includesKey: anObjectId) ifTrue: [^(idMap at: anObjectId) object].
	record := soil objectRepository at: anObjectId.
	record isNil ifTrue: [^nil].
	record transaction: self.
	record materializeObject.
	idMap at: anObjectId put: record.
	objectMap at: record object put: record.
	record object soilLoadedIn: self.
	^record object
]

{ #category : 'Not categorized' }
SoilTransaction >> proxyForObjectId: anObjectId [

	^anObjectId asSoilObjectProxy transaction: self; yourself
]

{ #category : 'Not categorized' }
SoilTransaction >> resolveBehaviorAt: anObjectId version: aVersion [
	"Resolve a meta object id to a behavior description via the meta segment."

	| name |
	name := soil behaviorRegistry classNameAtIndex: anObjectId index.
	^SoilBehaviorDescription for: (Smalltalk at: name asSymbol)
]

{ #category : 'Not categorized' }
SoilTransaction >> root [

	^self objectWithId: SoilObjectId root
]

{ #category : 'Not categorized' }
SoilTransaction >> root: anObject [

	self atObjectId: SoilObjectId root putObject: anObject.
	anObject soilClusterRootIn: self
]

{ #category : 'Not categorized' }
SoilTransaction >> soil: aSoil [

	soil := aSoil
]

{ #category : 'Not categorized' }
SoilTransaction >> soilInit [

	objectMap := IdentityDictionary new.
	idMap := Dictionary new
]
