Extension {
	#name : 'ByteArray'
}

{ #category : 'Not categorized' }
ByteArray >> soilAsInteger [
	"Interpret the receiver as a big-endian unsigned integer. Named with a
	 soil prefix to avoid overwriting the kernel ByteArray>>asInteger (which
	 we must not edit / would require a CLDT scratch edition)."

	| value |
	value := 0.
	1 to: self size do: [:i | value := (value bitShift: 8) bitOr: (self at: i)].
	^value
]

{ #category : 'Not categorized' }
ByteArray >> soilBasicSerialize: serializer [

	serializer nextPutByteArray: self
]
