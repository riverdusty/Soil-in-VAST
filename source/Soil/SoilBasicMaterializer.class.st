Class {
	#name : 'SoilBasicMaterializer',
	#superclass : 'SoilObjectCodec',
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilBasicMaterializer class >> materializeFromBytes: aByteArray [

	^(self on: (SoilReadStream on: aByteArray)) materialize
]

{ #category : 'Not categorized' }
SoilBasicMaterializer >> basicNextString [

	| length bytes |
	length := self nextLengthEncodedInteger.
	bytes := ByteArray new: length.
	stream readInto: bytes startingAt: 1 count: length.
	^self stringFromBytes: bytes
]

{ #category : 'Not categorized' }
SoilBasicMaterializer >> materialize [

	^self nextSoilObject
]

{ #category : 'Not categorized' }
SoilBasicMaterializer >> materializedObject: anObject [

	anObject soilMaterialized: self
]

{ #category : 'Not categorized' }
SoilBasicMaterializer >> nextByte [

	^stream next
]

{ #category : 'Not categorized' }
SoilBasicMaterializer >> nextByteArray: aClass [

	| size byteArray |
	size := self nextLengthEncodedInteger.
	byteArray := ByteArray new: size.
	stream readInto: byteArray startingAt: 1 count: size.
	^byteArray
]

{ #category : 'Not categorized' }
SoilBasicMaterializer >> nextCharacter [

	^Character value: self nextLengthEncodedInteger
]

{ #category : 'Not categorized' }
SoilBasicMaterializer >> nextFloat: aClass [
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
	^result
]

{ #category : 'Not categorized' }
SoilBasicMaterializer >> nextLargeNegativeInteger [

	^0 - self nextLengthEncodedInteger
]

{ #category : 'Not categorized' }
SoilBasicMaterializer >> nextLargePositiveInteger [

	^self nextLengthEncodedInteger
]

{ #category : 'Not categorized' }
SoilBasicMaterializer >> nextLengthEncodedInteger [

	^stream nextLengthEncodedInteger

]

{ #category : 'Not categorized' }
SoilBasicMaterializer >> nextString [

	^self basicNextString
]

{ #category : 'Not categorized' }
SoilBasicMaterializer >> nextSymbol [

	| length bytes |
	length := self nextLengthEncodedInteger.
	bytes := ByteArray new: length.
	stream readInto: bytes startingAt: 1 count: length.
	^(self stringFromBytes: bytes) asSymbol
]
