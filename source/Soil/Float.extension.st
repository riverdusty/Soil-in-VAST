Extension {
	#name : 'Float'
}

{ #category : 'Not categorized' }
Float >> soilBasicSerialize: serializer [

	serializer nextPutFloat: self
]

{ #category : 'Not categorized' }
Float >> soilSerialize: serializer [

	serializer registerObject: self ifAbsent: [self soilBasicSerialize: serializer]
]
