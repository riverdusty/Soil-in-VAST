"=============================================================================
 Soil for the VAST Platform - Store/retrieve core (Batch B/C)
 Faithful storage format + simple single-cluster commit (no WAL journal, no
 proxies, no multi-cluster, no control file yet). Root graph is stored as one
 cluster at object id 1:1; behavior class names live in the meta segment (0).
 Prereq: 00,01,02,03.  Test:  SoilStoreTest run  -> 'ALL PASS'.
 ============================================================================="!

"--- new classes ---"!

SoilObjectId subclass: #SoilVersionedObjectId
    classInstanceVariableNames: ''
    instanceVariableNames: 'version '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilClusterRecord
    classInstanceVariableNames: ''
    instanceVariableNames: 'object transaction objectId references bytes previousVersionPosition version behaviorDescriptions indexIds position '
    classVariableNames: ''
    poolDictionaries: ''!

SoilClusterRecord subclass: #SoilNewClusterVersion
    classInstanceVariableNames: ''
    instanceVariableNames: 'externalObjects '
    classVariableNames: ''
    poolDictionaries: ''!

SoilClusterRecord subclass: #SoilPersistentClusterVersion
    classInstanceVariableNames: ''
    instanceVariableNames: ''
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilObjectSegment
    classInstanceVariableNames: ''
    instanceVariableNames: 'id objectRepository objectFile indexFile '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilObjectRepository
    classInstanceVariableNames: ''
    instanceVariableNames: 'soil path metaSegment segments '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilBehaviorRegistry
    classInstanceVariableNames: ''
    instanceVariableNames: 'soil nameToIndex '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilTransaction
    classInstanceVariableNames: ''
    instanceVariableNames: 'soil root '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilDatabase
    classInstanceVariableNames: ''
    instanceVariableNames: 'path objectRepository behaviorRegistry '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilStoreTest
    classInstanceVariableNames: ''
    instanceVariableNames: ''
    classVariableNames: ''
    poolDictionaries: ''!


"============================ SoilVersionedObjectId ========================="!

!SoilVersionedObjectId class publicMethods !

segment: aSegment index: anIndex

	^self basicNew setSegment: aSegment index: anIndex! !

!SoilVersionedObjectId publicMethods !

objectId

	^self!

version

	^version!

version: anInteger

	version := anInteger! !


"===================== SoilObjectFile / IndexFile paths ====================="!

!SoilBinaryFile publicMethods !

open
	"Force the underlying stream to open (the lazy #stream getter opens it).
	 File methods reference the stream ivar directly, so it must be populated
	 before use after a reopen (initializeFilesystem opens it during create)."

	self stream.
	^self! !

!SoilObjectFile publicMethods !

path

	^path ifNil: [(segment path / 'objects') pathString]!

nameAtPosition: aPosition
	"Read a length-encoded name blob written by #at:putName:. Answer bytes."

	| len |
	self stream position: aPosition.
	len := self stream nextLengthEncodedInteger.
	^self stream next: len!

recordAtPosition: aPosition

	self stream position: aPosition.
	^SoilPersistentClusterVersion readFrom: self stream! !

!SoilObjectIndexFile publicMethods !

path

	^path ifNil: [(segment path / 'index') pathString]! !


"============================ SoilObjectSegment ============================="!

!SoilObjectSegment class publicMethods !

new

	^super new initialize! !

!SoilObjectSegment publicMethods !

at: index
	"Answer the persistent cluster record at index, or nil if unwritten."

	| pos rec |
	pos := indexFile positionAt: index.
	(pos = 0 or: [pos = 1]) ifTrue: [^nil].
	rec := objectFile recordAtPosition: pos.
	rec objectId: (SoilObjectId segment: id index: index).
	^rec!

at: index putBytes: bytes
	"Append bytes and map index to the append position. Answer the position."

	| pos |
	pos := objectFile appendBytes: bytes.
	indexFile at: index putPosition: pos.
	^pos!

at: index putName: aString
	"Store a class-name blob in the meta segment at index."

	| ws pos nameBytes |
	nameBytes := self stringToBytes: aString.
	ws := SoilWriteStream new.
	ws nextPutLengthEncodedInteger: nameBytes size.
	ws nextBytesPutAll: nameBytes.
	pos := objectFile appendBytes: ws contents.
	indexFile at: index putPosition: pos!

close

	objectFile ifNotNil: [objectFile close].
	indexFile ifNotNil: [indexFile close]!

flush

	objectFile ifNotNil: [objectFile flush].
	indexFile ifNotNil: [indexFile flush]!

id

	^id ifNil: [1]!

id: anInteger

	id := anInteger!

initialize

	^self!

