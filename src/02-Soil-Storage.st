"=============================================================================
 Soil for the VAST Platform - Storage substrate (Batch A of Soil-Core)
 -----------------------------------------------------------------------------
 Faithful low-level storage: object ids (8 bytes: 2-byte segment + 6-byte index,
 big-endian), the binary-file base, the append-only object file (record heap),
 and the index file (object-index -> file-position slots). Locking/mutex is
 elided for the v1 single-image 'simple commit' path.

 Prerequisite: 00-Soil-Foundation.st, 01-Soil-Serializer.st.
 After filing in, evaluate:   SoilStorageSmokeTest run   -> ends 'ALL PASS'.
 ============================================================================="!


"---------------------------- Class definitions -----------------------------"!

Object subclass: #SoilBinaryFile
    classInstanceVariableNames: ''
    instanceVariableNames: 'stream '
    classVariableNames: ''
    poolDictionaries: ''!

SoilBinaryFile subclass: #SoilSegmentFile
    classInstanceVariableNames: ''
    instanceVariableNames: 'segment path '
    classVariableNames: ''
    poolDictionaries: ''!

SoilSegmentFile subclass: #SoilObjectFile
    classInstanceVariableNames: ''
    instanceVariableNames: ''
    classVariableNames: ''
    poolDictionaries: ''!

SoilSegmentFile subclass: #SoilObjectIndexFile
    classInstanceVariableNames: ''
    instanceVariableNames: 'currentLastObjectIndex '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilStorageSmokeTest
    classInstanceVariableNames: ''
    instanceVariableNames: ''
    classVariableNames: ''
    poolDictionaries: ''!


"==================== Byte-encoding extensions (big-endian) =================="!

!Integer publicMethods !

asByteArrayOfSize: aByteCount
	"Answer a big-endian ByteArray of aByteCount bytes representing the receiver."

	| bytes value |
	bytes := ByteArray new: aByteCount.
	value := self.
	aByteCount to: 1 by: -1 do: [:i |
		bytes at: i put: (value bitAnd: 255).
		value := value bitShift: -8].
	^bytes! !

!ByteArray publicMethods !

soilAsInteger
	"Interpret the receiver as a big-endian unsigned integer. Named with a
	 soil prefix to avoid overwriting the kernel ByteArray>>asInteger (which
	 we must not edit / would require a CLDT scratch edition)."

	| value |
	value := 0.
	1 to: self size do: [:i | value := (value bitShift: 8) bitOr: (self at: i)].
	^value! !


"================================ SoilObjectId =============================="!
"NOTE: a minimal SoilObjectId was defined in 01-Soil-Serializer.st for the
 standalone serializer. Soil-Core needs the faithful 8-byte version; this
 redefinition replaces it (same instance variables, richer protocol)."!

Object subclass: #SoilObjectId
    classInstanceVariableNames: ''
    instanceVariableNames: 'segment index '
    classVariableNames: 'RootObjectId '
    poolDictionaries: ''!

!SoilObjectId class publicMethods !

readFrom: aStream
	"2-byte segment + 6-byte index, big-endian."

	| seg idx |
	seg := (aStream next: 2) soilAsInteger.
	idx := (aStream next: 6) soilAsInteger.
	^self segment: seg index: idx!

root

	^RootObjectId ifNil: [RootObjectId := self basicNew setSegment: 1 index: 1]!

segment: segmentId index: anIndex

	(segmentId = 1 and: [anIndex = 1]) ifTrue: [^self root].
	^self basicNew setSegment: segmentId index: anIndex! !

!SoilObjectId publicMethods !

asByteArray

	^(segment asByteArrayOfSize: 2), (index asByteArrayOfSize: 6)!

isInitialized

	^index > 0!

isMeta

	^segment = 0!

isRemoved

	^segment = 0 and: [index = 0]!

setIndex: anInteger

	index := anInteger!

writeOn: aStream

	aStream nextPutAll: (segment asByteArrayOfSize: 2).
	aStream nextPutAll: (index asByteArrayOfSize: 6)! !


"=============================== SoilBinaryFile =============================="!

!SoilBinaryFile publicMethods !

close

	stream ifNotNil: [stream close. stream := nil]!

flush

	stream flush!

headerSize

	^self prefix size!

initializeFilesystem

	self initializeHeader.
	self initializeStart.
	self flush!

initializeHeader

	self stream position: 0.
	self stream nextPutAll: self prefix!

initializeStart
	"subclasses may write reserved bytes after the header"

	^self!

isOpen

	^stream notNil and: [stream isOpen]!

prefix

	^self subclassResponsibility!

readHeader

	| readPrefix |
	stream position: 0.
	readPrefix := stream next: self prefix size.
	readPrefix = self prefix ifFalse: [^self error: 'Soil: incorrect file prefix']!

stream

	^stream ifNil: [stream := SoilLockableStream path: self path]!

stream: aStream

	stream := aStream! !


"=============================== SoilSegmentFile ============================="!

!SoilSegmentFile publicMethods !

path

	^path!

path: aStringPath

	path := aStringPath!

segment

	^segment!

segment: aSegment

	segment := aSegment!

soil

	^segment soil! !


"================================ SoilObjectFile ============================="!

!SoilObjectFile publicMethods !

appendBytes: aCollection
	"Append aCollection at end of file; answer the position it was written at."

	| position |
	position := stream size.
	stream position: position.
	stream nextPutAll: aCollection.
	stream flush.
	^position!

