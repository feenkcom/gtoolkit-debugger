"
process ifNotNil: [process terminate].
context := [ '11211212' printString ] asContext.
process := Process
	forContext: context
	priority: Processor userInterruptPriority.	
debuggingSession := GtBytecodeDebuggerSession 
	named: 'test debugging' 
	on: process 
	startedAt: process suspendedContext.
21 timesRepeat: [ 
	debuggingSession stepInto ].
GtBytecodeDebugger openInspectorOn: debuggingSession. 
"
Class {
	#name : #GtBytecodeDebugger,
	#superclass : #GtStackDebuggerElement,
	#traits : 'TGtPagerPageInstantiator',
	#classTraits : 'TGtPagerPageInstantiator classTrait',
	#instVars : [
		'bytecodesPane',
		'bytecodesListElement'
	],
	#category : #'GToolkit-Debugger-Elements'
}

{ #category : #initialization }
GtBytecodeDebugger class >> defaultTitle [
	^ 'Bytecode'
]

{ #category : #'as yet unclassified' }
GtBytecodeDebugger class >> openInspectorOn: aDebuggingSession [
	| aDebugger |

	aDebugger := self on: aDebuggingSession.
	^ aDebugger openInPager
]

{ #category : #'tools registry' }
GtBytecodeDebugger class >> registerToolsOn: registry [
	registry registerDebugger: self withRank: 1010.
]

{ #category : #accessing }
GtBytecodeDebugger class >> sessionClass [

	^ GtBytecodeDebuggerSession
]

{ #category : #callbacks }
GtBytecodeDebugger >> actOnSelectedBytecodeChangedFor: aSymbolicBytecode [
	| selectionForBytecode |
	selectionForBytecode := aSymbolicBytecode sourceInterval.
	self editorElement editor selecter
		overwrite;
		from: selectionForBytecode first - 1 to: selectionForBytecode last;
		withoutCursorUpdate;
		select
]

{ #category : #callbacks }
GtBytecodeDebugger >> actOnSelectedContextChangedFor: aContext [
	super actOnSelectedContextChangedFor: aContext.
	self updateBytecodePaneFor: aContext.
]

{ #category : #'building widgets' }
GtBytecodeDebugger >> buildBytecodesListElement [
	| bytecodesList |
	bytecodesList := BrSimpleList new.
	bytecodesList
		addEventHandler: GtPhlowListToSelectHandler new;
		stencil: [ :each :index |
			BlTextElement new
				text: (self formatBytecode: each);
				addAptitude: BrGlamorousListItemAptitude;
				constraintsDo: [ :c | c horizontal matchParent ];
				padding: (BlInsets all: 5);
				when: BlClickEvent do: [ :anEvent  |
					anEvent consumed: true.
					bytecodesList selectOne: index ] ].
	^ bytecodesList
]

{ #category : #'accessing - elements' }
GtBytecodeDebugger >> bytecodesListElement [
	^ bytecodesListElement
]

{ #category : #'accessing - elements' }
GtBytecodeDebugger >> bytecodesPane [
	^ bytecodesPane
]

{ #category : #formatting }
GtBytecodeDebugger >> formatBytecode: aBytecode [
	| aText aForeground |
	aForeground := self selectedContext pc > aBytecode offset
			ifTrue: [ self theme label metadataTextForeground ]
			ifFalse: [ self theme editor defaultTextForeground ].
	aText := aBytecode printString asRopedText foreground: aForeground.
	self selectedContext pc = aBytecode offset ifTrue: [ aText italic ].
	^ aText
]

{ #category : #initialization }
GtBytecodeDebugger >> initializeBytecodeTransmissions [
	self bytecodesListElement
		when: BrSelectionChanged
		do: [ :anEvent | anEvent selectedDo: [ :anInterval |
			| anIndex anItemValue |
			anIndex := anInterval first.
			anItemValue := self bytecodesListElement items at: anIndex.
			self actOnSelectedBytecodeChangedFor: anItemValue ] ]
]

{ #category : #initialization }
GtBytecodeDebugger >> initializePanes [
	| secondPane |
	stackPane := self buildPaneElement.
	codePane := self buildPaneElement.
	bytecodesPane := self buildPaneElement.
	detailsPane := self buildPaneElement.
	
	secondPane := BlElement new
		layout: BlLinearLayout horizontal;
		constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical matchParent.
			c linear weight: 1 ].
	secondPane addChildren: {codePane. bytecodesPane}.
	
	self addChildren: {stackPane . secondPane . detailsPane}.
]

{ #category : #'updating panes' }
GtBytecodeDebugger >> updateBytecodePaneFor: aContext [
	| bytecodeToSelect |
	bytecodesListElement := self buildBytecodesListElement.

	self bytecodesPane
		removeChildren;
		addChild: bytecodesListElement.
	
	bytecodeToSelect := self session symbolicBytecodeForCurrentPCFrom: self currentContext.
	self bytecodesListElement items: aContext method symbolicBytecodes.
	self bytecodesListElement selectOne: (self bytecodesListElement items indexOf: bytecodeToSelect).
	self initializeBytecodeTransmissions.
	
]

{ #category : #accessing }
GtBytecodeDebugger >> variablesListForContext: aContext [
	^ aContext gtBytecodeDebuggerRetrieveContextValues
]
