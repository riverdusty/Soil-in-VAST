Extension {
	#name : 'Class'
}

{ #category : 'Not categorized' }
Class >> soilBasicSerialize: serializer [

	serializer nextPutClass: self
]

{ #category : 'Not categorized' }
Class >> soilSerialize: serializer [

	self soilBasicSerialize: serializer
]
