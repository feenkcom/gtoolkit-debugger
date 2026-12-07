Class {
	#name : #GtPhlowDebuggerSameViewErrorSignalerExamples,
	#superclass : #Object,
	#category : #'GToolkit-DebuggerExtensions-Examples'
}

{ #category : #examples }
GtPhlowDebuggerSameViewErrorSignalerExamples >> debuggerProviderIsSelected [
	<gtExample>
	| signaler |
	signaler := GtPhlowSameViewErrorSignaler pickSignaler.
	self assert: signaler equals: GtPhlowViewsCollectorSameViewError.
	^ signaler
]

{ #category : #fixtures }
GtPhlowDebuggerSameViewErrorSignalerExamples >> identityView: aView [
	^ aView
]

{ #category : #fixtures }
GtPhlowDebuggerSameViewErrorSignalerExamples >> sameViewFor: aView [
	^ self identityView: aView
]

{ #category : #examples }
GtPhlowDebuggerSameViewErrorSignalerExamples >> sameViewPreservesContext [
	<gtExample>
	| view exception |
	view := GtPhlowView empty.
	GtPhlowSameViewErrorSignaler cleanCurrent.
	[ exception := [ view
			basicOn: self
			perform: #sameViewFor:
			withArguments: {view}.
		nil ] on: GtPhlowViewsCollectorSameViewError do: [ :error | error ] ]
		ensure: [ GtPhlowSameViewErrorSignaler cleanCurrent ].
	self assert: exception class equals: GtPhlowViewsCollectorSameViewError.
	self assert: (exception instVarNamed: 'viewSelector') equals: #sameViewFor:.
	self assert: (exception instVarNamed: 'targetObject') == self.
	^ exception
]
