Class {
	#name : 'SoilObjectProxy',
	#superclass : 'Object',
	#instVars : [
		'transaction',
		'objectId',
		'object'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilObjectProxy >> doesNotUnderstand: aMessage [
	"Forward any unknown message to the loaded object."

	^aMessage sendTo: self soilRealObject
]

{ #category : 'Not categorized' }
SoilObjectProxy >> isSoilProxy [

	^true
]

{ #category : 'Not categorized' }
SoilObjectProxy >> objectId [

	^objectId
]

{ #category : 'Not categorized' }
SoilObjectProxy >> objectId: anObjectId [

	objectId := anObjectId
]

{ #category : 'Not categorized' }
SoilObjectProxy >> printOn: aStream [

	aStream nextPutAll: 'proxy '; nextPutAll: objectId printString.
	object ifNotNil: [aStream nextPutAll: ': '; nextPutAll: object printString]
]

{ #category : 'Not categorized' }
SoilObjectProxy >> soilRealObject [
	"Load (once) and answer the target object."

	^object ifNil: [object := transaction objectWithId: objectId]
]

{ #category : 'Not categorized' }
SoilObjectProxy >> theNonSoilProxy [

	^self soilRealObject
]

{ #category : 'Not categorized' }
SoilObjectProxy >> transaction [

	^transaction
]

{ #category : 'Not categorized' }
SoilObjectProxy >> transaction: aTransaction [

	transaction := aTransaction
]
