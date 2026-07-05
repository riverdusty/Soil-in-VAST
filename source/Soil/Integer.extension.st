Extension {
	#name : 'Integer'
}

{ #category : 'Not categorized' }
Integer >> asByteArrayOfSize: aByteCount [
	"Answer a big-endian ByteArray of aByteCount bytes representing the receiver."

	| bytes value |
	bytes := ByteArray new: aByteCount.
	value := self.
	aByteCount to: 1 by: -1 do: [:i |
		bytes at: i put: (value bitAnd: 255).
		value := value bitShift: -8].
	^bytes
]

{ #category : 'Not categorized' }
Integer >> soilBasicSerialize: serializer [

	serializer nextPutInteger: self
]

{ #category : 'Not categorized' }
Integer >> soilSerialize: serializer [

	self soilIsImmediate ifTrue: [^self soilBasicSerialize: serializer].
	serializer registerObject: self ifAbsent: [self soilBasicSerialize: serializer]
]
