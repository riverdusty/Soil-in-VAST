Class {
	#name : 'SoilStorageSmokeTest',
	#superclass : 'Object',
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilStorageSmokeTest class >> check: label expected: expected actual: actual on: report [

	| pass |
	pass := expected = actual.
	report
		nextPutAll: (pass ifTrue: ['ok   '] ifFalse: ['FAIL ']);
		nextPutAll: label;
		nextPutAll: ' expected='; nextPutAll: expected printString;
		nextPutAll: ' actual='; nextPutAll: actual printString;
		nextPut: (Character value: 10).
	^pass
]

{ #category : 'Not categorized' }
SoilStorageSmokeTest class >> run [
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
	^report contents
]
