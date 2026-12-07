Class {
	#name : #GtDebuggerStackElementOnUpdateSessionSignal,
	#superclass : #GtDebuggerSignal,
	#instVars : [
		'debuggingSession',
		'debuggingSessionStack'
	],
	#category : #'GToolkit-Debugger-Logging'
}

{ #category : #accessing }
GtDebuggerStackElementOnUpdateSessionSignal >> debuggingSession [
	^ debuggingSession
]

{ #category : #accessing }
GtDebuggerStackElementOnUpdateSessionSignal >> debuggingSession: anObject [
	debuggingSession := anObject
]

{ #category : #accessing }
GtDebuggerStackElementOnUpdateSessionSignal >> debuggingSessionStack [
	^ debuggingSessionStack
]

{ #category : #'as yet unclassified' }
GtDebuggerStackElementOnUpdateSessionSignal >> gtDebuggingSessionStackFor: aView [
	<gtView>
	| itemText |
	itemText := [ :anItem :aForeground | 
		anItem isContext
			ifTrue: [ anItem ]
			ifFalse: [ anItem name asRopedText
					append: ' := ' asRopedText;
					foreground: aForeground;
					append: anItem description ] ].
	^ aView tree
		title: 'Debugging stack';
		items: [ self debuggingSessionStack ifNil: [ #() ] ];
		priority: 1;
		children: [ :anItem | anItem isContext ifTrue: [ anItem gtVariables ] ifFalse: [ #() ] ];
		itemText: [ :anItem | itemText value: anItem value: BlTheme default label metadataTextForeground ];
		itemDataBinder: [ :aLabel :anItem | 
			aLabel
				text: (itemText value: anItem value: aLabel theme label metadataTextForeground)
						gtDisplayText asRopedText ];
		send: [ :anItem | anItem isContext ifTrue: [ anItem ] ifFalse: [ anItem value ] ]
]

{ #category : #initialize }
GtDebuggerStackElementOnUpdateSessionSignal >> prepareForDelivery [
	super prepareForDelivery.
	debuggingSession ifNotNil: [ 
		debuggingSessionStack := debuggingSession stack collect: #copy ]
]
