"=============================================================================
 Soil for the VAST Platform - Multi-cluster + proxies + persistent dictionary
 (Batch D). Objects made cluster roots (transaction makeRoot:) are stored as
 separate clusters and referenced externally; on read they materialize as
 lazy-loading SoilObjectProxy. SoilPersistentDictionary uses this: keys inline,
 values are roots loaded on demand.
 Prereq: 00..04.  Test:  SoilPersistentDictionaryTest run  -> 'ALL PASS'.
 ============================================================================="!

"--- class (re)definitions ---"!

"Redefine SoilTransaction with the cluster maps."!
Object subclass: #SoilTransaction
    classInstanceVariableNames: ''
    instanceVariableNames: 'soil root objectMap idMap '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilObjectProxy
    classInstanceVariableNames: ''
    instanceVariableNames: 'transaction objectId object '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilPersistentDictionary
    classInstanceVariableNames: ''
    instanceVariableNames: 'transaction dict '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilPersistentDictionaryTest
    classInstanceVariableNames: ''
    instanceVariableNames: ''
    classVariableNames: ''
    poolDictionaries: ''!


"==================== Object / Behavior serialization hooks ================="!

!Object publicMethods !

isSoilProxy

	^false!

soilClusterRootIn: aTransaction
	"Hook: default objects need no clustering setup."

	^self!

soilLoadedIn: aTransaction

	^self!

soilBasicSerialize: serializer
	"Generic object: write a behavior-description reference, then each PERSISTENT
	 (non-transient) named instance variable, in declared order."

	| persistent allNames |
	serializer serializeBehaviorDescriptionFor: self.
	persistent := self class soilPersistentInstVars.
	allNames := self class allInstVarNames.
	persistent do: [:nm |
		(self instVarAt: (allNames indexOf: nm)) theNonSoilProxy soilSerialize: serializer]! !

!Behavior publicMethods !

isSoilClusterRoot

	^false!

soilPersistentInstVars

	^self allInstVarNames reject: [:n | self soilTransientInstVars includes: n]! !


"================================ SoilObjectId =============================="!

!SoilObjectId publicMethods !

asSoilObjectProxy

	^SoilObjectProxy new objectId: self; yourself! !


"=============================== SoilObjectProxy ============================"!

!SoilObjectProxy publicMethods !

doesNotUnderstand: aMessage
	"Forward any unknown message to the loaded object."

	^aMessage sendTo: self soilRealObject!

isSoilProxy

	^true!

objectId

	^objectId!

objectId: anObjectId

	objectId := anObjectId!

printOn: aStream

	aStream nextPutAll: 'proxy '; nextPutAll: objectId printString.
	object ifNotNil: [aStream nextPutAll: ': '; nextPutAll: object printString]!

soilRealObject
	"Load (once) and answer the target object."

	^object ifNil: [object := transaction objectWithId: objectId]!

theNonSoilProxy

	^self soilRealObject!

transaction

	^transaction!

transaction: aTransaction

	transaction := aTransaction! !


"=============================== SoilSerializer ============================="!

!SoilSerializer publicMethods !

registerObject: anObject ifAbsent: aBlock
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
			aBlock value]! !


"========================= SoilNewClusterVersion (ext refs) ================="!

!SoilNewClusterVersion publicMethods !

addObject: anObject reference: anObjectId

	externalObjects add: anObject.
	references add: anObjectId!

indexOfExternalReference: anObject
	"If anObject is a separate cluster root, answer its 1-based reference index."

	| existing record |
	(anObject == object) ifTrue: [^0].
	existing := externalObjects identityIndexOf: anObject.
	(existing > 0) ifTrue: [^existing].
	record := transaction objectIndex at: anObject ifAbsent: [nil].
	record ifNil: [^0].
	self addObject: record object reference: record objectId.
	^references size! !


"============================= SoilMaterializer ============================="!

!SoilMaterializer publicMethods !

nextExternalReference
	"Read a reference-list index and answer a lazy proxy for that object id."

	| index oid |
	index := self nextLengthEncodedInteger.
	oid := externalObjectRegistry referenceAt: index.
	^externalObjectRegistry transaction proxyForObjectId: oid! !

!SoilMaterializer privateMethods !

materializeType: byte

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
	^self error: 'Soil: unsupported type code ', byte printString! !


"============================== SoilTransaction ============================="!

!SoilTransaction class publicMethods !

new

	^super new soilInit! !

!SoilTransaction publicMethods !

addClusterObject: anObject
	"Register anObject as a cluster root (allocating an uninitialized id);
	 answer its object id. Idempotent for already-registered objects."

	| record |
	record := objectMap at: anObject ifAbsent: [nil].
	record ifNotNil: [^record objectId].
	record := self atObjectId: self newObjectId putObject: anObject.
	^record objectId!

atObjectId: anObjectId putObject: anObject

	| record |
	record := SoilNewClusterVersion new.
	record objectId: anObjectId; object: anObject; transaction: self.
	objectMap at: anObject put: record.
	^record!

commit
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
	^self!

