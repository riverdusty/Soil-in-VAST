Class {
	#name : 'SoilFileReference',
	#superclass : 'Object',
	#instVars : [
		'path'
	],
	#pools : [
		'CfsConstants'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilFileReference class >> path: aStringOrRef [

	(aStringOrRef isKindOf: SoilFileReference) ifTrue: [^aStringOrRef].
	^self new setPath: aStringOrRef
]

{ #category : 'Not categorized' }
SoilFileReference >> , aString [
	"Append (used for sibling paths like  path , 'gc')."

	^SoilFileReference path: path , aString
]

{ #category : 'Not categorized' }
SoilFileReference >> / aName [
	"Answer a child reference."

	^SoilFileReference path: path , '/' , aName asString
]

{ #category : 'Not categorized' }
SoilFileReference >> = anObject [

	(anObject isKindOf: SoilFileReference) ifFalse: [^false].
	^path = anObject pathString
]

{ #category : 'Not categorized' }
SoilFileReference >> asString [

	^path
]

{ #category : 'Not categorized' }
SoilFileReference >> basename [
	"Last path component."

	| comps |
	comps := self pathComponents.
	comps isEmpty ifTrue: [^path].
	^comps last
]

{ #category : 'Not categorized' }
SoilFileReference >> children [
	"Answer an Array of child references (files and directories)."

	| dd entry result name |
	result := OrderedCollection new.
	dd := CfsDirectoryDescriptor opendir: path pattern: '*' mode: (FREG bitOr: (FDIR bitOr: FSPECIAL)).
	dd isCfsError ifTrue: [^Array new: 0].
	[(entry := dd readdir) isNil] whileFalse: [
		name := entry dName.
		(name = '.' or: [name = '..']) ifFalse: [
			result add: (self / name)]].
	dd closedir.
	^result asArray
]

{ #category : 'Not categorized' }
SoilFileReference >> delete [
	"Remove the file or (empty) directory."

	self isDirectory
		ifTrue: [CfsDirectoryDescriptor rmdir: path]
		ifFalse: [CfsFileDescriptor remove: path].
	^self
]

{ #category : 'Not categorized' }
SoilFileReference >> deleteAll [
	"Recursively remove a directory tree (or a file)."

	self isDirectory
		ifTrue: [
			self children do: [:child | child deleteAll].
			CfsDirectoryDescriptor rmdir: path]
		ifFalse: [CfsFileDescriptor remove: path].
	^self
]

{ #category : 'Not categorized' }
SoilFileReference >> directories [
	"Answer child references that are directories."

	^self children select: [:each | each isDirectory]
]

{ #category : 'Not categorized' }
SoilFileReference >> ensureCreateDirectory [
	"Create the directory and any missing parents."

	| acc |
	acc := ''.
	self pathComponents do: [:comp |
		acc := acc isEmpty ifTrue: [comp] ifFalse: [acc , '/' , comp].
		"skip drive letters like C:"
		(comp notEmpty and: [(comp at: comp size) ~= $:]) ifTrue: [
			((CfsStat stat: acc) isCfsError) ifTrue: [CfsDirectoryDescriptor mkdir: acc]]].
	^self
]

{ #category : 'Not categorized' }
SoilFileReference >> exists [

	^(CfsStat stat: path) isCfsError not
]

{ #category : 'Not categorized' }
SoilFileReference >> hasChildren [

	^self children notEmpty
]

{ #category : 'Not categorized' }
SoilFileReference >> isDirectory [

	| stat |
	stat := CfsStat stat: path.
	stat isCfsError ifTrue: [^false].
	^stat isDir
]

{ #category : 'Not categorized' }
SoilFileReference >> pathComponents [
	"Split the path on / and \ into non-empty components."

	| comps start |
	comps := OrderedCollection new.
	start := 1.
	1 to: path size do: [:i | | ch |
		ch := path at: i.
		(ch = $/ or: [ch = (Character value: 92)]) ifTrue: [
			i > start ifTrue: [comps add: (path copyFrom: start to: i - 1)].
			start := i + 1]].
	path size >= start ifTrue: [comps add: (path copyFrom: start to: path size)].
	^comps
]

{ #category : 'Not categorized' }
SoilFileReference >> pathString [

	^path
]

{ #category : 'Not categorized' }
SoilFileReference >> printOn: aStream [

	aStream nextPutAll: 'SoilFileReference('; nextPutAll: path; nextPutAll: ')'
]

{ #category : 'Not categorized' }
SoilFileReference >> setPath: aString [

	path := aString
]