initializeFilesystem

	self path ensureCreateDirectory.
	objectFile := SoilObjectFile new segment: self; yourself.
	objectFile initializeFilesystem.
	indexFile := SoilObjectIndexFile new segment: self; yourself.
	indexFile initializeFilesystem!

isMeta

	^id = 0!

lastObjectIndex

	^indexFile lastObjectIndex!

lastObjectIndex: anInteger

	indexFile lastObjectIndex: anInteger!

nameAt: index
	"Answer the class name String stored at meta index, or nil."

	| pos bytes |
	pos := indexFile positionAt: index.
	(pos = 0 or: [pos = 1]) ifTrue: [^nil].
	bytes := objectFile nameAtPosition: pos.
	^self stringFromBytes: bytes!

newObjectId
	"An uninitialized object id (index 0) in this segment."

	^SoilObjectId segment: self id index: 0!

newObjectIndex
	"Allocate and answer the next object index in this segment."

	| i |
	i := indexFile lastObjectIndex + 1.
	indexFile lastObjectIndex: i.
	^i!

objectRepository: aRepository

	objectRepository := aRepository!

open

	objectFile := SoilObjectFile new segment: self; yourself.
	objectFile open.
	indexFile := SoilObjectIndexFile new segment: self; yourself.
	indexFile open!

path

	^objectRepository path / 'segments' / self id asString!

soil

	^objectRepository soil! !

!SoilObjectSegment privateMethods !

stringFromBytes: aByteArray

	| s |
	s := String new: aByteArray size.
	1 to: aByteArray size do: [:i | s at: i put: (Character value: (aByteArray at: i))].
	^s!

stringToBytes: aString

	| b |
	b := ByteArray new: aString size.
	1 to: aString size do: [:i | b at: i put: (aString at: i) asInteger].
	^b! !


"=========================== SoilObjectRepository =========================="!

!SoilObjectRepository class publicMethods !

new

	^super new initialize! !

!SoilObjectRepository publicMethods !

at: anObjectId

	^(self segmentAt: anObjectId segment) at: anObjectId index!

at: anObjectId putBytes: bytes

	^(self segmentAt: anObjectId segment) at: anObjectId index putBytes: bytes!

close

	metaSegment ifNotNil: [metaSegment close].
	self segments do: [:seg | seg close]!

firstSegment

	^self segments first!

flush

	metaSegment flush.
	self segments do: [:seg | seg flush]!

initialize

	segments := OrderedCollection new!

initializeFilesystem

	| firstSeg |
	(self path / 'segments') ensureCreateDirectory.
	segments := OrderedCollection new.
	metaSegment := SoilObjectSegment new id: 0; objectRepository: self; yourself.
	metaSegment initializeFilesystem.
	metaSegment lastObjectIndex: 0.
	firstSeg := SoilObjectSegment new id: 1; objectRepository: self; yourself.
	firstSeg initializeFilesystem.
	firstSeg lastObjectIndex: 1.
	segments add: firstSeg!

loadSegments

	| segDir |
	segDir := self path / 'segments'.
	segments := OrderedCollection new.
	metaSegment := nil.
	(segDir directories asSortedCollection: [:a :b | a basename asNumber <= b basename asNumber]) do: [:dir |
		| segId seg |
		segId := dir basename asNumber.
		seg := SoilObjectSegment new id: segId; objectRepository: self; yourself.
		seg open.
		segId = 0
			ifTrue: [metaSegment := seg]
			ifFalse: [segments add: seg]].
	^segments!

metaSegment

	^metaSegment!

newObjectId
	"An uninitialized object id (index 0) in the first data segment; the index
	 is allocated at commit time."

	^self firstSegment newObjectId!

path

	^path ifNil: [path := soil pathReference]!

path: aReference

	path := aReference!

segmentAt: anInteger

	^anInteger = 0
		ifTrue: [metaSegment]
		ifFalse: [self segments at: anInteger]!

segments

	^segments!

soil

	^soil!

soil: aSoil

	soil := aSoil! !


"=========================== SoilBehaviorRegistry =========================="!

!SoilBehaviorRegistry class publicMethods !

new

	^super new initialize! !

!SoilBehaviorRegistry publicMethods !

classNameAtIndex: anInteger

	^soil objectRepository metaSegment nameAt: anInteger!

indexForClass: aClass
	"Answer the meta index for aClass, allocating and persisting one if new."

	| name |
	name := aClass name asString.
	^nameToIndex at: name ifAbsent: [ | meta i |
		meta := soil objectRepository metaSegment.
		i := meta newObjectIndex.
		meta at: i putName: name.
		nameToIndex at: name put: i.
		i]!

initialize

	nameToIndex := Dictionary new!

initializeFilesystem

	nameToIndex := Dictionary new!

