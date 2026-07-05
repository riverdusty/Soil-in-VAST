"=============================================================================
 Soil for the VAST Platform - Serializer / Materializer
 -----------------------------------------------------------------------------
 Ports Soil's object serializer onto VAST reflection (instVarAt:/allInstVarNames/
 basicNew) instead of Pharo's classLayout/Slot metaobject model.

 v1 supported types: nil, true, false, SmallInteger, Large +/- Integer, Float
 (stored as printString - the VAST DB format intentionally diverges from Pharo's
 binary format), Character, String, Symbol, ByteArray, Array, OrderedCollection,
 Dictionary, IdentityDictionary, Association, Class, and generic fixed-ivar
 objects - including shared references and cycles.

 Deferred: Fraction, ScaledDecimal, Date/Time/DateAndTime, UUID, WideString/
 WideSymbol, CompiledMethod/Block.

 Prerequisite: 00-Soil-Foundation.st (SoilUtf8Codec, SoilLockableStream).
 After filing in, evaluate:   SoilSerializerSmokeTest run    -> ends 'ALL PASS'.
 ============================================================================="!


"---------------------------- Class definitions -----------------------------"!

Object subclass: #SoilReadStream
    classInstanceVariableNames: ''
    instanceVariableNames: 'collection position '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilWriteStream
    classInstanceVariableNames: ''
    instanceVariableNames: 'collection position '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilObjectId
    classInstanceVariableNames: ''
    instanceVariableNames: 'segment index '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilObjectTable
    classInstanceVariableNames: ''
    instanceVariableNames: 'table '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilBehaviorDescription
    classInstanceVariableNames: ''
    instanceVariableNames: 'instVarNames behaviorIdentifier objectId classLayout version objectClass current '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilStandaloneObjectRegistry
    classInstanceVariableNames: ''
    instanceVariableNames: 'behaviorDescriptions '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilObjectCodec
    classInstanceVariableNames: ''
    instanceVariableNames: 'stream '
    classVariableNames: 'CharacterEncoder TypeCodeObject TypeCodeUndefined TypeCodeTrue TypeCodeFalse TypeCodePositiveInteger TypeCodeNegativeInteger TypeCodeFloat TypeCodeCharacter TypeCodeArray TypeCodeOrderedCollection TypeCodeByteArray TypeCodeSymbol TypeCodeString TypeCodeAssociation TypeCodeDictionary TypeCodeIdentityDictionary TypeCodeClass TypeCodeInternalReference TypeCodeExternalReference '
    poolDictionaries: ''!

SoilObjectCodec subclass: #SoilBasicSerializer
    classInstanceVariableNames: ''
    instanceVariableNames: ''
    classVariableNames: ''
    poolDictionaries: ''!

SoilBasicSerializer subclass: #SoilSerializer
    classInstanceVariableNames: ''
    instanceVariableNames: 'clusterRoot objectIdTable externalObjectRegistry soil '
    classVariableNames: ''
    poolDictionaries: ''!

SoilObjectCodec subclass: #SoilBasicMaterializer
    classInstanceVariableNames: ''
    instanceVariableNames: ''
    classVariableNames: ''
    poolDictionaries: ''!

SoilBasicMaterializer subclass: #SoilMaterializer
    classInstanceVariableNames: ''
    instanceVariableNames: 'objects externalObjectRegistry soil '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilTestPerson
    classInstanceVariableNames: ''
    instanceVariableNames: 'name age friend '
    classVariableNames: ''
    poolDictionaries: ''!

Object subclass: #SoilSerializerSmokeTest
    classInstanceVariableNames: ''
    instanceVariableNames: ''
    classVariableNames: ''
    poolDictionaries: ''!


"=============================== SoilReadStream =============================="!

!SoilReadStream class publicMethods !

on: aByteArray

	^self new setCollection: aByteArray! !

!SoilReadStream publicMethods !

atEnd

	^position >= collection size!

next
	"Answer the next byte (Integer) or nil at end."

	position >= collection size ifTrue: [^nil].
	position := position + 1.
	^collection at: position!

