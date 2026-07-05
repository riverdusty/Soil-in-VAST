Extension {
	#name : 'Array'
}

{ #category : 'Not categorized' }
Array >> soilBasicSerialize: serializer [

	self class == Array ifFalse: [^super soilBasicSerialize: serializer].
	serializer nextPutArray: self
]
