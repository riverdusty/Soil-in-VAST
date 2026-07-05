Class {
	#name : 'SoilObjectCodec',
	#superclass : 'Object',
	#instVars : [
		'stream'
	],
	#classVars : [
		'TypeCodeSymbol',
		'TypeCodeObject',
		'TypeCodeOrderedCollection',
		'TypeCodeAssociation',
		'TypeCodeDictionary',
		'TypeCodeFloat',
		'TypeCodeString',
		'TypeCodeTrue',
		'TypeCodeCharacter',
		'TypeCodeArray',
		'TypeCodeIdentityDictionary',
		'CharacterEncoder',
		'TypeCodeNegativeInteger',
		'TypeCodeInternalReference',
		'TypeCodeFalse',
		'TypeCodePositiveInteger',
		'TypeCodeExternalReference',
		'TypeCodeUndefined',
		'TypeCodeClass',
		'TypeCodeByteArray'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilObjectCodec class >> decodeBytes: aByteArray [

	^CharacterEncoder decodeBytes: aByteArray
]

{ #category : 'Not categorized' }
SoilObjectCodec class >> encodeString: aString [

	^CharacterEncoder encodeString: aString
]

{ #category : 'Not categorized' }
SoilObjectCodec class >> initializeAfterLoad [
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
	TypeCodeExternalReference := 66
]

{ #category : 'Not categorized' }
SoilObjectCodec class >> on: aStream [

	^self new stream: aStream
]

{ #category : 'Not categorized' }
SoilObjectCodec >> stream [

	^stream
]

{ #category : 'Not categorized' }
SoilObjectCodec >> stream: aStream [

	stream := aStream
]

{ #category : 'Not categorized' }
SoilObjectCodec >> stringFromBytes: aByteArray [
	"Robust ByteArray -> String (Latin-1) without relying on a coercing primitive."

	| s |
	s := String new: aByteArray size.
	1 to: aByteArray size do: [:i | s at: i put: (Character value: (aByteArray at: i))].
	^s
]
