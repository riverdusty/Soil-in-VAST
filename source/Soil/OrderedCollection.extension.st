Extension {
	#name : 'OrderedCollection'
}

{ #category : 'Not categorized' }
OrderedCollection >> soilBasicSerialize: serializer [

	self class == OrderedCollection ifFalse: [^super soilBasicSerialize: serializer].
	serializer nextPutOrderedCollection: self
]