next: anInteger
	"Answer the next anInteger bytes as a ByteArray (possibly shorter at end)."

	| end res |
	end := (position + anInteger) min: collection size.
	res := collection copyFrom: position + 1 to: end.
	position := end.
	^res!

nextLengthEncodedInteger

	| value |
	value := self next.
	(value < 128) ifTrue: [^value].
	^(self nextLengthEncodedInteger bitShift: 7) bitOr: (value bitAnd: 127)!

peek

	position >= collection size ifTrue: [^nil].
	^collection at: position + 1!

position

	^position!

position: anInteger

	position := anInteger!

readInto: aCollection startingAt: startIndex count: count

	| chunk |
	chunk := self next: count.
	aCollection replaceFrom: startIndex to: startIndex + chunk size - 1 with: chunk startingAt: 1.
	^aCollection!

setCollection: aByteArray

	collection := aByteArray.
	position := 0!

upToEnd

	| res |
	res := collection copyFrom: position + 1 to: collection size.
	position := collection size.
	^res! !


"=============================== SoilWriteStream ============================="!

!SoilWriteStream class publicMethods !

new

	^super new setCollection: (ByteArray new: 64)!

on: aByteArray

	^super new setCollection: aByteArray! !

!SoilWriteStream publicMethods !

contents

	^collection copyFrom: 1 to: position!

flush
	"in-memory: nothing to do"

	^self!

nextBytesPutAll: aCollection
	"Append all bytes of aCollection. Accepts ByteArray (fast path) or
	 String/Symbol (each Character contributes its code as a byte)."

	| sz |
	sz := aCollection size.
	(aCollection class == ByteArray)
		ifTrue: [
			[position + sz > collection size] whileTrue: [self grow].
			collection replaceFrom: position + 1 to: position + sz with: aCollection startingAt: 1.
			position := position + sz]
		ifFalse: [1 to: sz do: [:i | self nextPut: (aCollection at: i) asInteger]].
	^aCollection!

nextPut: aByte

	position >= collection size ifTrue: [self grow].
	position := position + 1.
	collection at: position put: aByte.
	^aByte!

nextPutAll: aCollection

	^self nextBytesPutAll: aCollection!

nextPutLengthEncodedInteger: anInteger

	anInteger < 128 ifTrue: [^self nextPut: anInteger].
	self nextPut: ((anInteger bitAnd: 127) bitOr: 128).
	self nextPutLengthEncodedInteger: (anInteger bitShift: -7)!

position

	^position!

setCollection: aByteArray

	collection := aByteArray.
	position := 0!

size

	^position! !

!SoilWriteStream privateMethods !

grow

	| bigger |
	bigger := ByteArray new: (collection size * 2 max: 64).
	bigger replaceFrom: 1 to: collection size with: collection startingAt: 1.
	collection := bigger! !


"================================ SoilObjectId =============================="!

!SoilObjectId class publicMethods !

segment: aSegment index: anIndex

	^self new setSegment: aSegment index: anIndex! !

!SoilObjectId publicMethods !

= anObject

	(anObject isKindOf: SoilObjectId) ifFalse: [^false].
	^segment = anObject segment and: [index = anObject index]!

hash

	^segment hash bitXor: index hash!

index

	^index!

printOn: aStream

	aStream nextPutAll: 'ObjectId('; print: segment; nextPutAll: ':'; print: index; nextPutAll: ')'!

segment

	^segment!

setSegment: aSegment index: anIndex

	segment := aSegment.
	index := anIndex! !


"=============================== SoilObjectTable ============================="!

!SoilObjectTable class publicMethods !

new
	"VAST does not auto-send #initialize from #new."

	^super new initialize! !

!SoilObjectTable publicMethods !

add: anObject

	^table at: anObject ifAbsentPut: [table size + 1]!

identityIndexOf: anObject

	^table at: anObject ifAbsent: [0]!

initialize

	table := IdentityDictionary new!

isEmpty

	^table isEmpty!

size

	^table size! !


"=========================== SoilBehaviorDescription ========================"!

!SoilBehaviorDescription class publicMethods !

