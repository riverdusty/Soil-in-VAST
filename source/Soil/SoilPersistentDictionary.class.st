Class {
	#name : 'SoilPersistentDictionary',
	#superclass : 'Object',
	#instVars : [
		'transaction',
		'dict'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilPersistentDictionary class >> new [

	^self basicNew initialize: 8
]

{ #category : 'Not categorized' }
SoilPersistentDictionary class >> new: size [

	^self basicNew initialize: size
]

{ #category : 'Not categorized' }
SoilPersistentDictionary class >> soilTransientInstVars [
	"transaction is rebuilt per session, never stored."

	^Array with: 'transaction'
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> at: key [
	"Answer the value, resolving a lazy proxy to the real object (VAST has no
	 ProtoObject, so proxies can't be fully transparent; we resolve on access)."

	^(dict at: key) theNonSoilProxy
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> at: key ifAbsent: aBlock [

	| v |
	v := dict at: key ifAbsent: [^aBlock value].
	^v theNonSoilProxy
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> at: key ifAbsentPut: aBlock [

	^dict at: key ifAbsent: [self at: key put: aBlock value]
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> at: key put: value [
	"Store value, making it a separate cluster root when a transaction is set."

	transaction ifNotNil: [transaction makeRoot: value].
	dict at: key put: value.
	^value
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> do: aBlock [

	dict do: aBlock
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> ensureValuesAreRoot [

	dict do: [:each | each soilIsImmediate ifFalse: [transaction makeRoot: each]]
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> includesKey: key [

	^dict includesKey: key
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> initialize: size [

	dict := Dictionary new: size
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> isEmpty [

	^dict isEmpty
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> keys [

	^dict keys
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> keysAndValuesDo: aBlock [

	dict keysAndValuesDo: aBlock
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> rawAt: key [
	"Answer the stored value without resolving proxies (for tests/re-persistence)."

	^dict at: key
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> removeKey: key [

	^dict removeKey: key
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> size [

	^dict size
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> soilClusterRootIn: aTransaction [

	(transaction isNil or: [transaction == aTransaction])
		ifFalse: [^self error: 'Object is already persistent in another transaction'].
	transaction := aTransaction.
	self ensureValuesAreRoot
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> soilLoadedIn: aTransaction [

	transaction := aTransaction
]

{ #category : 'Not categorized' }
SoilPersistentDictionary >> values [

	^dict values
]