loadFromMeta

	| meta |
	nameToIndex := Dictionary new.
	meta := soil objectRepository metaSegment.
	1 to: meta lastObjectIndex do: [:i | | name |
		name := meta nameAt: i.
		name ifNotNil: [nameToIndex at: name put: i]]!

open

	self loadFromMeta!

soil: aSoil

	soil := aSoil! !


"============================== SoilClusterRecord =========================="!

!SoilClusterRecord class publicMethods !

new

	^super new initialize!

readFrom: aStream

	^self new readFrom: aStream! !

!SoilClusterRecord publicMethods !

behaviorDescriptionAt: anInteger

	anInteger = 0 ifTrue: [^SoilBehaviorDescription meta].
	^behaviorDescriptions at: anInteger!

behaviorDescriptions

	^behaviorDescriptions!

bytes

	^bytes!

bytes: aByteArray

	bytes := aByteArray!

hasPreviousVersion

	^previousVersionPosition > 0!

indexIds

	^indexIds!

initialize

	behaviorDescriptions := OrderedCollection new.
	references := OrderedCollection new.
	indexIds := OrderedCollection new.
	previousVersionPosition := 0.
	version := 1!

object

	^object!

object: anObject

	object := anObject!

objectId

	^objectId!

objectId: anObjectId

	objectId := anObjectId!

position

	^position!

position: anInteger

	position := anInteger!

previousVersionPosition

	^previousVersionPosition!

references

	^references!

referenceAt: anInteger

	^references at: anInteger!

transaction

	^transaction!

transaction: aTransaction

	transaction := aTransaction!

version

	^version!

version: anInteger

	version := anInteger! !


"============================ SoilNewClusterVersion ========================="!

!SoilNewClusterVersion class publicMethods !

new

	^super new initialize! !

!SoilNewClusterVersion publicMethods !

behaviorDescriptionWithObjectId: anObjectId andVersion: aVersion

	^transaction resolveBehaviorAt: anObjectId version: aVersion!

indexOfBehaviorDescription: aClass
	"Answer the 1-based list index of aClass's behavior description, adding it
	 (allocating a meta id via the transaction) if not present."

	| idx |
	idx := 0.
	1 to: behaviorDescriptions size do: [:i |
		((behaviorDescriptions at: i) behaviorIdentifier = aClass name asString) ifTrue: [idx := i]].
	idx > 0 ifTrue: [^idx].
	behaviorDescriptions add: (transaction behaviorDescriptionFor: aClass).
	^behaviorDescriptions size!

indexOfExternalReference: anObject
	"v1 single cluster: everything is inlined; no external references."

	^0!

initialize

	super initialize.
	externalObjects := SoilObjectTable new!

serialize

	| ws |
	bytes ifNil: [self serializeObject].
	ws := SoilWriteStream new.
	self serializeOn: ws.
	^ws contents!

serializeObject

	| ws ser |
	ws := SoilWriteStream new.
	ser := transaction newSerializer.
	ser stream: ws; externalObjectRegistry: self.
	ser serialize: object.
	bytes := ws contents.
	^bytes!

serializeOn: aStream

	bytes ifNil: [self serializeObject].
	aStream nextPutLengthEncodedInteger: version.
	aStream nextPutLengthEncodedInteger: previousVersionPosition.
	aStream nextPutLengthEncodedInteger: behaviorDescriptions size.
	behaviorDescriptions do: [:behavior |
		aStream nextPutLengthEncodedInteger: behavior objectId index.
		aStream nextPutLengthEncodedInteger: behavior version].
	aStream nextPutLengthEncodedInteger: references size.
	references do: [:ref | ref writeOn: aStream].
	aStream nextPutLengthEncodedInteger: indexIds size.
	indexIds do: [:indexId |
		aStream nextPut: indexId size.
		aStream nextBytesPutAll: indexId].
	aStream nextPutLengthEncodedInteger: bytes size.
	aStream nextBytesPutAll: bytes! !


"========================= SoilPersistentClusterVersion ====================="!

!SoilPersistentClusterVersion publicMethods !

behaviorDescriptionWithObjectId: anObjectId andVersion: aVersion

	^transaction resolveBehaviorAt: anObjectId version: aVersion!

materializeObject

	^self materializeObjectUsing: transaction newMaterializer!

materializeObjectUsing: aMaterializer

	object := aMaterializer
		stream: (SoilReadStream on: bytes);
		externalObjectRegistry: self;
		materialize.
	^object!

readFrom: aStream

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
	bytes := aStream next: objSize! !


"============================== SoilTransaction ============================="!

!SoilTransaction publicMethods !

abort

	^self!

