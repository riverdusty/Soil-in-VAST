Class {
	#name : 'SoilTestPerson',
	#superclass : 'Object',
	#instVars : [
		'name',
		'age',
		'friend'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilTestPerson class >> name: aName age: anAge [

	^self new setName: aName age: anAge
]

{ #category : 'Not categorized' }
SoilTestPerson >> age [

	^age
]

{ #category : 'Not categorized' }
SoilTestPerson >> friend [

	^friend
]

{ #category : 'Not categorized' }
SoilTestPerson >> friend: aPerson [

	friend := aPerson
]

{ #category : 'Not categorized' }
SoilTestPerson >> name [

	^name
]

{ #category : 'Not categorized' }
SoilTestPerson >> setName: aName age: anAge [

	name := aName.
	age := anAge
]
