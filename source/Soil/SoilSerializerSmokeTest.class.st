Class {
	#name : 'SoilSerializerSmokeTest',
	#superclass : 'Object',
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilSerializerSmokeTest class >> check: label expected: expected actual: actual on: report [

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
SoilSerializerSmokeTest class >> roundTrip: anObject [
	"Serialize anObject standalone (registry + bytes) and materialize it back."

	| registry serializer bytes out inBytes inStream readRegistry rest mat |
	registry := SoilStandaloneObjectRegistry new.
	serializer := SoilSerializer on: SoilWriteStream new.
	serializer externalObjectRegistry: registry.
	bytes := serializer serialize: anObject.
	out := SoilWriteStream new.
	registry writeOn: out.
	out nextBytesPutAll: bytes.
	inBytes := out contents.

	inStream := SoilReadStream on: inBytes.
	readRegistry := SoilStandaloneObjectRegistry readFrom: inStream.
	rest := inStream upToEnd.
	mat := SoilMaterializer new.
	mat externalObjectRegistry: readRegistry.
	^mat materializeFromBytes: rest
]

{ #category : 'Not categorized' }
SoilSerializerSmokeTest class >> run [
	"Standalone serialize/materialize round-trips. Passing run ends 'ALL PASS'."

	| report ok r dict arr p1 p2 mp shared mArr |
	report := WriteStream on: String new.
	ok := true.

	ok := ok & (self check: 'nil' expected: nil actual: (self roundTrip: nil) on: report).
	ok := ok & (self check: 'true' expected: true actual: (self roundTrip: true) on: report).
	ok := ok & (self check: 'false' expected: false actual: (self roundTrip: false) on: report).
	ok := ok & (self check: 'smallint' expected: 42 actual: (self roundTrip: 42) on: report).
	ok := ok & (self check: 'negint' expected: -7 actual: (self roundTrip: -7) on: report).
	ok := ok & (self check: 'largeint' expected: 123456789012345678901234567890 actual: (self roundTrip: 123456789012345678901234567890) on: report).
	ok := ok & (self check: 'string' expected: 'hello' actual: (self roundTrip: 'hello') on: report).
	ok := ok & (self check: 'symbol' expected: #aSymbol actual: (self roundTrip: #aSymbol) on: report).
	ok := ok & (self check: 'character' expected: $Z actual: (self roundTrip: $Z) on: report).
	ok := ok & (self check: 'bytearray' expected: #[10 20 30 255] actual: (self roundTrip: #[10 20 30 255]) on: report).

	r := self roundTrip: 3.14159.
	ok := ok & (self check: 'float' expected: 3.14159 actual: r on: report).

	arr := self roundTrip: (Array with: 1 with: 'two' with: $3 with: nil).
	ok := ok & (self check: 'array contents' expected: (Array with: 1 with: 'two' with: $3 with: nil) actual: arr on: report).

	dict := Dictionary new.
	dict at: #one put: 1.
	dict at: #two put: 2.
	r := self roundTrip: dict.
	ok := ok & (self check: 'dict size' expected: 2 actual: r size on: report).
	ok := ok & (self check: 'dict at one' expected: 1 actual: (r at: #one) on: report).

	"--- generic object graph with a cycle ---"
	p1 := SoilTestPerson name: 'Alice' age: 30.
	p2 := SoilTestPerson name: 'Bob' age: 25.
	p1 friend: p2.
	p2 friend: p1.
	mp := self roundTrip: p1.
	ok := ok & (self check: 'person name' expected: 'Alice' actual: mp name on: report).
	ok := ok & (self check: 'person age' expected: 30 actual: mp age on: report).
	ok := ok & (self check: 'friend name' expected: 'Bob' actual: mp friend name on: report).
	ok := ok & (self check: 'cycle identity' expected: true actual: (mp friend friend == mp) on: report).

	"--- shared (non-cycle) reference preserved as identity ---"
	shared := SoilTestPerson name: 'Shared' age: 1.
	mArr := self roundTrip: (Array with: shared with: shared).
	ok := ok & (self check: 'shared identity' expected: true actual: ((mArr at: 1) == (mArr at: 2)) on: report).

	report nextPutAll: (ok ifTrue: ['ALL PASS'] ifFalse: ['*** FAILURES ABOVE ***']).
	^report contents
]
