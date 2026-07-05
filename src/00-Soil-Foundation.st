"=============================================================================
 Soil for the VAST Platform - Foundation validation slice
 -----------------------------------------------------------------------------
 This file is a small, self-contained slice used to validate:
   (1) the VAST chunk fileIn format used for the whole port, and
   (2) the CFS-backed I/O foundation (read/write round-trip, length-encoded
       integers) and the UTF-8 codec.

 File this into the 'Soil' application (or a 'SoilFile' subapplication).
 After filing in, evaluate:   SoilCfsSmokeTest run
 It should answer a String ending in 'ALL PASS'.
 ============================================================================="!


"--- Class definitions (all first, so methods compile against existing classes) ---"!

Object subclass: #SoilRangeLock
    classInstanceVariableNames: ''
    instanceVariableNames: 'from to context '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilLockableStream
    classInstanceVariableNames: ''
    instanceVariableNames: 'fileDescriptor position readOnly locks '
    classVariableNames: ''
    poolDictionaries: 'CfsConstants CldtConstants '!

Object subclass: #SoilUtf8Codec
    classInstanceVariableNames: ''
    instanceVariableNames: ''
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilCfsSmokeTest
    classInstanceVariableNames: ''
    instanceVariableNames: ''
    classVariableNames: ''
    poolDictionaries: 'CfsConstants '!


"=============================== SoilRangeLock ==============================="!

!SoilRangeLock class publicMethods !

from: anInteger length: aLength context: anObject

	^self new setFrom: anInteger to: anInteger + aLength context: anObject!

from: anInteger to: another context: anObject

	^self new setFrom: anInteger to: another context: anObject! !

!SoilRangeLock publicMethods !

context

	^context!

from

	^from!

lockInMemory: aRegistry
	"v1 single-image: no in-image lock registry yet."

	^self!

lockOn: aLockableStream
	"v1 single-image: no OS-level lock yet (CFS lock:start:len: to be added later)."

	^self!

release
	"v1 single-image: nothing to release yet."

	^self!

setFrom: anInteger to: another context: anObject

	from := anInteger.
	to := another.
	context := anObject!

to

	^to! !


"============================= SoilLockableStream ============================"!

!SoilLockableStream class publicMethods !

path: aStringPath
	"Open (creating if needed) a read/write binary stream over the file at aStringPath."

	^self new initializePath: aStringPath; yourself!

readOnlyPath: aStringPath
	"Open an existing file read-only. Used by recovery so it does not request
	 write access to a file that may already be open for writing."

	^self new initializeReadOnlyPath: aStringPath; yourself! !

!SoilLockableStream publicMethods !

atEnd

	^self position >= self size!

close

	fileDescriptor ifNotNil: [
		fileDescriptor close.
		fileDescriptor := nil].
	locks := OrderedCollection new!

flush
	"Force buffered writes to disk (CFS flush performs an fsync-equivalent)."

	fileDescriptor ifNotNil: [fileDescriptor flush]!

initializePath: aStringPath

	| fd |
	fd := CfsFileDescriptor open: aStringPath oflag: (ORDWR bitOr: OCREAT).
	fd isCfsError ifTrue: [^self error: 'Soil: cannot open file: ', aStringPath printString].
	fileDescriptor := fd.
	position := 0.
	readOnly := false.
	locks := OrderedCollection new!

initializeReadOnlyPath: aStringPath

	| fd |
	fd := CfsFileDescriptor open: aStringPath oflag: ORDONLY.
	fd isCfsError ifTrue: [^self error: 'Soil: cannot open file read-only: ', aStringPath printString].
	fileDescriptor := fd.
	position := 0.
	readOnly := true.
	locks := OrderedCollection new!

isOpen

	^fileDescriptor notNil!

lockAppendingFor: lockContext

	^self registerLock: (SoilRangeLock from: 0 to: 0 context: lockContext)!

lockFrom: from length: length for: lockContext

	^self registerLock: (SoilRangeLock from: from length: length context: lockContext)!

lockFrom: from to: to for: lockContext

	^self registerLock: (SoilRangeLock from: from to: to context: lockContext)!

locks

	^locks!

next
	"Answer the next byte (an Integer) or nil at end of file."

	| buf n |
	fileDescriptor lseek: position whence: SEEKSET.
	buf := ByteArray new: 1.
	n := fileDescriptor read: buf startingAt: 1 nbyte: 1.
	(n isCfsError or: [n < 1]) ifTrue: [^nil].
	position := position + 1.
	^buf at: 1!

