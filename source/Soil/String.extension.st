Extension {
	#name : 'String'
}

{ #category : 'Not categorized' }
String >> soilBasicSerialize: serializer [

	serializer nextPutString: self
]
