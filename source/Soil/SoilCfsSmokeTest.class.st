Class {
	#name : 'SoilCfsSmokeTest',
	#superclass : 'Object',
	#pools : [
		'CfsConstants'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilCfsSmokeTest class >> check: label expected: expected actual: actual on: report [
	"Append a line to the report; answer whether expected = actual."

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
SoilCfsSmokeTest class >> run [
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
	^report contents
]
