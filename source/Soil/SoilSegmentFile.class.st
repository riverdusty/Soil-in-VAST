Class {
	#name : 'SoilSegmentFile',
	#superclass : 'SoilBinaryFile',
	#instVars : [
		'segment',
		'path'
	],
	#category : 'Soil'
}

{ #category : 'Not categorized' }
SoilSegmentFile >> path [

	^path
]

{ #category : 'Not categorized' }
SoilSegmentFile >> path: aStringPath [

	path := aStringPath
]

{ #category : 'Not categorized' }
SoilSegmentFile >> segment [

	^segment
]

{ #category : 'Not categorized' }
SoilSegmentFile >> segment: aSegment [

	segment := aSegment
]

{ #category : 'Not categorized' }
SoilSegmentFile >> soil [

	^segment soil
]
