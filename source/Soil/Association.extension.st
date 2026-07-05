Extension {
	#name : 'Association'
}

{ #category : 'Not categorized' }
Association >> soilBasicSerialize: serializer [

	self class == Association ifFalse: [^super soilBasicSerialize: serializer].
	serializer nextPutAssociation: self
]