for: aClass

	^self new initializeFromBehavior: aClass!

meta
	"The self-describing behavior description (meta object id 0:2). Referenced
	 by cluster-local behavior index 0."

	^(self for: self)
		objectId: (SoilObjectId segment: 0 index: 2);
		yourself! !

!SoilBehaviorDescription publicMethods !

basicNew

	^self objectClass basicNew!

behaviorIdentifier

	^behaviorIdentifier!

beFirstVersion

	version := 1!

initializeFromBehavior: aClass

	behaviorIdentifier := aClass soilBehaviorIdentifier.
	instVarNames := aClass soilPersistentInstVars.
	classLayout := aClass soilClassLayoutToken.
	version := 1.
	current := true.
	objectClass := aClass!

instVarNames

	^instVarNames!

newObjectWith: aMaterializer
	"Create an instance and fill its named instance variables from the stream,
	 matching stored ivar names to the current class's slots by name."

	| object names |
	object := self objectClass basicNew.
	aMaterializer registerObject: object.
	names := self objectClass allInstVarNames.
	instVarNames do: [:ivarName | | value idx |
		value := aMaterializer nextSoilObject.
		idx := names indexOf: ivarName.
		idx > 0 ifTrue: [object instVarAt: idx put: value]].
	^object!

objectClass

	^objectClass ifNil: [objectClass := Smalltalk at: behaviorIdentifier asSymbol]!

objectId

	^objectId!

objectId: aSoilObjectId

	objectId := aSoilObjectId!

printOn: aStream

	aStream nextPutAll: 'behavior: '; nextPutAll: behaviorIdentifier asString!

version

	^version!

version: anInteger

	version := anInteger! !


"======================== SoilStandaloneObjectRegistry ======================"!

!SoilStandaloneObjectRegistry class publicMethods !

new
	"VAST does not auto-send #initialize from #new."

	^super new initialize!

readFrom: aStream

	^self new readFrom: aStream! !

!SoilStandaloneObjectRegistry publicMethods !

behaviorDescriptionAt: anInteger

	^behaviorDescriptions at: anInteger!

behaviorDescriptionWithObjectId: aSoilObjectId andVersion: aVersion

	^behaviorDescriptions at: aSoilObjectId index!

indexOfBehaviorDescription: aBehavior

	| index |
	index := 0.
	1 to: behaviorDescriptions size do: [:i |
		(((behaviorDescriptions at: i) behaviorIdentifier) = aBehavior soilBehaviorIdentifier)
			ifTrue: [index := i]].
	index > 0 ifTrue: [^index].
	index := behaviorDescriptions size + 1.
	behaviorDescriptions add: ((SoilBehaviorDescription for: aBehavior)
		objectId: (SoilObjectId segment: 0 index: index);
		yourself).
	^index!

indexOfExternalReference: anObject

	^0!

initialize

	behaviorDescriptions := OrderedCollection new!

readFrom: aStream

	| size |
	size := aStream nextLengthEncodedInteger.
	behaviorDescriptions := OrderedCollection new.
	1 to: size do: [:idx | | nameLen nameBytes className |
		nameLen := aStream nextLengthEncodedInteger.
		nameBytes := ByteArray new: nameLen.
		aStream readInto: nameBytes startingAt: 1 count: nameLen.
		className := (self stringFromBytes: nameBytes) asSymbol.
		behaviorDescriptions add: ((SoilBehaviorDescription for: (Smalltalk at: className))
			objectId: (SoilObjectId segment: 0 index: idx);
			yourself)]!

writeOn: aStream

	aStream nextPutLengthEncodedInteger: behaviorDescriptions size.
	behaviorDescriptions do: [:behaviorDescription | | id |
		id := behaviorDescription behaviorIdentifier.
		aStream nextPutLengthEncodedInteger: id size.
		aStream nextBytesPutAll: id]! !

!SoilStandaloneObjectRegistry privateMethods !

stringFromBytes: aByteArray

	| s |
	s := String new: aByteArray size.
	1 to: aByteArray size do: [:i | s at: i put: (Character value: (aByteArray at: i))].
	^s! !


