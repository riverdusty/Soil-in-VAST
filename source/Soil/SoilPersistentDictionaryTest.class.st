Class {
	#name : 'SoilPersistentDictionaryTest',
	#superclass : 'Object',
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilPersistentDictionaryTest class >> check: label expected: expected actual: actual on: report [

	| pass |
	pass := expected = actual.
	report nextPutAll: (pass ifTrue: ['ok   '] ifFalse: ['FAIL ']); nextPutAll: label;
		nextPutAll: ' exp='; nextPutAll: expected printString; nextPutAll: ' act='; nextPutAll: actual printString;
		nextPut: (Character value: 10).
	^pass
]

{ #category : 'Not categorized' }
SoilPersistentDictionaryTest class >> run [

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
	^report contents
]
