Extension {
	#name : 'UndefinedObject'
}

{ #category : 'Not categorized' }
UndefinedObject >> soilBasicSerialize: serializer [

	serializer nextPutNil: self
]

{ #category : 'Not categorized' }
UndefinedObject >> soilSerialize: serializer [

	self soilBasicSerialize: serializer
]
