Extension {
	#name : 'Dictionary'
}

{ #category : 'Not categorized' }
Dictionary >> soilBasicSerialize: serializer [

	self class == Dictionary ifFalse: [^super soilBasicSerialize: serializer].
	serializer nextPutDictionary: self
]
