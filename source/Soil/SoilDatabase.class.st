Class {
	#name : 'SoilDatabase',
	#superclass : 'Object',
	#instVars : [
		'path',
		'objectRepository',
		'behaviorRegistry'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilDatabase class >> createOnPath: aString [

	^(self path: aString) initializeFilesystem
]

{ #category : 'Not categorized' }
SoilDatabase class >> openOnPath: aString [

	^(self path: aString) open
]

{ #category : 'Not categorized' }
SoilDatabase class >> path: aString [

	^self new setPath: aString
]

{ #category : 'Not categorized' }
SoilDatabase >> behaviorRegistry [

	^behaviorRegistry
]

{ #category : 'Not categorized' }
SoilDatabase >> close [

	objectRepository ifNotNil: [objectRepository close]
]

{ #category : 'Not categorized' }
SoilDatabase >> initializeFilesystem [

	self pathReference ensureCreateDirectory.
	objectRepository := SoilObjectRepository new soil: self; yourself.
	objectRepository initializeFilesystem.
	behaviorRegistry := SoilBehaviorRegistry new soil: self; yourself.
	behaviorRegistry initializeFilesystem.
	^self
]

{ #category : 'Not categorized' }
SoilDatabase >> newTransaction [

	^SoilTransaction new soil: self; yourself
]

{ #category : 'Not categorized' }
SoilDatabase >> objectRepository [

	^objectRepository
]

{ #category : 'Not categorized' }
SoilDatabase >> open [

	objectRepository := SoilObjectRepository new soil: self; yourself.
	objectRepository loadSegments.
	behaviorRegistry := SoilBehaviorRegistry new soil: self; yourself.
	behaviorRegistry open.
	^self
]

{ #category : 'Not categorized' }
SoilDatabase >> path [

	^path
]

{ #category : 'Not categorized' }
SoilDatabase >> pathReference [

	^SoilFileReference path: path
]

{ #category : 'Not categorized' }
SoilDatabase >> setPath: aString [

	path := aString
]