behaviorDescriptionFor: aClass
	"Answer a current behavior description for aClass with its meta object id."

	| idx |
	idx := soil behaviorRegistry indexForClass: aClass.
	^(SoilBehaviorDescription for: aClass)
		objectId: (SoilObjectId segment: 0 index: idx);
		yourself!

commit
	"Serialize the root graph as one cluster at 1:1 and write it."

	| record bytes |
	root ifNil: [^self].
	record := SoilNewClusterVersion new.
	record objectId: SoilObjectId root; object: root; transaction: self; version: 1.
	bytes := record serialize.
	soil objectRepository at: SoilObjectId root putBytes: bytes.
	soil objectRepository flush.
	^self!

newMaterializer

	^SoilMaterializer new soil: soil; yourself!

newSerializer

	^SoilSerializer new soil: soil; yourself!

resolveBehaviorAt: anObjectId version: aVersion
	"Resolve a meta object id to a behavior description via the meta segment."

	| name |
	name := soil behaviorRegistry classNameAtIndex: anObjectId index.
	^SoilBehaviorDescription for: (Smalltalk at: name asSymbol)!

root
	"Materialize and answer the root object, or nil if none stored."

	| record |
	record := soil objectRepository at: SoilObjectId root.
	record isNil ifTrue: [^nil].
	record transaction: self.
	^record materializeObject!

root: anObject

	root := anObject!

soil: aSoil

	soil := aSoil! !


"============================== SoilDatabase ================================"!

!SoilDatabase class publicMethods !

createOnPath: aString

	^(self path: aString) initializeFilesystem!

openOnPath: aString

	^(self path: aString) open!

path: aString

	^self new setPath: aString! !

!SoilDatabase publicMethods !

behaviorRegistry

	^behaviorRegistry!

close

	objectRepository ifNotNil: [objectRepository close]!

initializeFilesystem

	self pathReference ensureCreateDirectory.
	objectRepository := SoilObjectRepository new soil: self; yourself.
	objectRepository initializeFilesystem.
	behaviorRegistry := SoilBehaviorRegistry new soil: self; yourself.
	behaviorRegistry initializeFilesystem.
	^self!

newTransaction

	^SoilTransaction new soil: self; yourself!

objectRepository

	^objectRepository!

open

	objectRepository := SoilObjectRepository new soil: self; yourself.
	objectRepository loadSegments.
	behaviorRegistry := SoilBehaviorRegistry new soil: self; yourself.
	behaviorRegistry open.
	^self!

path

	^path!

pathReference

	^SoilFileReference path: path!

setPath: aString

	path := aString! !


"================================ SoilStoreTest ============================="!

!SoilStoreTest class publicMethods !

run

	| report ok db txn person db2 txn2 loaded |
	report := WriteStream on: String new.
	ok := true.
	(SoilFileReference path: 'soil_db_test') exists ifTrue: [(SoilFileReference path: 'soil_db_test') deleteAll].

	db := SoilDatabase createOnPath: 'soil_db_test'.
	txn := db newTransaction.
	person := SoilTestPerson name: 'Alice' age: 30.
	person friend: (SoilTestPerson name: 'Bob' age: 25).
	txn root: person.
	txn commit.
	db close.

	db2 := SoilDatabase openOnPath: 'soil_db_test'.
	txn2 := db2 newTransaction.
	loaded := txn2 root.
	ok := ok & (self check: 'root not nil' expected: true actual: loaded notNil on: report).
	ok := ok & (self check: 'root name' expected: 'Alice' actual: loaded name on: report).
	ok := ok & (self check: 'root age' expected: 30 actual: loaded age on: report).
	ok := ok & (self check: 'friend name' expected: 'Bob' actual: loaded friend name on: report).
	db2 close.
	(SoilFileReference path: 'soil_db_test') deleteAll.

	report nextPutAll: (ok ifTrue: ['ALL PASS'] ifFalse: ['*** FAILURES ***']).
	^report contents! !

!SoilStoreTest class privateMethods !

check: label expected: expected actual: actual on: report

	| pass |
	pass := expected = actual.
	report nextPutAll: (pass ifTrue: ['ok   '] ifFalse: ['FAIL ']); nextPutAll: label;
		nextPutAll: ' exp='; nextPutAll: expected printString; nextPutAll: ' act='; nextPutAll: actual printString;
		nextPut: (Character value: 10).
	^pass! !


"===== Soil application-class redirects (documentation API: Soil createOnPath:) ====="!
"The 'Soil' global is the ENVY application; these class-side redirects let the
 documented `Soil createOnPath:` / `Soil openOnPath:` entry points forward to
 SoilDatabase, keeping the public API consistent with upstream Soil docs."!

!Soil class publicMethods !

createOnPath: aString

	^SoilDatabase createOnPath: aString!

openOnPath: aString

	^SoilDatabase openOnPath: aString! !

