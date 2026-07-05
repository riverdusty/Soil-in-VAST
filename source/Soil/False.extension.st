Extension {
	#name : 'False'
}

{ #category : 'Not categorized' }
False >> soilBasicSerialize: serializer [

	serializer nextPutFalse: self
]

{ #category : 'Not categorized' }
False >> soilSerialize: serializer [

	self soilBasicSerialize: serializer
]
