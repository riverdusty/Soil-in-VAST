Class {
	#name : 'SoilUtf8Codec',
	#superclass : 'Object',
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilUtf8Codec class >> decodeBytes: aByteArray [
	"Decode a UTF-8 ByteArray into a String of Characters.
	 NOTE: code points > 255 require VAST wide-character support; only used
	 for wide strings, which the v1 core object store does not exercise."

	| rs ws b cp |
	rs := ReadStream on: aByteArray.
	ws := WriteStream on: (String new: aByteArray size).
	[rs atEnd] whileFalse: [
		b := rs next.
		b < 128
			ifTrue: [cp := b]
			ifFalse: [
				(b bitAnd: 224) = 192
					ifTrue: [cp := ((b bitAnd: 31) bitShift: 6) bitOr: (rs next bitAnd: 63)]
					ifFalse: [
						(b bitAnd: 240) = 224
							ifTrue: [
								cp := (b bitAnd: 15) bitShift: 12.
								cp := cp bitOr: ((rs next bitAnd: 63) bitShift: 6).
								cp := cp bitOr: (rs next bitAnd: 63)]
							ifFalse: [
								cp := (b bitAnd: 7) bitShift: 18.
								cp := cp bitOr: ((rs next bitAnd: 63) bitShift: 12).
								cp := cp bitOr: ((rs next bitAnd: 63) bitShift: 6).
								cp := cp bitOr: (rs next bitAnd: 63)]]].
		ws nextPut: (Character value: cp)].
	^ws contents
]

{ #category : 'Not categorized' }
SoilUtf8Codec class >> encodeCodePoint: cp on: ws [

	cp < 128 ifTrue: [^ws nextPut: cp].
	cp < 2048 ifTrue: [
		ws nextPut: (192 bitOr: (cp bitShift: -6)).
		ws nextPut: (128 bitOr: (cp bitAnd: 63)).
		^self].
	cp < 65536 ifTrue: [
		ws nextPut: (224 bitOr: (cp bitShift: -12)).
		ws nextPut: (128 bitOr: ((cp bitShift: -6) bitAnd: 63)).
		ws nextPut: (128 bitOr: (cp bitAnd: 63)).
		^self].
	ws nextPut: (240 bitOr: (cp bitShift: -18)).
	ws nextPut: (128 bitOr: ((cp bitShift: -12) bitAnd: 63)).
	ws nextPut: (128 bitOr: ((cp bitShift: -6) bitAnd: 63)).
	ws nextPut: (128 bitOr: (cp bitAnd: 63))
]

{ #category : 'Not categorized' }
SoilUtf8Codec class >> encodeString: aString [
	"Encode a String of Characters into a UTF-8 ByteArray."

	| ws |
	ws := WriteStream on: (ByteArray new: aString size + 8).
	aString do: [:ch | self encodeCodePoint: ch asInteger on: ws].
	^ws contents
]