"=============================== SoilObjectCodec ============================="!

!SoilObjectCodec class publicMethods !

decodeBytes: aByteArray

	^CharacterEncoder decodeBytes: aByteArray!

encodeString: aString

	^CharacterEncoder encodeString: aString!

initializeAfterLoad
	"Initialize the shared type codes and character encoder."

	CharacterEncoder := SoilUtf8Codec.
	TypeCodeObject := 1.
	TypeCodeUndefined := 2.
	TypeCodeTrue := 3.
	TypeCodeFalse := 4.
	TypeCodePositiveInteger := 5.
	TypeCodeNegativeInteger := 6.
	TypeCodeFloat := 7.
	TypeCodeCharacter := 10.
	TypeCodeArray := 17.
	TypeCodeOrderedCollection := 18.
	TypeCodeByteArray := 19.
	TypeCodeSymbol := 20.
	TypeCodeString := 21.
	TypeCodeAssociation := 24.
	TypeCodeDictionary := 25.
	TypeCodeIdentityDictionary := 26.
	TypeCodeClass := 49.
	TypeCodeInternalReference := 65.
	TypeCodeExternalReference := 66!

on: aStream

	^self new stream: aStream! !

!SoilObjectCodec publicMethods !

stream

	^stream!

stream: aStream

	stream := aStream! !

!SoilObjectCodec privateMethods !

stringFromBytes: aByteArray
	"Robust ByteArray -> String (Latin-1) without relying on a coercing primitive."

	| s |
	s := String new: aByteArray size.
	1 to: aByteArray size do: [:i | s at: i put: (Character value: (aByteArray at: i))].
	^s! !


"============================== SoilBasicSerializer =========================="!

!SoilBasicSerializer publicMethods !

basicNextPutString: aString

	self nextPutLengthEncodedInteger: aString size.
	self nextPutBytesFrom: aString!

nextPutByte: anInteger

	stream nextPut: anInteger!

nextPutByteArray: aByteArray

	self nextPutByte: TypeCodeByteArray.
	self nextPutLengthEncodedInteger: aByteArray size.
	self nextPutBytesFrom: aByteArray!

nextPutBytesFrom: aCollection

	stream nextBytesPutAll: aCollection!

nextPutCharacter: aCharacter

	self nextPutByte: TypeCodeCharacter.
	self nextPutLengthEncodedInteger: aCharacter asInteger!

nextPutFalse: aBoolean

	self nextPutByte: TypeCodeFalse!

nextPutFloat: aFloat
	"VAST DB format: store the Float exactly as sign + integer mantissa +
	 power-of-two exponent (avoids any decimal string parsing). A finite
	 float equals  (+/-) mantissa * 2 raisedTo: exponent  with mantissa an
	 integer, so reconstruction is bit-exact."

	| f sign exp mantissa |
	self nextPutByte: TypeCodeFloat.
	aFloat = 0.0 ifTrue: [
		self nextPutByte: 0; nextPutLengthEncodedInteger: 0; nextPutByte: 0; nextPutLengthEncodedInteger: 0.
		^self].
	sign := aFloat < 0 ifTrue: [1] ifFalse: [0].
	f := aFloat abs.
	"normalize f into [1, 2) by exact power-of-two scaling (no timesTwoPower:)"
	exp := 0.
	[f >= 2.0] whileTrue: [f := f / 2.0. exp := exp + 1].
	[f < 1.0] whileTrue: [f := f * 2.0. exp := exp - 1].
	"extract the 53 significand bits; each step is exact"
	mantissa := 0.
	53 timesRepeat: [
		mantissa := mantissa * 2.
		f >= 1.0 ifTrue: [mantissa := mantissa + 1. f := f - 1.0].
		f := f * 2.0].
	exp := exp - 52.
	self nextPutByte: sign.
	self nextPutLengthEncodedInteger: mantissa.
	self nextPutByte: (exp < 0 ifTrue: [1] ifFalse: [0]).
	self nextPutLengthEncodedInteger: exp abs!

