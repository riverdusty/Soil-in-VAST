Extension {
	#name : 'Behavior'
}

{ #category : 'Not categorized' }
Behavior >> isSoilClusterRoot [

	^false
]

{ #category : 'Not categorized' }
Behavior >> soilBehaviorIdentifier [

	^self name asString
]

{ #category : 'Not categorized' }
Behavior >> soilClassLayoutToken [
	"A coarse layout token used to detect incompatible shape changes."

	self isBytes ifTrue: [^#bytes].
	self isVariable ifTrue: [^#variable].
	^#fixed
]

{ #category : 'Not categorized' }
Behavior >> soilPersistentInstVars [

	^self allInstVarNames reject: [:n | self soilTransientInstVars includes: n]
]

{ #category : 'Not categorized' }
Behavior >> soilTransientInstVars [

	^Array new: 0
]
