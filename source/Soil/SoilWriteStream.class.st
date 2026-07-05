Class {
	#name : 'SoilWriteStream',
	#superclass : 'Object',
	#instVars : [
		'collection',
		'position'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilWriteStream class >> new [

	^super new setCollection: (ByteArray new: 64)
]

{ #category : 'Not categorized' }
SoilWriteStream class >> on: aByteArray [

	^super new setCollection: aByteArray
]

{ #category : 'Not categorized' }
SoilWriteStream >> contents [

	^collection copyFrom: 1 to: position
]

{ #category : 'Not categorized' }
SoilWriteStream >> flush [
	"in-memory: nothing to do"

	^self
]

{ #category : 'Not categorized' }
SoilWriteStream >> grow [

	| bigger |
	bigger := ByteArray new: (collection size * 2 max: 64).
	bigger replaceFrom: 1 to: collection size with: collection startingAt: 1.
	collection := bigger
]

{ #category : 'Not categorized' }
SoilWriteStream >> nextBytesPutAll: aCollection [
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
	^aCollection
]

{ #category : 'Not categorized' }
SoilWriteStream >> nextPut: aByte [

	position >= collection size ifTrue: [self grow].
	position := position + 1.
	collection at: position put: aByte.
	^aByte
]

{ #category : 'Not categorized' }
SoilWriteStream >> nextPutAll: aCollection [

	^self nextBytesPutAll: aCollection
]

{ #category : 'Not categorized' }
SoilWriteStream >> nextPutLengthEncodedInteger: anInteger [

	anInteger < 128 ifTrue: [^self nextPut: anInteger].
	self nextPut: ((anInteger bitAnd: 127) bitOr: 128).
	self nextPutLengthEncodedInteger: (anInteger bitShift: -7)
]

{ #category : 'Not categorized' }
SoilWriteStream >> position [

	^position
]

{ #category : 'Not categorized' }
SoilWriteStream >> setCollection: aByteArray [

	collection := aByteArray.
	position := 0
]

{ #category : 'Not categorized' }
SoilWriteStream >> size [

	^position
]
