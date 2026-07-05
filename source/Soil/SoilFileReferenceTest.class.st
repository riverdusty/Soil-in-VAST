Class {
	#name : 'SoilFileReferenceTest',
	#superclass : 'Object',
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilFileReferenceTest class >> check: label expected: expected actual: actual on: report [

	| pass |
	pass := expected = actual.
	report nextPutAll: (pass ifTrue: ['ok   '] ifFalse: ['FAIL ']); nextPutAll: label;
		nextPutAll: ' exp='; nextPutAll: expected printString; nextPutAll: ' act='; nextPutAll: actual printString;
		nextPut: (Character value: 10).
	^pass
]

{ #category : 'Not categorized' }
SoilFileReferenceTest class >> run [

	| report ok base sub |
	report := WriteStream on: String new.
	ok := true.
	base := SoilFileReference path: 'soil_fr_test'.
	base exists ifTrue: [base deleteAll].
	sub := base / 'segments' / '1'.
	sub ensureCreateDirectory.
	ok := ok & (self check: 'created nested dir exists' expected: true actual: sub exists on: report).
	ok := ok & (self check: 'base exists' expected: true actual: base exists on: report).
	ok := ok & (self check: 'isDirectory' expected: true actual: sub isDirectory on: report).
	ok := ok & (self check: 'basename' expected: '1' actual: sub basename on: report).
	ok := ok & (self check: 'pathString' expected: 'soil_fr_test/segments/1' actual: sub pathString on: report).
	ok := ok & (self check: 'segments has 1 child' expected: 1 actual: (base / 'segments') children size on: report).
	base deleteAll.
	ok := ok & (self check: 'deleted' expected: false actual: base exists on: report).
	report nextPutAll: (ok ifTrue: ['ALL PASS'] ifFalse: ['*** FAILURES ***']).
	^report contents
]
