Class {
	#name : 'SoilReadStream',
	#superclass : 'Object',
	#instVars : [
		'collection',
		'position'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilReadStream class >> on: aByteArray [

	^self new setCollection: aByteArray
]

{ #category : 'Not categorized' }
SoilReadStream >> atEnd [

	^position >= collection size
]

{ #category : 'Not categorized' }
SoilReadStream >> next [
	"Answer the next byte (Integer) or nil at end."

	position >= collection size ifTrue: [^nil].
	position := position + 1.
	^collection at: position
]

{ #category : 'Not categorized' }
SoilReadStream >> next: anInteger [
	"Answer the next anInteger bytes as a ByteArray (possibly shorter at end)."

	| end res |
	end := (position + anInteger) min: collection size.
	res := collection copyFrom: position + 1 to: end.
	position := end.
	^res
]

{ #category : 'Not categorized' }
SoilReadStream >> nextLengthEncodedInteger [

	| value |
	value := self next.
	(value < 128) ifTrue: [^value].
	^(self nextLengthEncodedInteger bitShift: 7) bitOr: (value bitAnd: 127)
]

{ #category : 'Not categorized' }
SoilReadStream >> peek [

	position >= collection size ifTrue: [^nil].
	^collection at: position + 1
]

{ #category : 'Not categorized' }
SoilReadStream >> position [

	^position
]

{ #category : 'Not categorized' }
SoilReadStream >> position: anInteger [

	position := anInteger
]

{ #category : 'Not categorized' }
SoilReadStream >> readInto: aCollection startingAt: startIndex count: count [

	| chunk |
	chunk := self next: count.
	aCollection replaceFrom: startIndex to: startIndex + chunk size - 1 with: chunk startingAt: 1.
	^aCollection
]

{ #category : 'Not categorized' }
SoilReadStream >> setCollection: aByteArray [

	collection := aByteArray.
	position := 0
]

{ #category : 'Not categorized' }
SoilReadStream >> upToEnd [

	| res |
	res := collection copyFrom: position + 1 to: collection size.
	position := collection size.
	^res
]
