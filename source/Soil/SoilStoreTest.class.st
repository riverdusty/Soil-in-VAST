Class {
	#name : 'SoilStoreTest',
	#superclass : 'Object',
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilStoreTest class >> check: label expected: expected actual: actual on: report [

	| pass |
	pass := expected = actual.
	report nextPutAll: (pass ifTrue: ['ok   '] ifFalse: ['FAIL ']); nextPutAll: label;
		nextPutAll: ' exp='; nextPutAll: expected printString; nextPutAll: ' act='; nextPutAll: actual printString;
		nextPut: (Character value: 10).
	^pass
]

{ #category : 'Not categorized' }
SoilStoreTest class >> run [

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
	^report contents
]
