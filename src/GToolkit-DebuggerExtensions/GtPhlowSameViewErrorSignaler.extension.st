Extension { #name : #GtPhlowSameViewErrorSignaler }

{ #category : #'*GToolkit-DebuggerExtensions' }
GtPhlowSameViewErrorSignaler class >> debuggerErrorSignaler [
	<gtPhlowSameViewErrorSignaler>
	^ GtPhlowAvailableSameViewErrorSignaler new
		priority: 50;
		creator: [ GtPhlowViewsCollectorSameViewError ]
]