nextPutInteger: anInteger

	(anInteger < 0)
		ifTrue: [self nextPutLargeNegativeInteger: anInteger]
		ifFalse: [self nextPutLargePositiveInteger: anInteger]!

nextPutLargeNegativeInteger: anInteger

	self nextPutByte: TypeCodeNegativeInteger.
	self nextPutLengthEncodedInteger: 0 - anInteger!

nextPutLargePositiveInteger: anInteger

	self nextPutByte: TypeCodePositiveInteger.
	self nextPutLengthEncodedInteger: anInteger!

nextPutLengthEncodedInteger: anInteger

	stream nextPutLengthEncodedInteger: anInteger!

nextPutNil: anUndefinedObject

	self nextPutByte: TypeCodeUndefined!

nextPutString: aString

	self nextPutByte: TypeCodeString.
	self basicNextPutString: aString!

nextPutSymbol: aSymbol

	self nextPutByte: TypeCodeSymbol.
	self nextPutLengthEncodedInteger: aSymbol size.
	self nextPutBytesFrom: aSymbol!

nextPutTrue: aBoolean

	self nextPutByte: TypeCodeTrue!

serialize: anObject

	anObject soilBasicSerialize: self.
	^stream contents! !


"================================ SoilSerializer ============================="!

!SoilSerializer class publicMethods !

new
	"VAST does not auto-send #initialize from #new."

	^super new initialize!

serializeToBytes: anObject

	^(self on: SoilWriteStream new) serialize: anObject! !

!SoilSerializer publicMethods !

externalObjectRegistry: anObject

	externalObjectRegistry := anObject!

initialize

	objectIdTable := SoilObjectTable new!

nextPutArray: anArray

	self nextPutByte: TypeCodeArray.
	self nextPutLengthEncodedInteger: anArray size.
	1 to: anArray size do: [:i | (anArray at: i) theNonSoilProxy soilSerialize: self]!

nextPutAssociation: anAssociation

	self nextPutByte: TypeCodeAssociation.
	anAssociation key theNonSoilProxy soilSerialize: self.
	anAssociation value theNonSoilProxy soilSerialize: self!

nextPutClass: aClass

	self nextPutByte: TypeCodeClass.
	self basicNextPutString: aClass soilBehaviorIdentifier asString!

nextPutDictionary: aDictionary

	self nextPutByte: TypeCodeDictionary.
	self nextPutLengthEncodedInteger: aDictionary size.
	aDictionary keysAndValuesDo: [:key :value |
		key theNonSoilProxy soilSerialize: self.
		value theNonSoilProxy soilSerialize: self]!

nextPutIdentityDictionary: aDictionary

	self nextPutByte: TypeCodeIdentityDictionary.
	self nextPutLengthEncodedInteger: aDictionary size.
	aDictionary keysAndValuesDo: [:key :value |
		key theNonSoilProxy soilSerialize: self.
		value theNonSoilProxy soilSerialize: self]!

nextPutOrderedCollection: aCollection

	self nextPutByte: TypeCodeOrderedCollection.
	self nextPutLengthEncodedInteger: aCollection size.
	aCollection do: [:each | each theNonSoilProxy soilSerialize: self]!

nextPutExternalReference: anInteger

	self nextPutByte: TypeCodeExternalReference.
	self nextPutLengthEncodedInteger: anInteger!

nextPutInternalReference: anInteger

	self nextPutByte: TypeCodeInternalReference.
	self nextPutLengthEncodedInteger: anInteger!

nextPutObjectType

	self nextPutByte: TypeCodeObject!

registerObject: anObject ifAbsent: aBlock

	| index |
	objectIdTable isEmpty ifTrue: [
		objectIdTable add: anObject.
		^aBlock value].
	index := objectIdTable identityIndexOf: anObject.
	(index > 0) ifTrue: [
		self nextPutInternalReference: index.
		^self].
	objectIdTable add: anObject.
	^aBlock value!

serialize: anObject

	| objectToSerialize |
	objectToSerialize := anObject soilSerializationReplacement.
	clusterRoot := objectToSerialize.
	clusterRoot soilSerialize: self.
	^stream contents!

