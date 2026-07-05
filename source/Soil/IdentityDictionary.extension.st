Extension {
	#name : 'IdentityDictionary'
}

{ #category : 'Not categorized' }
IdentityDictionary >> soilBasicSerialize: serializer [

	self class == IdentityDictionary ifFalse: [^super soilBasicSerialize: serializer].
	serializer nextPutIdentityDictionary: self
]