initializeObjectId: anObjectId

	| segment |
	segment := soil objectRepository segmentAt: anObjectId segment.
	anObjectId setIndex: segment newObjectIndex!

makeRoot: anObject
	"Ensure anObject is a distinct cluster root; answer its object id."

	| oid |
	oid := self addClusterObject: anObject theNonSoilProxy.
	anObject soilClusterRootIn: self.
	^oid!

newObjectId

	^soil objectRepository newObjectId!

objectIndex

	^objectMap!

objectWithId: anObjectId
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
	^record object!

proxyForObjectId: anObjectId

	^anObjectId asSoilObjectProxy transaction: self; yourself!

root

	^self objectWithId: SoilObjectId root!

root: anObject

	self atObjectId: SoilObjectId root putObject: anObject.
	anObject soilClusterRootIn: self!

soilInit

	objectMap := IdentityDictionary new.
	idMap := Dictionary new! !


"=========================== SoilPersistentDictionary ======================="!

!SoilPersistentDictionary class publicMethods !

new

	^self basicNew initialize: 8!

new: size

	^self basicNew initialize: size!

soilTransientInstVars
	"transaction is rebuilt per session, never stored."

	^Array with: 'transaction'! !

!SoilPersistentDictionary publicMethods !

at: key
	"Answer the value, resolving a lazy proxy to the real object (VAST has no
	 ProtoObject, so proxies can't be fully transparent; we resolve on access)."

	^(dict at: key) theNonSoilProxy!

at: key ifAbsent: aBlock

	| v |
	v := dict at: key ifAbsent: [^aBlock value].
	^v theNonSoilProxy!

rawAt: key
	"Answer the stored value without resolving proxies (for tests/re-persistence)."

	^dict at: key!

at: key ifAbsentPut: aBlock

	^dict at: key ifAbsent: [self at: key put: aBlock value]!

at: key put: value
	"Store value, making it a separate cluster root when a transaction is set."

	transaction ifNotNil: [transaction makeRoot: value].
	dict at: key put: value.
	^value!

do: aBlock

	dict do: aBlock!

ensureValuesAreRoot

	dict do: [:each | each soilIsImmediate ifFalse: [transaction makeRoot: each]]!

includesKey: key

	^dict includesKey: key!

initialize: size

	dict := Dictionary new: size!

isEmpty

	^dict isEmpty!

keys

	^dict keys!

keysAndValuesDo: aBlock

	dict keysAndValuesDo: aBlock!

removeKey: key

	^dict removeKey: key!

size

	^dict size!

soilClusterRootIn: aTransaction

	(transaction isNil or: [transaction == aTransaction])
		ifFalse: [^self error: 'Object is already persistent in another transaction'].
	transaction := aTransaction.
	self ensureValuesAreRoot!

soilLoadedIn: aTransaction

	transaction := aTransaction!

values

	^dict values! !


"======================= SoilPersistentDictionaryTest ======================"!

!SoilPersistentDictionaryTest class publicMethods !

run

	| report ok db txn pd db2 loaded alice |
	report := WriteStream on: String new.
	ok := true.
	(SoilFileReference path: 'soil_pd_test') exists ifTrue: [(SoilFileReference path: 'soil_pd_test') deleteAll].

	db := SoilDatabase createOnPath: 'soil_pd_test'.
	txn := db newTransaction.
	pd := SoilPersistentDictionary new.
	pd at: #alice put: (SoilTestPerson name: 'Alice' age: 30).
	pd at: #bob put: (SoilTestPerson name: 'Bob' age: 25).
	pd at: #count put: 2.
	txn root: pd.
	txn commit.
	db close.

	db2 := SoilDatabase openOnPath: 'soil_pd_test'.
	loaded := db2 newTransaction root.
	ok := ok & (self check: 'size' expected: 3 actual: loaded size on: report).
	ok := ok & (self check: 'inline int value' expected: 2 actual: (loaded at: #count) on: report).
	"values are stored as lazy proxies until accessed"
	ok := ok & (self check: 'stored value is proxy' expected: true actual: (loaded rawAt: #alice) isSoilProxy on: report).
	"at: resolves the proxy to the real object"
	alice := loaded at: #alice.
	ok := ok & (self check: 'resolved name' expected: 'Alice' actual: alice name on: report).
	ok := ok & (self check: 'resolved age' expected: 25 actual: (loaded at: #bob) age on: report).
	db2 close.
	(SoilFileReference path: 'soil_pd_test') deleteAll.

	report nextPutAll: (ok ifTrue: ['ALL PASS'] ifFalse: ['*** FAILURES ***']).
	^report contents! !

!SoilPersistentDictionaryTest class privateMethods !

check: label expected: expected actual: actual on: report

	| pass |
	pass := expected = actual.
	report nextPutAll: (pass ifTrue: ['ok   '] ifFalse: ['FAIL ']); nextPutAll: label;
		nextPutAll: ' exp='; nextPutAll: expected printString; nextPutAll: ' act='; nextPutAll: actual printString;
		nextPut: (Character value: 10).
	^pass! !
