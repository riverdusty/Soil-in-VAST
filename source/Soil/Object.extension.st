Extension {
	#name : 'Object'
}

{ #category : 'Not categorized' }
Object >> isSoilProxy [

	^false
]

{ #category : 'Not categorized' }
Object >> soilBasicSerialize: serializer [
	"Generic object: write a behavior-description reference, then each PERSISTENT
	 (non-transient) named instance variable, in declared order."

	| persistent allNames |
	serializer serializeBehaviorDescriptionFor: self.
	persistent := self class soilPersistentInstVars.
	allNames := self class allInstVarNames.
	persistent do: [:nm |
		(self instVarAt: (allNames indexOf: nm)) theNonSoilProxy soilSerialize: serializer]
]

{ #category : 'Not categorized' }
Object >> soilClusterRootIn: aTransaction [
	"Hook: default objects need no clustering setup."

	^self
]

{ #category : 'Not categorized' }
Object >> soilIsImmediate [

	^false
]

{ #category : 'Not categorized' }
Object >> soilLoadedIn: aTransaction [

	^self
]

{ #category : 'Not categorized' }
Object >> soilMaterializationReplacement [

	^self
]

{ #category : 'Not categorized' }
Object >> soilMaterialized: materializer [

	^self
]

{ #category : 'Not categorized' }
Object >> soilSerializationReplacement [

	^self
]

{ #category : 'Not categorized' }
Object >> soilSerialize: serializer [

	| object |
	object := self soilSerializationReplacement.
	serializer registerObject: object ifAbsent: [object soilBasicSerialize: serializer]
]

{ #category : 'Not categorized' }
Object >> theNonSoilProxy [

	^self
]