serializeBehaviorDescriptionFor: anObject

	| index |
	index := externalObjectRegistry indexOfBehaviorDescription: anObject class.
	self nextPutObjectType.
	self nextPutLengthEncodedInteger: index.
	^externalObjectRegistry behaviorDescriptionAt: index!

soil

	^soil!

soil: anObject

	soil := anObject! !


"============================= SoilBasicMaterializer ========================="!

!SoilBasicMaterializer class publicMethods !

materializeFromBytes: aByteArray

	^(self on: (SoilReadStream on: aByteArray)) materialize! !

!SoilBasicMaterializer publicMethods !

basicNextString

	| length bytes |
	length := self nextLengthEncodedInteger.
	bytes := ByteArray new: length.
	stream readInto: bytes startingAt: 1 count: length.
	^self stringFromBytes: bytes!

materialize

	^self nextSoilObject!

materializedObject: anObject

	anObject soilMaterialized: self!

nextByte

	^stream next!

nextByteArray: aClass

	| size byteArray |
	size := self nextLengthEncodedInteger.
	byteArray := ByteArray new: size.
	stream readInto: byteArray startingAt: 1 count: size.
	^byteArray!

nextCharacter

	^Character value: self nextLengthEncodedInteger!

nextFloat: aClass
	"Reconstruct a Float from sign + integer mantissa + power-of-two exponent."

	| sign mantissa expSign exp result |
	sign := self nextByte.
	mantissa := self nextLengthEncodedInteger.
	expSign := self nextByte.
	exp := self nextLengthEncodedInteger.
	mantissa = 0 ifTrue: [^0.0].
	expSign = 1 ifTrue: [exp := 0 - exp].
	"reconstruct by exact power-of-two scaling (no timesTwoPower:)"
	result := mantissa asFloat.
	exp >= 0
		ifTrue: [exp timesRepeat: [result := result * 2.0]]
		ifFalse: [exp negated timesRepeat: [result := result / 2.0]].
	sign = 1 ifTrue: [result := result negated].
	^result!

nextLargeNegativeInteger

	^0 - self nextLengthEncodedInteger!

nextLargePositiveInteger

	^self nextLengthEncodedInteger!

nextLengthEncodedInteger

	^stream nextLengthEncodedInteger!

nextString

	^self basicNextString!

nextSymbol

	| length bytes |
	length := self nextLengthEncodedInteger.
	bytes := ByteArray new: length.
	stream readInto: bytes startingAt: 1 count: length.
	^(self stringFromBytes: bytes) asSymbol! !


"=============================== SoilMaterializer ============================"!

!SoilMaterializer class publicMethods !

new
	"VAST does not auto-send #initialize from #new."

	^super new initialize! !

!SoilMaterializer publicMethods !

externalObjectRegistry: anObject

	externalObjectRegistry := anObject!

soil

	^soil!

soil: anObject

	soil := anObject!

initialize

	objects := OrderedCollection new!

materializeFromBytes: aByteArray

	stream := SoilReadStream on: aByteArray.
	^self materialize!

newObject

	^self nextBehaviorDescription newObjectWith: self!

nextArray: aClass

	| array size |
	size := self nextLengthEncodedInteger.
	array := aClass new: size.
	self registerObject: array.
	1 to: size do: [:i | array at: i put: self nextSoilObject].
	^array!

nextAssociation: aClass

	| association |
	association := aClass key: nil value: nil.
	self registerObject: association.
	association key: self nextSoilObject.
	association value: self nextSoilObject.
	^association!

nextBehaviorDescription
	"Two-step: read the cluster-local list index, get the (versioned) behavior
	 reference, then resolve it to a real description via the external registry
	 (the standalone registry or the persistent cluster record + transaction)."

	| behaviorIndex desc |
	behaviorIndex := self nextLengthEncodedInteger.
	behaviorIndex = 0 ifTrue: [^SoilBehaviorDescription meta].
	desc := externalObjectRegistry behaviorDescriptionAt: behaviorIndex.
	^externalObjectRegistry behaviorDescriptionWithObjectId: desc objectId andVersion: desc version!

