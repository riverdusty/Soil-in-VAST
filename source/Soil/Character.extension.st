Extension {
	#name : 'Character'
}

{ #category : 'Not categorized' }
Character >> soilBasicSerialize: serializer [

	serializer nextPutCharacter: self
]

{ #category : 'Not categorized' }
Character >> soilIsImmediate [

	^true
]

{ #category : 'Not categorized' }
Character >> soilSerialize: serializer [

	self soilBasicSerialize: serializer
]
