Extension {
	#name : 'True'
}

{ #category : 'Not categorized' }
True >> soilBasicSerialize: serializer [

	serializer nextPutTrue: self
]

{ #category : 'Not categorized' }
True >> soilSerialize: serializer [

	self soilBasicSerialize: serializer
]
