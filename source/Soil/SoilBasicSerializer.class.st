Class {
	#name : 'SoilBasicSerializer',
	#superclass : 'SoilObjectCodec',
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilBasicSerializer >> basicNextPutString: aString [

	self nextPutLengthEncodedInteger: aString size.
	self nextPutBytesFrom: aString
]

{ #category : 'Not categorized' }
SoilBasicSerializer >> nextPutByte: anInteger [

	stream nextPut: anInteger
]

{ #category : 'Not categorized' }
SoilBasicSerializer >> nextPutByteArray: aByteArray [

	self nextPutByte: TypeCodeByteArray.
	self nextPutLengthEncodedInteger: aByteArray size.
	self nextPutBytesFrom: aByteArray
]

{ #category : 'Not categorized' }
SoilBasicSerializer >> nextPutBytesFrom: aCollection [

	stream nextBytesPutAll: aCollection
]

{ #category : 'Not categorized' }
SoilBasicSerializer >> nextPutCharacter: aCharacter [

	self nextPutByte: TypeCodeCharacter.
	self nextPutLengthEncodedInteger: aCharacter asInteger
]

{ #category : 'Not categorized' }
SoilBasicSerializer >> nextPutFalse: aBoolean [

	self nextPutByte: TypeCodeFalse
]

{ #category : 'Not categorized' }
SoilBasicSerializer >> nextPutFloat: aFloat [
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
	self nextPutLengthEncodedInteger: exp abs
]

{ #category : 'Not categorized' }
SoilBasicSerializer >> nextPutInteger: anInteger [

	(anInteger < 0)
		ifTrue: [self nextPutLargeNegativeInteger: anInteger]
		ifFalse: [self nextPutLargePositiveInteger: anInteger]
]

{ #category : 'Not categorized' }
SoilBasicSerializer >> nextPutLargeNegativeInteger: anInteger [

	self nextPutByte: TypeCodeNegativeInteger.
	self nextPutLengthEncodedInteger: 0 - anInteger
]

{ #category : 'Not categorized' }
SoilBasicSerializer >> nextPutLargePositiveInteger: anInteger [

	self nextPutByte: TypeCodePositiveInteger.
	self nextPutLengthEncodedInteger: anInteger
]

{ #category : 'Not categorized' }
SoilBasicSerializer >> nextPutLengthEncodedInteger: anInteger [

	stream nextPutLengthEncodedInteger: anInteger
]

{ #category : 'Not categorized' }
SoilBasicSerializer >> nextPutNil: anUndefinedObject [

	self nextPutByte: TypeCodeUndefined
]

{ #category : 'Not categorized' }
SoilBasicSerializer >> nextPutString: aString [

	self nextPutByte: TypeCodeString.
	self basicNextPutString: aString
]

{ #category : 'Not categorized' }
SoilBasicSerializer >> nextPutSymbol: aSymbol [

	self nextPutByte: TypeCodeSymbol.
	self nextPutLengthEncodedInteger: aSymbol size.
	self nextPutBytesFrom: aSymbol
]

{ #category : 'Not categorized' }
SoilBasicSerializer >> nextPutTrue: aBoolean [

	self nextPutByte: TypeCodeTrue
]

{ #category : 'Not categorized' }
SoilBasicSerializer >> serialize: anObject [

	anObject soilBasicSerialize: self.
	^stream contents
]
