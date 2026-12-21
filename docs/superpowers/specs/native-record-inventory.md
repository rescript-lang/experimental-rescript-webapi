# Native record inventory and rollout proposal

[Issue #403](https://github.com/rescript-lang/experimental-rescript-webapi/issues/403) ·
Phase 2 · **For review, not an implementation** ·
[Snapshot `0c9d891f`](https://github.com/rescript-lang/experimental-rescript-webapi/tree/0c9d891fa0bdad0c66270d1bf23164cab7918124)
after [#430](https://github.com/rescript-lang/experimental-rescript-webapi/pull/430) · ReScript `13.0.0-alpha.7`

**Start with `VisualViewportTypes.visualViewport`.** It is read-only, has a
private public-facing type, and still permits a plain-object copy through its
backing definition. A one-definition experiment closed that path without
changing normal reads or the `asEventTarget` conversion. No new warning 111
exposure, generic inference decision, or parent-type change is needed.

Do not start with URL or Fetch: their nonempty native records are already
private. `Headers` needs a different solution. Do not apply a blanket change:
the trial broke direct DOM coercions and some inferred generic bindings.

## What to change, and what to leave alone

Count each source definition once, in the feature that owns it. For example,
`DOM.blob`, `FileTypes.blob` and `Blob.t` are **one** definition and two
re-exports. A record that merely spreads a base, like `HTMLCanvasElement.t`,
is a separate definition. These are proposed classifications, not a count of
Web IDL interfaces or a guarantee of runtime authenticity.

| Class                            | Definitions | Record re-exports | Plain type aliases | Recommendation                                            |
| -------------------------------- | ----------: | ----------------: | -----------------: | --------------------------------------------------------- |
| Open, nonempty native records    |         137 |                30 |                  7 | Protect the definition and any open re-export together.   |
| Private, nonempty native records |         134 |                63 |                  8 | Retain; regression-test affected descendants and callers. |
| Zero fields after expansion      |          48 |                28 |                  5 | Separate design. `private {}` still accepts `{}`.         |
| Caller-supplied data             |         159 |                12 |                 13 | Preserve literals, spreads and callbacks.                 |
| Other structural values          |          28 |                 3 |                  1 | Preserve plain data and library results.                  |
| **Total**                        |     **506** |           **136** |             **34** | **676 named paths before module aliases.**                |

Of the 137 candidates, 99 expose at least one mutable field (including
inherited fields), 58 spread another type, and four are generic. These sets
overlap. Of the 30 record re-exports, 15 already say `private` and 15 do not.
The experimental change therefore required **152 privacy markers**, not 137
or 174. The seven plain aliases follow their targets.

### Feature inventory

Columns are counts of definitions, not paths. **Writes** is a subset of
**Open**. **Views** counts additional record re-exports and plain record
aliases declared in that feature, including views of another feature's types.
For example, the Geometry records live in DOM, not in Geometry.

| `WebAPI.` feature |    Open | Writes | Private |  Empty |   Input | Other data |   Views |
| ----------------- | ------: | -----: | ------: | -----: | ------: | ---------: | ------: |
| Animation         |       1 |      1 |       1 |      1 |       5 |          1 |       1 |
| CSSFontLoading    |       1 |      1 |       1 |      0 |       1 |          0 |       2 |
| CSSOM             |       0 |      0 |       1 |      0 |       0 |          0 |       1 |
| CSSOMCore         |       5 |      5 |       4 |      1 |       1 |          0 |       0 |
| Canvas            |       5 |      4 |       3 |      3 |       4 |          0 |      11 |
| Crypto            |       1 |      0 |       1 |      1 |       2 |          1 |       6 |
| DOM               |       7 |      1 |      21 |      8 |      29 |          1 |       0 |
| DOMNodes          |       7 |      6 |       5 |      2 |       4 |          0 |      10 |
| DOMPlatform       |       0 |      0 |       0 |      0 |       0 |          0 |       3 |
| DOMTree           |       9 |      8 |       1 |      2 |       0 |          0 |       0 |
| DataTransfer      |       1 |      1 |       2 |      0 |       0 |          0 |       0 |
| Device            |       5 |      0 |       3 |      6 |       4 |          2 |       8 |
| Event             |       0 |      0 |       0 |      0 |       0 |          0 |       2 |
| Fetch             |       0 |      0 |       2 |      1 |       2 |          0 |       6 |
| File              |       2 |      0 |       5 |      0 |      11 |          0 |      13 |
| FileEntries       |       1 |      0 |       2 |      1 |       1 |          0 |       6 |
| FormData          |       0 |      0 |       0 |      1 |       0 |          0 |       0 |
| Geometry          |       0 |      0 |       0 |      0 |       0 |          0 |       7 |
| HTML              |      35 |     35 |      22 |      0 |       0 |          0 |       4 |
| History           |       1 |      1 |       0 |      0 |       0 |          0 |       1 |
| Location          |       1 |      1 |       0 |      0 |       0 |          0 |       0 |
| Media             |      14 |     11 |      12 |      3 |      15 |         10 |      29 |
| Messaging         |       4 |      1 |       5 |      1 |       8 |          2 |      19 |
| Navigator         |       2 |      0 |       1 |      3 |      15 |          0 |       3 |
| Observers         |       4 |      0 |       1 |      1 |       3 |          0 |       2 |
| Performance       |       1 |      0 |       3 |      1 |       2 |          0 |       2 |
| SVG               |       4 |      3 |       1 |      2 |       1 |          0 |       2 |
| SafeFetch         |       0 |      0 |       0 |      0 |       0 |          3 |       0 |
| Storage           |       4 |      2 |       4 |      4 |       6 |          2 |       7 |
| Touch             |       0 |      0 |       2 |      0 |       1 |          0 |       0 |
| UIEvents          |       0 |      0 |       9 |      0 |      10 |          0 |       6 |
| URL               |       0 |      0 |       2 |      0 |       0 |          0 |       2 |
| ViewTransitions   |       0 |      0 |       1 |      0 |       0 |          0 |       1 |
| WebAudio          |      19 |     18 |      11 |      4 |      29 |          5 |       6 |
| Window            |       1 |      0 |       1 |      1 |       2 |          0 |       5 |
| Workers           |       2 |      0 |       7 |      1 |       3 |          1 |       5 |
| **Total**         | **137** | **99** | **134** | **48** | **159** |     **28** | **170** |

### Public paths to check together

The following **15 private re-exports have open backing definitions**.
Every one rejected a spread explicitly typed as the private view, but accepted
a spread typed as the backing record followed by assignment to the private
view. Protect the backing record; adding privacy only to the view is not enough.

| Backing module                | Private views (backing names use lower camel case unless noted)                                                                                                                                                                                                     |
| ----------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `DOMTree`                     | `Node.t`, `Element.t`, `DocumentFragment.t`, `ShadowRoot.t`, `HTMLElement.t` (`htmlElement`), `HTMLFormElement.t` (`htmlFormElement`), `HTMLFormControlsCollection.t` (`htmlFormControlsCollection`), `HTMLSlotElement.t` (`htmlSlotElement`), `ElementInternals.t` |
| `AbstractRange`               | `StaticRange.t` → `AbstractRange.t`                                                                                                                                                                                                                                 |
| `MediaCaptureAndStreamsTypes` | `MediaStreamTrack.t`                                                                                                                                                                                                                                                |
| `MediaSessionTypes`           | `MediaMetadata.t`, `MediaSession.t`                                                                                                                                                                                                                                 |
| `WebSocketsTypes`             | `WebSocket.t`                                                                                                                                                                                                                                                       |
| `VisualViewportTypes`         | `VisualViewport.t`                                                                                                                                                                                                                                                  |

**15 open re-exports to change with their backing types:** `FontFace.t`,
`WebMIDI.t`, `DOMTokenList.t`, `WritableStream.t`, `History.t`,
`PictureInPicture.t`, `TextTrack.t`, `TextTrackCue.t`,
`Notification.notificationEvent`, `WebSocket.messageEvent`, `IDBIndex.t`,
`IDBObjectStore.t`, `UiEventsTypes.dataTransfer`, `AudioNode.t`, `AudioParam.t`.

**Seven plain aliases to test, not redeclare:** `DOMException.t`,
`DOMStringList.t`, `SubtleCrypto.cryptoKey`, `ReadableStream.t`,
`FileAndDirectoryEntriesTypes.fileSystem`, `MessageEvent.messageEvent` and
`MessageEvent.t`. The last two and `WebSocket.messageEvent` all resolve to
`WebSocketsTypes.messageEvent`.

Module aliases are additional spellings, not additional definitions. Test
`.Types` under `Geolocation`, `WebMIDI`, `History`, `MediaSession`,
`PictureInPicture`, `Notification`, `Permissions`, `ResizeObserver`,
`Performance` and `ServiceWorker`, plus `MediaSession.MediaMetadata.t`.
Do not assume a module omitted from `sources.public` is inaccessible:
60 of the 137 candidates are defined in such modules and were reachable
from the installed package.

### Values that should remain constructible

Classify by what the value represents, not by mutability, the name `t`, or
whether an API returns it. A real `MutationRecord` is an interface instance;
`mutationObserverInit` is a dictionary. `NodeFilter.t` is a caller-provided
callback dictionary. `MessageEvent.t` is native, but both forms of its
initializer are data. Keep `FileTypes.readableWritablePair`, `Request.requestInit`,
`Response.responseInit`, constraint sets, descriptors, settings and
options constructible, even when a field holds a native object.

The 28 other structural values include SafeFetch's three result/error records,
`cryptoKeyPair`, `computedEffectTiming`, `canvasContext2DAttributes`,
`lockInfo`, `lockManagerSnapshot`, `videoFrameCallbackMetadata`, the three
media capability `*Info` records, `mediaTrackSupportedConstraints`,
`mediaTrackCapabilities` and `mediaTrackSettings` in both Media and WebAudio,
`mediaSessionActionDetails`, both push subscription JSON records,
`idbDatabaseInfo`, `storageEstimate`, `audioTimestamp` and `navigationPreloadState`.
The remaining four are `uLongRange` and `doubleRange` in both Media and WebAudio.
The Media pair describes `getCapabilities()` output, not input constraints.
The WebAudio pair is unused; even its capabilities record names the Media types.
Keeping the container public does not make its native fields constructible.

## Proposed PR order

Each row is a review boundary, not a requirement to stack unrelated PRs.
Names without a module prefix are local to the indicated family. Include the
corresponding views above. Work through one family at a time; use the first PR
to agree on the recurring tests before expanding.

| Order                                | Open definitions | Scope and checks                                                                                                                                                                                                                                                                                                                          |
| ------------------------------------ | ---------------: | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1. Visual viewport                   |                1 | `VisualViewportTypes.visualViewport`. Prove the backing-copy failure, `Window.visualViewport` null handling, width read, and `asEventTarget` identity with Window alone.                                                                                                                                                                  |
| 2. Observer entries                  |                4 | `intersectionObserverEntry`, `mutationRecord`, `resizeObserverEntry`, `resizeObserverSize`. Keep all three option records public. Test real callback payloads, including `ResizeObserver.Types`.                                                                                                                                          |
| 3. Device and Navigator              |                7 | `gamepadButton`, `gamepad`, `geolocationPositionError`, `lock`, `midiAccess`; `credential`, `permissionStatus`. Check narrow Device builds, permission descriptors and the MIDI re-export.                                                                                                                                                |
| 4. File entries, Crypto, Performance |                3 | Independent one-type changes: `fileSystem`, `cryptoKey`, `performanceMeasure`. Check recursive file entry results, key vs. key-pair data, and the `Performance.Types` path.                                                                                                                                                               |
| 5. Workers and Messaging             |                5 | `client`, `windowClient`; `notificationEvent`, `pushSubscriptionOptions`, `webSocket`. Keep `pushSubscriptionOptionsInit` distinct. Check service worker aliases and inherited event access. Defer generic messages.                                                                                                                      |
| 6. Browser state                     |                2 | `HistoryTypes.history`, `Location.t`. Exercise writable properties without navigating away from the test document. Check `History.Types`.                                                                                                                                                                                                 |
| 7. Animation and CSS                 |                7 | `Animation.t`, `fontFace`, `CSSStyleDeclaration.t`, `MediaList.t`, `StyleSheet.t`, `cssStyleSheet`, `cssRule`. Keep timing/font dictionaries open; check recursive sheet/rule references and `asStyleSheet`.                                                                                                                              |
| 8. Canvas and drag data              |                6 | `offscreenCanvas`, `offscreenCanvasRenderingContext2D`, both WebGL contexts, `textMetrics`; `DataTransfer.t` **and** its UIEvents re-export. Check context options and existing union projections.                                                                                                                                        |
| 9. WebVTT                            |                4 | `textTrack`, `textTrackCue`, `VTTCue.t`, `VTTRegion.t`. Verify `asTextTrackCue`, `classify`, live lists and optional writes. Budget for the largest increase in warning 111 sites.                                                                                                                                                        |
| 10. Other media                      |               10 | `DomHTMLMediaElement.t`, `HTMLVideoElement.t`, `HTMLTrackElement.t`, `mediaStreamTrack`, `mediaMetadata`, `mediaSession`, `pictureInPictureWindow`, `VideoPlaybackQuality.t`, `speechSynthesisVoice`, `speechSynthesisUtterance`. Check the already-private audio subtype, capture constraints, metadata initializer and session aliases. |
| 11. Web Audio                        |               19 | Protect `audioNode`, `audioDestinationNode`, `audioListener`, `audioParam`, `audioScheduledSourceNode` and the 14 nodes below together. Check `asAudioNode` and scheduled sources, including types that duplicate fields instead of spreading. Keep all node options public.                                                              |
| 12. Streams                          |                2 | `FileTypes.readableStream` and `writableStream`. Resolve inference policy below first. Preserve reader/writer chunk types, `asWritableStream` and File-only builds.                                                                                                                                                                       |
| 13. Generic messages                 |                1 | `WebSocketsTypes.messageEvent`. Test both alias chains, default null, typed payloads and ambiguous payloads. Keep `asEvent` and both initializer forms.                                                                                                                                                                                   |
| 14. IndexedDB                        |                4 | `idbRequest`, `idbOpenDBRequest`, `idbObjectStore`, `idbIndex`. Check `idbRequest<idbDatabase>` inheritance, typed results and transaction options.                                                                                                                                                                                       |
| 15. Core DOM and DOMPlatform         |                7 | `domException`, `domStringList`, `domTokenList`, `userActivation`, `barProp`, `screen`, `validityState`. Keep `validityStateFlags` public; verify narrow DOMPlatform consumers.                                                                                                                                                           |
| 16. DOMNodes                         |                7 | `AbstractRange.t`, `Attr.t`, `CDATASection.t`, `CharacterData.t`, `DOMImplementation.documentType`, `ProcessingInstruction.t`, `TreeWalker.t`. Check `StaticRange`, `Range.asAbstractRange`, text/comment descendants and caller-supplied `NodeFilter.t`.                                                                                 |
| 17. HTML and SVG leaves              |               39 | 35 open HTML definitions and `SVGElement.t`, `svgAnimatedString`, `svgAnimatedLength`, `svgImageElement`. Split HTML by forms, embedded resources and remaining elements. Check `asHTMLElement`, `asElement`, `asSVGElement` before changing base records.                                                                                |
| 18. DOMTree bases                    |                9 | The nine `DOMTree` records in the private-view table. Make the coercion decision below first. Exercise DOMNodes, HTML, Canvas, Media, SVG, traversal and collection conversions together.                                                                                                                                                 |

The HTML set consists of `HTML` + the following names + `Element.t`:
Anchor, Area, Base, Button, Data, Dialog, Embed, FieldSet, Head, IFrame,
Image, Input, Label, Link, Map, Meta, Meter, OList, Object, OptGroup, Option,
Output, Progress, Script, Select, Source, Style, TableCell, Table, Template,
TextArea, Time, Title and Unknown, plus `HTMLOptionsCollection.t`.
Anchor, Area, Embed, Head, Image and Script duplicate fields rather than
spreading the base. A search for `...DOMTree.htmlElement` alone misses them.

The 14 remaining Web Audio nodes are `biquadFilterNode`, `audioBufferSourceNode`,
`channelMergerNode`, `channelSplitterNode`, `constantSourceNode`, `convolverNode`,
`delayNode`, `dynamicsCompressorNode`, `gainNode`, `iirFilterNode`, `oscillatorNode`,
`pannerNode`, `analyserNode` and `waveShaperNode`.

## Decisions before the higher-risk batches

**Protect concrete descendants before or with their parents.** A packed
consumer could spread an open `gainNode` and pass the copy through
`GainNode.asAudioNode` even after both `WebAudioTypes.audioNode` and
`AudioNode.t` were private. This requires no custom functor. Protecting
`gainNode` rejected the copy while the upcast of an existing gain node
still compiled. Keep batch 11 together, or land concrete nodes first,
then scheduled-source and audio-node bases. Apply the same rule when
splitting other batches that expose typed identity conversions.

**Preserve native relationships that lack helpers.** In separate installed
package probes, the following direct `:>` conversions compiled on the
baseline but failed when their targets became private. Add narrow, typed
identity conversions in the indicated batch, not general structural casts.
The helper names below are proposals, not current API.

- **5 — Workers:** `windowClient` to `client`. Provide `Clients.asClient`
  and test the non-null result of `Clients.openWindow`.
- **16 — DOMNodes:** `ProcessingInstruction.t` and `CDATASection.t` to
  `CharacterData.t`. Provide `asCharacterData` on each. `Text` and `Comment`
  already inherit that helper; merely spreading their fields does not inherit it.
- **17–18 — SVG:** `SVGElement.svgImageElement` to `SVGElement.t` and
  `DOMTree.element`. Provide `SVGElement.fromImage` and compose it with
  `SVGElement.asElement` for the second target.

All four proposed helpers compiled in a disposable package with private
parents and children. Require positive packed consumers for these paths
and negative tests for fabricated children in the corresponding PRs.
In contrast, **14 — IndexedDB:** `idbOpenDBRequest :> idbRequest<idbDatabase>`
already fails on the baseline. Do not count this as a lost conversion or
add a helper just for this migration. Test the concrete `IDBFactory.open_`
return type and its `idbDatabase` result after success instead.

**Prefer explicit upcasts over preserving structural `:>` into a private
parent.** `DOMTree.htmlElement` has 53 direct record spreads, including the
pilot canvas. Private parents still permit type-level spreading. The problem is
value coercion into those parents. The trial rejected these existing uses:

- `tests/browser/NativeAPI__test.res:25`: `canvas :> WebAPI.HTMLElement.t`.
  Keep the pilot test until the parent changes. Then assert identity through
  `HTMLCanvasElement.asHTMLElement` and `HTMLElement.asElement` and add an
  explicit negative coercion case.
- `tests/browser/TraversalAndMessageEvent__test.res:26,34`: use
  `Element.asNode` for both traversal roots instead of `root :> DOMTree.node`.

Both explicit conversions compiled in the trial. There is no `:>` use in
production `src/`. The packed Response-to-public-shape example goes in the
opposite direction and is not a reason to open a native target.

**Decide whether explicit type context is acceptable for unconstrained
generic results.** This is a hard type error, not warning 111. With private
stream records, unannotated top-level `ReadableStream.make()`,
`WritableStream.make()` and `ReadableStream.fromUnderlyingSource(source)`
failed to generalize. Even `underlyingSource<string>` loses its parameter
through its `unknown` alias. Explicit stream result types worked. A concrete
string message inferred correctly; unconstrained raw, null and option payloads
needed context in the browser fixture. Prefer typed results and payloads over
casts or weakening the record. Do not infer a stream or event failure for
every generic: test IndexedDB separately. `DOM.nodeList` and
`DOMTree.htmlCollection` are already private.

**Treat empty records separately.** All 81 named paths for 48 zero-field
definitions accepted `{}`, including 39 private definitions. Nine definitions
are public: `DOM.fragmentDirective`, `DOMTree.customStateSet`,
`DOMImplementation.xmlDocument`, `WebMidiTypes.midiInputMap`,
`WebMidiTypes.midiOutputMap`, `PerformanceTypes.eventCounts`,
`SVGElement.svgAnimatedPreserveAspectRatio`, `WebAudioTypes.audioWorklet` and
`WebAudioTypes.audioParamMap`.

The 39 private definitions that also accepted `{}` are:

- **DOM and CSS:** `DOM.document`, `DOM.window`, `DOM.customElementRegistry`,
  `DOM.eventTarget`, `DOM.offscreenRenderingContext`, `DOM.domRectList`,
  `DOM.caretPosition`, `DOMImplementation.t`, `DOMStringMap.t`, `XPathExpression.t`,
  `CSSStyleValue.t`, `AnimationEffect.t`, `ResizeObserverTypes.resizeObserver`.
- **Drawing and media:** `CanvasTypes.canvasGradient`, `CanvasTypes.canvasPattern`,
  `CanvasTypes.path2D`, `SVGElement.svgLength`, `BaseEncryptedMediaExtensions.mediaKeys`,
  `MediaCapabilitiesTypes.mediaCapabilities`, `MediaCaptureAndStreamsTypes.mediaDevices`,
  `WebAudioTypes.worklet`, `WebAudioTypes.periodicWave`.
- **Data and workers:** `FetchTypes.headers`, `FormData.t`,
  `FileAndDirectoryEntriesTypes.fileSystemDirectoryReader`, `CacheTypes.cache`,
  `CacheTypes.cacheStorage`, `IndexedDbTypes.idbFactory`, `StorageTypes.storageManager`,
  `ChannelMessagingTypes.messagePort`, `ServiceWorkerTypes.navigationPreloadManager`.
- **Device and platform services:** `GamepadTypes.gamepadHapticActuator`,
  `GeolocationTypes.geolocation`, `ScreenWakeLockTypes.wakeLock`,
  `WebLocksTypes.lockManager`, `ClipboardTypes.clipboard`,
  `CredentialManagementTypes.credentialsContainer`, `PermissionsTypes.permissions`,
  `WebCryptoTypes.subtleCrypto`.

Five are empty only after spreading: `xmlDocument`, `mediaDevices`,
`messagePort`, `clipboard`, `audioWorklet`. A separate experiment should
compare an abstract handle for a leaf such as Headers with a shared base such
as EventTarget, which has 34 direct spreads. Do not replace shared bases
blindly or claim `private {}` protects them.

## Evidence and repeatability

This is a snapshot, not a generated API or a new CI requirement.

1. Build with `npm run build`. Enumerate the 36 `src/` feature directories
   from `rescript.json` (341 modules, preferring `SafeFetch.resi`). Compare
   source declarations with `rescript-tools doc` as used by `docs/llm.js`.
   Count recursive `and` declarations, `DOM.EventListener`'s two nested
   option records and the `Node.Impl` options declaration once. Exclude 73
   additional included copies of `getRootNodeOptions`. Resolve re-exports
   and aliases transitively; use expanded fields, not braces, for emptiness.
   Abstract handles, variants and inline payloads are outside the count.
2. `npm pack`, install the tarball with the pinned compiler in a disposable
   consumer and compile one module per path with `rescript build --prod`.
   For a type `T` with a required field `f`, test
   `let copy = (x: T): T => {...x, f: x.f}`. Use `let value: T = {}`
   for fieldless or all-optional types. Instantiate generic parameters with
   concrete types. Repeat in a second disposable install with only the 152
   privacy markers added. Check each diagnostic, not just the build exit.
3. For each candidate definition, also construct a fresh literal from all
   required fields of an existing instance and try `:>` from a distinct
   record declared with `...T`. For mixed-privacy views, first bind the
   spread to the backing type, then assign that binding to the public view.

| Packed consumer probe                      | Merged baseline                                                         | Disposable trial                     |
| ------------------------------------------ | ----------------------------------------------------------------------- | ------------------------------------ |
| 676 named paths                            | 456 compiled; 220 privacy rejections                                    | 297 compiled; 379 privacy rejections |
| 72 additional paths through module aliases | 50 compiled; 22 privacy rejections                                      | 37 compiled; 35 privacy rejections   |
| 137 candidate literals                     | 137 compiled                                                            | 137 privacy rejections               |
| 137 matching-shape coercions               | 133 compiled; four generic shapes were already rejected as non-subtypes | 137 privacy rejections               |
| 15 indirect backing copies                 | 15 compiled                                                             | 15 privacy rejections                |

The 297 remaining successes are 216 structural data paths and 81 empty
paths. The isolated Window-only test also passed normal nullable reads and
`asEventTarget` after changing just the viewport definition. A clean compile
of the repository fixtures in a disposable copy succeeded after adapting the
two DOM conversions and adding stream and message type context. It emitted
44 warning 111 diagnostics versus seven on the baseline. These were compile
experiments, **not** runtime verification of a migrated package.

For each future PR, run the packed checks with just its public features,
verify literals, spreads, coercions, alias paths and valid dictionaries,
and exercise real native objects in Node or Chromium as applicable. Check
normal and warnings-as-errors builds separately. Do not suppress warnings
in the library or introduce wrappers. Keep the generic receiver boundary
in [#417](https://github.com/rescript-lang/experimental-rescript-webapi/issues/417)
separate. This inventory does not authorize changing the package or closing #403.
