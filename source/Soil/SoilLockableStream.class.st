Class {
	#name : 'SoilLockableStream',
	#superclass : 'Object',
	#instVars : [
		'fileDescriptor',
		'position',
		'readOnly',
		'locks'
	],
	#pools : [
		'CfsConstants',
		'CldtConstants'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilLockableStream class >> path: aStringPath [
	"Open (creating if needed) a read/write binary stream over the file at aStringPath."

	^self new initializePath: aStringPath; yourself
]

{ #category : 'Not categorized' }
SoilLockableStream class >> readOnlyPath: aStringPath [
	"Open an existing file read-only. Used by recovery so it does not request
	 write access to a file that may already be open for writing."

	^self new initializeReadOnlyPath: aStringPath; yourself
]

{ #category : 'Not categorized' }
SoilLockableStream >> atEnd [

	^self position >= self size
]

{ #category : 'Not categorized' }
SoilLockableStream >> close [

	fileDescriptor ifNotNil: [
		fileDescriptor close.
		fileDescriptor := nil].
	locks := OrderedCollection new
]

{ #category : 'Not categorized' }
SoilLockableStream >> flush [
	"Force buffered writes to disk (CFS flush performs an fsync-equivalent)."

	fileDescriptor ifNotNil: [fileDescriptor flush]
]

{ #category : 'Not categorized' }
SoilLockableStream >> initializePath: aStringPath [

	| fd |
	fd := CfsFileDescriptor open: aStringPath oflag: (ORDWR bitOr: OCREAT).
	fd isCfsError ifTrue: [^self error: 'Soil: cannot open file: ', aStringPath printString].
	fileDescriptor := fd.
	position := 0.
	readOnly := false.
	locks := OrderedCollection new
]

{ #category : 'Not categorized' }
SoilLockableStream >> initializeReadOnlyPath: aStringPath [

	| fd |
	fd := CfsFileDescriptor open: aStringPath oflag: ORDONLY.
	fd isCfsError ifTrue: [^self error: 'Soil: cannot open file read-only: ', aStringPath printString].
	fileDescriptor := fd.
	position := 0.
	readOnly := true.
	locks := OrderedCollection new
]

{ #category : 'Not categorized' }
SoilLockableStream >> isOpen [

	^fileDescriptor notNil
]

{ #category : 'Not categorized' }
SoilLockableStream >> lockAppendingFor: lockContext [

	^self registerLock: (SoilRangeLock from: 0 to: 0 context: lockContext)
]

{ #category : 'Not categorized' }
SoilLockableStream >> lockFrom: from length: length for: lockContext [

	^self registerLock: (SoilRangeLock from: from length: length context: lockContext)
]

{ #category : 'Not categorized' }
SoilLockableStream >> lockFrom: from to: to for: lockContext [

	^self registerLock: (SoilRangeLock from: from to: to context: lockContext)
]

{ #category : 'Not categorized' }
SoilLockableStream >> lockFromOsIfNeeded: lock [
	"v1 single-image: OS-level locking deferred. CFS supports
	 fileDescriptor lock: FWRLOCK start: s len: n - to be wired in later."

	^self
]

{ #category : 'Not categorized' }
SoilLockableStream >> locks [

	^locks
]

{ #category : 'Not categorized' }
SoilLockableStream >> next [
	"Answer the next byte (an Integer) or nil at end of file."

	| buf n |
	fileDescriptor lseek: position whence: SEEKSET.
	buf := ByteArray new: 1.
	n := fileDescriptor read: buf startingAt: 1 nbyte: 1.
	(n isCfsError or: [n < 1]) ifTrue: [^nil].
	position := position + 1.
	^buf at: 1
]

{ #category : 'Not categorized' }
SoilLockableStream >> next: anInteger [
	"Answer the next anInteger bytes as a ByteArray (possibly shorter at EOF)."

	| buf n |
	fileDescriptor lseek: position whence: SEEKSET.
	buf := ByteArray new: anInteger.
	n := fileDescriptor read: buf startingAt: 1 nbyte: anInteger.
	n isCfsError ifTrue: [^self error: 'Soil: read error'].
	position := position + n.
	n < anInteger ifTrue: [^buf copyFrom: 1 to: n].
	^buf
]

{ #category : 'Not categorized' }
SoilLockableStream >> nextBytesPutAll: aCollection [

	^self nextPutAll: aCollection
]

{ #category : 'Not categorized' }
SoilLockableStream >> nextLengthEncodedInteger [
	"Read a base-128, little-endian, MSB-continuation integer."

	| value |
	value := self next.
	(value < 128) ifTrue: [^value].
	^(self nextLengthEncodedInteger bitShift: 7) bitOr: (value bitAnd: 127)
]

{ #category : 'Not categorized' }
SoilLockableStream >> nextPut: aByte [
	"Write a single byte (an Integer in 0..255)."

	| buf |
	fileDescriptor lseek: position whence: SEEKSET.
	buf := ByteArray with: aByte.
	fileDescriptor write: buf startingAt: 1 nbyte: 1.
	position := position + 1.
	^aByte
]

{ #category : 'Not categorized' }
SoilLockableStream >> nextPutAll: aByteArrayOrString [
	"Write all bytes of the argument (ByteArray or String accepted by CFS)."

	| size |
	size := aByteArrayOrString size.
	fileDescriptor lseek: position whence: SEEKSET.
	fileDescriptor write: aByteArrayOrString startingAt: 1 nbyte: size.
	position := position + size.
	^aByteArrayOrString
]

{ #category : 'Not categorized' }
SoilLockableStream >> nextPutLengthEncodedInteger: anInteger [
	"Write anInteger using base-128, little-endian, MSB-continuation encoding."

	anInteger < 128 ifTrue: [^self nextPut: anInteger].
	self nextPut: ((anInteger bitAnd: 127) bitOr: 128).
	self nextPutLengthEncodedInteger: (anInteger bitShift: -7)
]

{ #category : 'Not categorized' }
SoilLockableStream >> peek [
	"Answer the next byte without advancing, or nil at end."

	| buf n |
	fileDescriptor lseek: position whence: SEEKSET.
	buf := ByteArray new: 1.
	n := fileDescriptor read: buf startingAt: 1 nbyte: 1.
	(n isCfsError or: [n < 1]) ifTrue: [^nil].
	^buf at: 1
]

{ #category : 'Not categorized' }
SoilLockableStream >> position [

	^position
]

{ #category : 'Not categorized' }
SoilLockableStream >> position: anInteger [

	position := anInteger
]

{ #category : 'Not categorized' }
SoilLockableStream >> readInto: aCollection startingAt: startIndex count: count [
	"Read count bytes into aCollection starting at startIndex. Answer aCollection."

	| n |
	fileDescriptor lseek: position whence: SEEKSET.
	n := fileDescriptor read: aCollection startingAt: startIndex nbyte: count.
	n isCfsError ifTrue: [^self error: 'Soil: readInto error'].
	position := position + n.
	^aCollection
]

{ #category : 'Not categorized' }
SoilLockableStream >> readOnly [

	^readOnly ifNil: [readOnly := false]
]

{ #category : 'Not categorized' }
SoilLockableStream >> registerLock: lock [

	self lockFromOsIfNeeded: lock.
	locks add: lock.
	^lock
]

{ #category : 'Not categorized' }
SoilLockableStream >> releaseAllLocks [

	locks copy do: [:lock | lock release].
	locks := OrderedCollection new
]

{ #category : 'Not categorized' }
SoilLockableStream >> setToEnd [

	position := self size
]

{ #category : 'Not categorized' }
SoilLockableStream >> size [

	^fileDescriptor size
]

{ #category : 'Not categorized' }
SoilLockableStream >> sync [
	"Stronger durability barrier; maps to CFS flush for now."

	self flush
]

{ #category : 'Not categorized' }
SoilLockableStream >> unlockFrom: from to: to for: lockContext [

	| lock |
	lock := locks
		detect: [:each | each from = from and: [each to = to and: [each context = lockContext]]]
		ifNone: [^self].
	lock release.
	locks remove: lock ifAbsent: []
]