next: anInteger
	"Answer the next anInteger bytes as a ByteArray (possibly shorter at EOF)."

	| buf n |
	fileDescriptor lseek: position whence: SEEKSET.
	buf := ByteArray new: anInteger.
	n := fileDescriptor read: buf startingAt: 1 nbyte: anInteger.
	n isCfsError ifTrue: [^self error: 'Soil: read error'].
	position := position + n.
	n < anInteger ifTrue: [^buf copyFrom: 1 to: n].
	^buf!

nextLengthEncodedInteger
	"Read a base-128, little-endian, MSB-continuation integer."

	| value |
	value := self next.
	(value < 128) ifTrue: [^value].
	^(self nextLengthEncodedInteger bitShift: 7) bitOr: (value bitAnd: 127)!

nextPut: aByte
	"Write a single byte (an Integer in 0..255)."

	| buf |
	fileDescriptor lseek: position whence: SEEKSET.
	buf := ByteArray with: aByte.
	fileDescriptor write: buf startingAt: 1 nbyte: 1.
	position := position + 1.
	^aByte!

nextPutAll: aByteArrayOrString
	"Write all bytes of the argument (ByteArray or String accepted by CFS)."

	| size |
	size := aByteArrayOrString size.
	fileDescriptor lseek: position whence: SEEKSET.
	fileDescriptor write: aByteArrayOrString startingAt: 1 nbyte: size.
	position := position + size.
	^aByteArrayOrString!

nextPutLengthEncodedInteger: anInteger
	"Write anInteger using base-128, little-endian, MSB-continuation encoding."

	anInteger < 128 ifTrue: [^self nextPut: anInteger].
	self nextPut: ((anInteger bitAnd: 127) bitOr: 128).
	self nextPutLengthEncodedInteger: (anInteger bitShift: -7)!

peek
	"Answer the next byte without advancing, or nil at end."

	| buf n |
	fileDescriptor lseek: position whence: SEEKSET.
	buf := ByteArray new: 1.
	n := fileDescriptor read: buf startingAt: 1 nbyte: 1.
	(n isCfsError or: [n < 1]) ifTrue: [^nil].
	^buf at: 1!

position

	^position!

position: anInteger

	position := anInteger!

readInto: aCollection startingAt: startIndex count: count
	"Read count bytes into aCollection starting at startIndex. Answer aCollection."

	| n |
	fileDescriptor lseek: position whence: SEEKSET.
	n := fileDescriptor read: aCollection startingAt: startIndex nbyte: count.
	n isCfsError ifTrue: [^self error: 'Soil: readInto error'].
	position := position + n.
	^aCollection!

readOnly

	^readOnly ifNil: [readOnly := false]!

registerLock: lock

	self lockFromOsIfNeeded: lock.
	locks add: lock.
	^lock!

releaseAllLocks

	locks copy do: [:lock | lock release].
	locks := OrderedCollection new!

setToEnd

	position := self size!

size

	^fileDescriptor size!

sync
	"Stronger durability barrier; maps to CFS flush for now."

	self flush!

unlockFrom: from to: to for: lockContext

	| lock |
	lock := locks
		detect: [:each | each from = from and: [each to = to and: [each context = lockContext]]]
		ifNone: [^self].
	lock release.
	locks remove: lock ifAbsent: []! !

!SoilLockableStream privateMethods !

lockFromOsIfNeeded: lock
	"v1 single-image: OS-level locking deferred. CFS supports
	 fileDescriptor lock: FWRLOCK start: s len: n - to be wired in later."

	^self! !


"================================ SoilUtf8Codec =============================="!

!SoilUtf8Codec class publicMethods !

decodeBytes: aByteArray
	"Decode a UTF-8 ByteArray into a String of Characters.
	 NOTE: code points > 255 require VAST wide-character support; only used
	 for wide strings, which the v1 core object store does not exercise."

	| rs ws b cp |
	rs := ReadStream on: aByteArray.
	ws := WriteStream on: (String new: aByteArray size).
	[rs atEnd] whileFalse: [
		b := rs next.
		b < 128
			ifTrue: [cp := b]
			ifFalse: [
				(b bitAnd: 224) = 192
					ifTrue: [cp := ((b bitAnd: 31) bitShift: 6) bitOr: (rs next bitAnd: 63)]
					ifFalse: [
						(b bitAnd: 240) = 224
							ifTrue: [
								cp := (b bitAnd: 15) bitShift: 12.
								cp := cp bitOr: ((rs next bitAnd: 63) bitShift: 6).
								cp := cp bitOr: (rs next bitAnd: 63)]
							ifFalse: [
								cp := (b bitAnd: 7) bitShift: 18.
								cp := cp bitOr: ((rs next bitAnd: 63) bitShift: 12).
								cp := cp bitOr: ((rs next bitAnd: 63) bitShift: 6).
								cp := cp bitOr: (rs next bitAnd: 63)]]].
		ws nextPut: (Character value: cp)].
	^ws contents!

