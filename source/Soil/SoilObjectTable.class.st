Class {
	#name : 'SoilObjectTable',
	#superclass : 'Object',
	#instVars : [
		'table'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilObjectTable class >> new [
	"VAST does not auto-send #initialize from #new."

	^super new initialize
]

{ #category : 'Not categorized' }
SoilObjectTable >> add: anObject [

	^table at: anObject ifAbsentPut: [table size + 1]
]

{ #category : 'Not categorized' }
SoilObjectTable >> identityIndexOf: anObject [

	^table at: anObject ifAbsent: [0]
]

{ #category : 'Not categorized' }
SoilObjectTable >> initialize [

	table := IdentityDictionary new
]

{ #category : 'Not categorized' }
SoilObjectTable >> isEmpty [

	^table isEmpty
]

{ #category : 'Not categorized' }
SoilObjectTable >> size [

	^table size
]
