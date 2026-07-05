"=============================================================================
 Soil for the VAST Platform - CFS FileReference facade (Batch B, part 1)
 A minimal path/directory facade over VAST's Common File System, providing the
 subset of Pharo's FileReference protocol that Soil-Core uses.
 ============================================================================="!

Object subclass: #SoilFileReference
    classInstanceVariableNames: ''
    instanceVariableNames: 'path '
    classVariableNames: ''
    poolDictionaries: 'CfsConstants '!

!SoilFileReference class publicMethods !

path: aStringOrRef

	(aStringOrRef isKindOf: SoilFileReference) ifTrue: [^aStringOrRef].
	^self new setPath: aStringOrRef! !

!SoilFileReference publicMethods !

, aString
	"Append (used for sibling paths like  path , 'gc')."

	^SoilFileReference path: path , aString!

/ aName
	"Answer a child reference."

	^SoilFileReference path: path , '/' , aName asString!

= anObject

	(anObject isKindOf: SoilFileReference) ifFalse: [^false].
	^path = anObject pathString!

asString

	^path!

basename
	"Last path component."

	| comps |
	comps := self pathComponents.
	comps isEmpty ifTrue: [^path].
	^comps last!

children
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
	^result asArray!

delete
	"Remove the file or (empty) directory."

	self isDirectory
		ifTrue: [CfsDirectoryDescriptor rmdir: path]
		ifFalse: [CfsFileDescriptor remove: path].
	^self!

deleteAll
	"Recursively remove a directory tree (or a file)."

	self isDirectory
		ifTrue: [
			self children do: [:child | child deleteAll].
			CfsDirectoryDescriptor rmdir: path]
		ifFalse: [CfsFileDescriptor remove: path].
	^self!

directories
	"Answer child references that are directories."

	^self children select: [:each | each isDirectory]!

ensureCreateDirectory
	"Create the directory and any missing parents."

	| acc |
	acc := ''.
	self pathComponents do: [:comp |
		acc := acc isEmpty ifTrue: [comp] ifFalse: [acc , '/' , comp].
		"skip drive letters like C:"
		(comp notEmpty and: [(comp at: comp size) ~= $:]) ifTrue: [
			((CfsStat stat: acc) isCfsError) ifTrue: [CfsDirectoryDescriptor mkdir: acc]]].
	^self!

exists

	^(CfsStat stat: path) isCfsError not!

hasChildren

	^self children notEmpty!

isDirectory

	| stat |
	stat := CfsStat stat: path.
	stat isCfsError ifTrue: [^false].
	^stat isDir!

pathString

	^path!

printOn: aStream

	aStream nextPutAll: 'SoilFileReference('; nextPutAll: path; nextPutAll: ')'!

setPath: aString

	path := aString! !

!SoilFileReference privateMethods !

pathComponents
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
	^comps! !

Object subclass: #SoilFileReferenceTest
    classInstanceVariableNames: ''
    instanceVariableNames: ''
    classVariableNames: ''
    poolDictionaries: ''!

!SoilFileReferenceTest class publicMethods !

run

	| report ok base sub |
	report := WriteStream on: String new.
	ok := true.
	base := SoilFileReference path: 'soil_fr_test'.
	base exists ifTrue: [base deleteAll].
	sub := base / 'segments' / '1'.
	sub ensureCreateDirectory.
	ok := ok & (self check: 'created nested dir exists' expected: true actual: sub exists on: report).
	ok := ok & (self check: 'base exists' expected: true actual: base exists on: report).
	ok := ok & (self check: 'isDirectory' expected: true actual: sub isDirectory on: report).
	ok := ok & (self check: 'basename' expected: '1' actual: sub basename on: report).
	ok := ok & (self check: 'pathString' expected: 'soil_fr_test/segments/1' actual: sub pathString on: report).
	ok := ok & (self check: 'segments has 1 child' expected: 1 actual: (base / 'segments') children size on: report).
	base deleteAll.
	ok := ok & (self check: 'deleted' expected: false actual: base exists on: report).
	report nextPutAll: (ok ifTrue: ['ALL PASS'] ifFalse: ['*** FAILURES ***']).
	^report contents! !

!SoilFileReferenceTest class privateMethods !

check: label expected: expected actual: actual on: report

	| pass |
	pass := expected = actual.
	report nextPutAll: (pass ifTrue: ['ok   '] ifFalse: ['FAIL ']); nextPutAll: label;
		nextPutAll: ' exp='; nextPutAll: expected printString; nextPutAll: ' act='; nextPutAll: actual printString;
		nextPut: (Character value: 10).
	^pass! !