basicAtPosition: anInteger length: length

	stream position: anInteger.
	^stream next: length!

initializeFilesystem

	super initializeFilesystem.
	self writeContentsToDisk!

initializeStart
	"reserve the bytes between the header and the first record (segment
	 version area); records are appended after recordStart"

	stream position: self headerSize.
	stream nextPutAll: (ByteArray new: self recordStart - self headerSize)!

prefix
	"ByteArray of 'SOIL|OBJECT ' (12 bytes) - a literal so we need no String extension."

	^#[83 79 73 76 124 79 66 74 69 67 84 32]!

recordStart

	^(segment notNil and: [segment id = 0])
		ifTrue: [self headerSize + 16]
		ifFalse: [self headerSize + 8]!

size

	^stream size!

versionSize

	^8!

writeContentsToDisk

	self isOpen ifTrue: [stream sync]! !


"============================== SoilObjectIndexFile =========================="!

!SoilObjectIndexFile publicMethods !

at: index

	stream position: (self indexPositionAt: index).
	^(stream next: self objectIndexSize) soilAsInteger!

at: index putPosition: position

	(position > 0) ifFalse: [^self error: 'Soil: object index position must be > 0'].
	stream position: (self indexPositionAt: index).
	stream nextPutAll: (position asByteArrayOfSize: self objectIndexSize).
	stream flush!

basicLastObjectIndex: anInteger

	stream position: self headerSize.
	stream nextPutAll: (anInteger asByteArrayOfSize: self objectIndexSize).
	stream flush!

indexPositionAt: anInteger

	(anInteger > 0) ifFalse: [^self error: 'Soil: object index must be > 0'].
	^self headerSize + self objectIndexSize + (anInteger - 1 * self objectIndexSize)!

initializeStart

	currentLastObjectIndex := 0.
	self basicLastObjectIndex: 0.
	self at: 1 putPosition: 1!

lastObjectIndex

	stream position: self headerSize.
	^(stream next: self objectIndexSize) soilAsInteger!

lastObjectIndex: anInteger

	self basicLastObjectIndex: anInteger.
	currentLastObjectIndex := anInteger!

nextIndex

	^self lastObjectIndex + 1!

objectIndexSize

	^8!

positionAt: anInteger

	stream position: (self indexPositionAt: anInteger).
	^(stream next: self objectIndexSize) soilAsInteger!

prefix
	"ByteArray of 'SOIL|OBJECT INDEX' (17 bytes)."

	^#[83 79 73 76 124 79 66 74 69 67 84 32 73 78 68 69 88]! !


"============================= SoilStorageSmokeTest =========================="!

!SoilStorageSmokeTest class publicMethods !

run
	"Validate the storage substrate on real CFS. Passing run ends 'ALL PASS'."

	| report ok of idf bytes pos back oid oid2 |
	report := WriteStream on: String new.
	ok := true.

	"--- object file: append + read back by position ---"
	of := SoilObjectFile new.
	of path: 'soil_obj.tmp'.
	of initializeFilesystem.
	bytes := #[10 20 30 40 50 60 70].
	pos := of appendBytes: bytes.
	back := of basicAtPosition: pos length: bytes size.
	ok := ok & (self check: 'object roundtrip' expected: bytes actual: back on: report).
	ok := ok & (self check: 'append aligns to recordStart' expected: of recordStart actual: pos on: report).
	of close.

	"--- index file: index -> position slots ---"
	idf := SoilObjectIndexFile new.
	idf path: 'soil_idx.tmp'.
	idf initializeFilesystem.
	idf at: 5 putPosition: pos.
	ok := ok & (self check: 'index slot 5' expected: pos actual: (idf positionAt: 5) on: report).
	ok := ok & (self check: 'index slot 1 placeholder' expected: 1 actual: (idf positionAt: 1) on: report).
	idf lastObjectIndex: 5.
	ok := ok & (self check: 'lastObjectIndex' expected: 5 actual: idf lastObjectIndex on: report).
	idf close.

	"--- object id 8-byte big-endian encoding ---"
	oid := SoilObjectId segment: 1 index: 1.
	ok := ok & (self check: 'root id bytes' expected: #[0 1 0 0 0 0 0 1] actual: oid asByteArray on: report).
	oid := SoilObjectId segment: 7 index: 259.
	oid2 := SoilObjectId readFrom: (SoilReadStream on: oid asByteArray).
	ok := ok & (self check: 'id segment roundtrip' expected: 7 actual: oid2 segment on: report).
	ok := ok & (self check: 'id index roundtrip' expected: 259 actual: oid2 index on: report).

	CfsFileDescriptor remove: 'soil_obj.tmp'.
	CfsFileDescriptor remove: 'soil_idx.tmp'.

	report nextPutAll: (ok ifTrue: ['ALL PASS'] ifFalse: ['*** FAILURES ABOVE ***']).
	^report contents! !

!SoilStorageSmokeTest class privateMethods !

check: label expected: expected actual: actual on: report

	| pass |
	pass := expected = actual.
	report
		nextPutAll: (pass ifTrue: ['ok   '] ifFalse: ['FAIL ']);
		nextPutAll: label;
		nextPutAll: ' expected='; nextPutAll: expected printString;
		nextPutAll: ' actual='; nextPutAll: actual printString;
		nextPut: (Character value: 10).
	^pass! !
