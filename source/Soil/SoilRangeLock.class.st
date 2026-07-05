Class {
	#name : 'SoilRangeLock',
	#superclass : 'Object',
	#instVars : [
		'from',
		'to',
		'context'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilRangeLock class >> from: anInteger length: aLength context: anObject [

	^self new setFrom: anInteger to: anInteger + aLength context: anObject
]

{ #category : 'Not categorized' }
SoilRangeLock class >> from: anInteger to: another context: anObject [

	^self new setFrom: anInteger to: another context: anObject
]

{ #category : 'Not categorized' }
SoilRangeLock >> context [

	^context
]

{ #category : 'Not categorized' }
SoilRangeLock >> from [

	^from
]

{ #category : 'Not categorized' }
SoilRangeLock >> lockInMemory: aRegistry [
	"v1 single-image: no in-image lock registry yet."

	^self
]

{ #category : 'Not categorized' }
SoilRangeLock >> lockOn: aLockableStream [
	"v1 single-image: no OS-level lock yet (CFS lock:start:len: to be added later)."

	^self
]

{ #category : 'Not categorized' }
SoilRangeLock >> release [
	"v1 single-image: nothing to release yet."

	^self
]

{ #category : 'Not categorized' }
SoilRangeLock >> setFrom: anInteger to: another context: anObject [

	from := anInteger.
	to := another.
	context := anObject
]

{ #category : 'Not categorized' }
SoilRangeLock >> to [

	^to
]
