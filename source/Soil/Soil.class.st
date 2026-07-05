Class {
	#name : 'Soil',
	#superclass : 'Application',
	#category : 'Soil'
}

{ #category : '-',
 #vaCategories : ['-','AbtEdit','AutoGen'],
  #vaVisibility : 'private' }
Soil class >> abtIsViewApplication [

	^true
]

{ #category : 'Not categorized' }
Soil class >> createOnPath: aString [

	^SoilDatabase createOnPath: aString
]

{ #category : 'Not categorized' }
Soil class >> openOnPath: aString [

	^SoilDatabase openOnPath: aString
]

{ #category : 'Not categorized' }
Soil class >> path: aString [

	^self new setPath: aString
]

{ #category : 'Not categorized' }
Soil >> newTransaction [

	^SoilTransaction new soil: self; yourself
]
