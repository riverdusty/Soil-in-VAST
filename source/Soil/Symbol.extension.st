Extension {
	#name : 'Symbol'
}

{ #category : 'Not categorized' }
Symbol >> soilBasicSerialize: serializer [

	serializer nextPutSymbol: self
]

{ #category : 'Not categorized' }
Symbol >> soilSerialize: serializer [

	self soilBasicSerialize: serializer
]