encodeString: aString
	"Encode a String of Characters into a UTF-8 ByteArray."

	| ws |
	ws := WriteStream on: (ByteArray new: aString size + 8).
	aString do: [:ch | self encodeCodePoint: ch asInteger on: ws].
	^ws contents! !

!SoilUtf8Codec class privateMethods !

encodeCodePoint: cp on: ws

	cp < 128 ifTrue: [^ws nextPut: cp].
	cp < 2048 ifTrue: [
		ws nextPut: (192 bitOr: (cp bitShift: -6)).
		ws nextPut: (128 bitOr: (cp bitAnd: 63)).
		^self].
	cp < 65536 ifTrue: [
		ws nextPut: (224 bitOr: (cp bitShift: -12)).
		ws nextPut: (128 bitOr: ((cp bitShift: -6) bitAnd: 63)).
		ws nextPut: (128 bitOr: (cp bitAnd: 63)).
		^self].
	ws nextPut: (240 bitOr: (cp bitShift: -18)).
	ws nextPut: (128 bitOr: ((cp bitShift: -12) bitAnd: 63)).
	ws nextPut: (128 bitOr: ((cp bitShift: -6) bitAnd: 63)).
	ws nextPut: (128 bitOr: (cp bitAnd: 63))! !


"============================== SoilCfsSmokeTest ============================="!

!SoilCfsSmokeTest class publicMethods !

run
	"Validate the CFS-backed stream foundation and the UTF-8 codec end to end.
	 Answer a String report; a passing run ends with 'ALL PASS'."

	| path s report ok bytes lei utf decoded |
	report := WriteStream on: String new.
	ok := true.
	path := 'soil_cfs_smoke.tmp'.

	"--- write phase ---"
	s := SoilLockableStream path: path.
	s position: 0.
	s nextPut: 65; nextPut: 66; nextPut: 67.
	s nextPutAll: #[1 2 3 250 255].
	s nextPutLengthEncodedInteger: 300.
	s nextPutLengthEncodedInteger: 16384.
	s flush; close.

	"--- read phase ---"
	s := SoilLockableStream readOnlyPath: path.
	ok := ok & (self check: 'byte A' expected: 65 actual: s next on: report).
	ok := ok & (self check: 'byte B' expected: 66 actual: s next on: report).
	ok := ok & (self check: 'byte C' expected: 67 actual: s next on: report).
	bytes := s next: 5.
	ok := ok & (self check: 'bulk bytes' expected: #[1 2 3 250 255] actual: bytes on: report).
	lei := s nextLengthEncodedInteger.
	ok := ok & (self check: 'lei 300' expected: 300 actual: lei on: report).
	lei := s nextLengthEncodedInteger.
	ok := ok & (self check: 'lei 16384' expected: 16384 actual: lei on: report).
	ok := ok & (self check: 'atEnd' expected: true actual: s atEnd on: report).
	s close.
	CfsFileDescriptor remove: path.

	"--- UTF-8 codec ---"
	utf := SoilUtf8Codec encodeString: (String with: (Character value: 233)).
	ok := ok & (self check: 'utf8 encode e-acute' expected: #[195 169] actual: utf on: report).
	decoded := SoilUtf8Codec decodeBytes: #[195 169].
	ok := ok & (self check: 'utf8 decode e-acute size' expected: 1 actual: decoded size on: report).
	ok := ok & (self check: 'utf8 decode e-acute code' expected: 233 actual: (decoded at: 1) asInteger on: report).

	report nextPutAll: (ok ifTrue: ['ALL PASS'] ifFalse: ['*** FAILURES ABOVE ***']).
	^report contents! !

!SoilCfsSmokeTest class privateMethods !

check: label expected: expected actual: actual on: report
	"Append a line to the report; answer whether expected = actual."

	| pass |
	pass := expected = actual.
	report
		nextPutAll: (pass ifTrue: ['ok   '] ifFalse: ['FAIL ']);
		nextPutAll: label;
		nextPutAll: ' expected='; nextPutAll: expected printString;
		nextPutAll: ' actual='; nextPutAll: actual printString;
		nextPut: (Character value: 10).
	^pass! !