nextClass

	^Smalltalk at: self basicNextString asSymbol ifAbsent: [nil]!

nextDictionary: aClass

	| size dict |
	size := self nextLengthEncodedInteger.
	dict := aClass new: (size max: 1).
	self registerObject: dict.
	size timesRepeat: [ | key |
		key := self nextSoilObject.
		dict at: key put: self nextSoilObject].
	^dict!

nextFloat: aClass

	| float |
	float := super nextFloat: aClass.
	self registerObject: float.
	^float!

nextInternalReference

	^objects at: self nextLengthEncodedInteger!

nextLargeNegativeInteger

	| integer |
	integer := super nextLargeNegativeInteger.
	integer soilIsImmediate ifFalse: [self registerObject: integer].
	^integer!

nextLargePositiveInteger

	| integer |
	integer := super nextLargePositiveInteger.
	integer soilIsImmediate ifFalse: [self registerObject: integer].
	^integer!

nextOrderedCollection: aClass

	| size collection |
	size := self nextLengthEncodedInteger.
	collection := aClass new: (size max: 1).
	self registerObject: collection.
	size timesRepeat: [collection addLast: self nextSoilObject].
	^collection!

nextSoilObject

	| byte object |
	byte := self nextByte.
	object := self materializeType: byte.
	self materializedObject: object.
	^object soilMaterializationReplacement!

nextString

	^self registerObject: super nextString!

registerObject: anObject

	objects add: anObject.
	^anObject! !

!SoilMaterializer privateMethods !

materializeType: byte

	byte = TypeCodeObject ifTrue: [^self newObject].
	byte = TypeCodeUndefined ifTrue: [^nil].
	byte = TypeCodeTrue ifTrue: [^true].
	byte = TypeCodeFalse ifTrue: [^false].
	byte = TypeCodePositiveInteger ifTrue: [^self nextLargePositiveInteger].
	byte = TypeCodeNegativeInteger ifTrue: [^self nextLargeNegativeInteger].
	byte = TypeCodeFloat ifTrue: [^self nextFloat: Float].
	byte = TypeCodeCharacter ifTrue: [^self nextCharacter].
	byte = TypeCodeArray ifTrue: [^self nextArray: Array].
	byte = TypeCodeOrderedCollection ifTrue: [^self nextOrderedCollection: OrderedCollection].
	byte = TypeCodeByteArray ifTrue: [^self registerObject: (self nextByteArray: ByteArray)].
	byte = TypeCodeString ifTrue: [^self nextString].
	byte = TypeCodeSymbol ifTrue: [^self nextSymbol].
	byte = TypeCodeAssociation ifTrue: [^self nextAssociation: Association].
	byte = TypeCodeDictionary ifTrue: [^self nextDictionary: Dictionary].
	byte = TypeCodeIdentityDictionary ifTrue: [^self nextDictionary: IdentityDictionary].
	byte = TypeCodeInternalReference ifTrue: [^self nextInternalReference].
	byte = TypeCodeClass ifTrue: [^self nextClass].
	^self error: 'Soil: unsupported type code ', byte printString! !


"============== Base-class extensions: Behavior / Object reflection =========="!

!Behavior publicMethods !

soilBehaviorIdentifier

	^self name asString!

soilClassLayoutToken
	"A coarse layout token used to detect incompatible shape changes."

	self isBytes ifTrue: [^#bytes].
	self isVariable ifTrue: [^#variable].
	^#fixed!

soilPersistentInstVars
	"Names of all instance variables of the hierarchy, in instVarAt: order."

	^self allInstVarNames!

soilTransientInstVars

	^Array new: 0! !

!Object publicMethods !

soilBasicSerialize: serializer
	"Generic fixed-ivar object: write a behavior-description reference, then
	 each named instance variable in instVarAt: order."

	| names |
	serializer serializeBehaviorDescriptionFor: self.
	names := self class allInstVarNames.
	1 to: names size do: [:i | (self instVarAt: i) theNonSoilProxy soilSerialize: serializer]!

soilIsImmediate

	^false!

soilMaterializationReplacement

	^self!

soilMaterialized: materializer

	^self!

soilSerialize: serializer

	| object |
	object := self soilSerializationReplacement.
	serializer registerObject: object ifAbsent: [object soilBasicSerialize: serializer]!

soilSerializationReplacement

	^self!

theNonSoilProxy

	^self! !


"==================== Base-class extensions: simple types ===================="!

!UndefinedObject publicMethods !

soilBasicSerialize: serializer

	serializer nextPutNil: self!

soilSerialize: serializer

	self soilBasicSerialize: serializer! !

!True publicMethods !

soilBasicSerialize: serializer

	serializer nextPutTrue: self!

soilSerialize: serializer

	self soilBasicSerialize: serializer! !

!False publicMethods !

soilBasicSerialize: serializer

	serializer nextPutFalse: self!

soilSerialize: serializer

	self soilBasicSerialize: serializer! !

!Integer publicMethods !

soilBasicSerialize: serializer

	serializer nextPutInteger: self!

soilSerialize: serializer

	self soilIsImmediate ifTrue: [^self soilBasicSerialize: serializer].
	serializer registerObject: self ifAbsent: [self soilBasicSerialize: serializer]! !

!SmallInteger publicMethods !

soilIsImmediate

	^true! !

!Float publicMethods !

soilBasicSerialize: serializer

	serializer nextPutFloat: self!

soilSerialize: serializer

	serializer registerObject: self ifAbsent: [self soilBasicSerialize: serializer]! !

!Character publicMethods !

soilBasicSerialize: serializer

	serializer nextPutCharacter: self!

soilIsImmediate

	^true!

soilSerialize: serializer

	self soilBasicSerialize: serializer! !

!String publicMethods !

soilBasicSerialize: serializer

	serializer nextPutString: self! !

!Symbol publicMethods !

soilBasicSerialize: serializer

	serializer nextPutSymbol: self!

soilSerialize: serializer

	self soilBasicSerialize: serializer! !

!ByteArray publicMethods !

soilBasicSerialize: serializer

	serializer nextPutByteArray: self! !

!Array publicMethods !

soilBasicSerialize: serializer

	self class == Array ifFalse: [^super soilBasicSerialize: serializer].
	serializer nextPutArray: self! !

!OrderedCollection publicMethods !

soilBasicSerialize: serializer

	self class == OrderedCollection ifFalse: [^super soilBasicSerialize: serializer].
	serializer nextPutOrderedCollection: self! !

!Dictionary publicMethods !

soilBasicSerialize: serializer

	self class == Dictionary ifFalse: [^super soilBasicSerialize: serializer].
	serializer nextPutDictionary: self! !

!IdentityDictionary publicMethods !

soilBasicSerialize: serializer

	self class == IdentityDictionary ifFalse: [^super soilBasicSerialize: serializer].
	serializer nextPutIdentityDictionary: self! !

!Association publicMethods !

soilBasicSerialize: serializer

	self class == Association ifFalse: [^super soilBasicSerialize: serializer].
	serializer nextPutAssociation: self! !

!Class publicMethods !

soilBasicSerialize: serializer

	serializer nextPutClass: self!

soilSerialize: serializer

	self soilBasicSerialize: serializer! !


"=============== SoilLockableStream: add nextBytesPutAll: alias ==============="!

!SoilLockableStream publicMethods !

nextBytesPutAll: aCollection

	^self nextPutAll: aCollection! !


"================================ SoilTestPerson ============================="!

!SoilTestPerson class publicMethods !

name: aName age: anAge

	^self new setName: aName age: anAge! !

!SoilTestPerson publicMethods !

age

	^age!

friend

	^friend!

friend: aPerson

	friend := aPerson!

name

	^name!

setName: aName age: anAge

	name := aName.
	age := anAge! !


"============================ SoilSerializerSmokeTest ========================"!

!SoilSerializerSmokeTest class publicMethods !

roundTrip: anObject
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
	^mat materializeFromBytes: rest!

run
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
	^report contents! !

!SoilSerializerSmokeTest class privateMethods !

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


SoilObjectCodec initializeAfterLoad!
