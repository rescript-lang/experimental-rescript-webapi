# Changelog

This file records user-visible changes. Alpha releases may contain breaking changes, and
changes may occur between alpha versions. Version numbers and publication-channel instructions
are maintained by the release workflow; see the [alpha release readiness tracker](https://github.com/rescript-lang/experimental-rescript-webapi/issues/382).

## 1.0.0-alpha.1 (candidate)

Planned first release in the `1.0.0-alpha.N` series. ReScript `13.0.0-alpha.7` is the tested
compiler baseline. This alpha is not a stable API; review the migration notes below before
upgrading from earlier prereleases. The release workflow is the source of truth for actual
versioning and publication.

### WebVTT

- Create and edit native cues with `VTTCue.make`, pass them to tracks with
  `VTTCue.asTextTrackCue`, and narrow base cues with `VTTCue.classify`.
  `TextTrackList` and `TextTrackCueList` both expose `get` for indexed access
  and `asArrayLike` for a live view without copying the list.

### Native records

- `URL.t` (including `URL.Types.url`) and `HTMLCanvasElement.t` are private
  records. Create URLs with `URL.make` and obtain canvases from the DOM.
  Direct writes update native properties and trigger [warning 111](https://rescript-lang.github.io/experimental-rescript-webapi/#warning-111-on-native-property-writes)
  on ReScript `13.0.0-alpha.7`.

### Migration notes

- `ReadableStream.getReader` and `WritableStream.getWriter` now return distinct,
  opaque native handle identities that preserve their stream chunk type. The
  reader identity intentionally covers both default and BYOB acquisition; no
  default-reader-only operations are implied by that common handle. Code that
  previously assigned these results to `unknown`-based aliases must use the
  returned handle type. `FileSystemWritableFileStream.getWriter` and `asWritableStream`
  now infer `unknown` for the chunk type instead of accepting a caller-selected type.

- `MessageEvent.make` now represents its native default `data` as null and cannot infer a
  caller-selected payload when data is omitted. For constructed payloads, migrate
  `MessageEvent.make(~type_, ~eventInitDict={data: payload})` to
  `MessageEvent.fromData(~type_, ~eventInitDict={data: payload})`; `fromData` requires `data` and
  returns nullable data (`Null.t<'data>`): the native constructor converts an explicitly supplied
  undefined value to null, including values such as `None` and `()`. Handle null before using the
  payload. For example, use `MessageEvent.make(~type_="message")`
  for a default-null event, and `MessageEvent.fromData(~type_="message", ~eventInitDict={data: "hi"})`
  for a string event. Optional metadata remains supported in both forms.
- `NodeFilter.t` is now caller-constructible as `{acceptNode: node => int}`. Supply that dictionary
  directly to `Document.createTreeWalker` or `Document.createNodeIterator`; filter arguments and
  traversal return values remain nullable native identities.

- Offscreen rendering-context identities are now opaque and canonical across `DOM` and
  `CanvasTypes`; `CanvasTypes.offscreenRenderingContext` aliases `DOM.offscreenRenderingContext`.
  `Performance.getEntries`, `getEntriesByType`, and `getEntriesByName` return arrays of
  `PerformanceEntry.t` rather than `unknown`. `Navigator.requestMediaKeySystemAccess` now returns
  the concrete media-key access promise instead of a caller-selected generic promise; callers
  should chain to `MediaKeySystemAccess` operations directly. Native promise rejection behavior
  is unchanged, and no CDM negotiation capability is implied.

- `FillStyle.toString`, `toCanvasGradient`, and `toCanvasPattern` now return options, and
  `IntersectionObserverRoot.toElement` and `toDocument` return options. Handle `None` before using
  a projected value. Their decoders return options of the existing supported variants, leaving
  unrecognized values unclassified. They recognize supported values in the current realm only and
  do not validate foreign-realm native objects. The corresponding `unsafeTo*` helpers provide
  unchecked identity conversions for callers that already know the runtime type; prefer the
  checked projections unless that precondition is guaranteed.

- The minimum supported ReScript compiler is now `13.0.0-alpha.7` (peer range
  `>=13.0.0-alpha.7 <13.0.0`). Coercing a different type into a private record is now rejected
  by the compiler; use supported conversion helpers for native derived-to-base conversions.
  This does not make all native records package-wide private. Typed arrays now have distinct
  types: use their specific module operations, or explicitly upcast to `TypedArray.t` when a
  binding requires the generic type.
- ReScript `13.0.0-alpha.7` no longer supports Intel Macs (`darwin-x64`). This package's new
  compiler minimum therefore also excludes native compilation on Intel Macs.
- WebSocket sends and worker `Request` fetches now preserve their native receiver (`this`) rather
  than calling receiver-bound methods unbound.
- `WebAPI.Request.bytes`, `WebAPI.Response.bytes`, `WebAPI.Blob.bytes`,
  `WebAPI.Blob.stream`, and `WebAPI.SafeFetch.bytes` expose
  native `Uint8Array.t` values or chunks instead of `array<int>`. Use the typed-array API
  directly; the bytes are not copied into a ReScript integer array. `SafeFetch.bytes` keeps its
  existing result and response wrapper; only the byte payload changes.
- `BodyInit.fromReadableStream` and `Response.fromReadableStream` now require
  `ReadableStream.t<Uint8Array.t>` input. These HTTP-body adapters accept byte chunks, not arbitrary
  or string chunks; `ReadableStream` itself remains generic for other uses.
- `ResizeObserver` callbacks now receive `(entries, observer)` as two arguments rather than a
  curried callback.
- Web Audio analyser float buffers, `AudioBuffer` channel and copy APIs, and Biquad/IIR filter
  frequency-response buffers use `Float32Array.t`; analyser byte buffers use `Uint8Array.t`.
  `DOMMatrix` and `DOMMatrixReadOnly` Float32 conversions also use `Float32Array.t`. Use native
  typed-array values rather than ordinary ReScript arrays for these calls.
- `Element.closest` returns `Null.t<DOMTree.element>` and is no longer polymorphic. Narrow the
  result with the relevant public classifier when a more specific HTML interface is required.
- WebCrypto signatures now reflect native results: `sign` and `digest` return `ArrayBuffer.t`,
  `verify` returns `bool`, `deriveKey` returns `WebAPI.SubtleCrypto.cryptoKey`, and `deriveBits`
  and `wrapKey` return `ArrayBuffer.t`. Key and algorithm support types are available through
  `WebAPI.SubtleCrypto`. Use `algorithmString` for a native algorithm name and `algorithmObject`
  for parameter dictionaries such as AES-GCM's `iv` and `tagLength`; the object helper preserves
  typed-array values rather than copying them into a closed algorithm-name variant.
- Generic `SubtleCrypto.generateKey` and `generateKey2` now return `unknown` because the result
  depends on the algorithm. Use `generateKeySymmetric` for HMAC keys
  (`SubtleCrypto.cryptoKey`) or `generateEcdsaKeyPair` for ECDSA pairs
  (`SubtleCrypto.cryptoKeyPair`). Generic `exportKey` also returns `unknown`; use
  `exportKeyBinary` for `Raw`, `Pkcs8`, or `Spki` formats (`ArrayBuffer.t`), and
  `exportKeyJwk` for `Jwk` format (`JSON.t`).
- Removed string overload for `Window.setInterval` because it runs a string as code.
- Removed string overload for `DomGlobal.setInterval` because it runs a string as code.
- Removed `ReadableStream` overload `Navigator.sendBeacon` because beacons cannot send streams.
  Renamed remaining overloads after the type they take.
- Removed string overload `SubtleCrypto.deriveBits2` because it cannot represent a valid derivation
  algorithm (use `deriveBits` with `algorithmObject`).
- Removed both arguments from `Document.open_` because they are obsolete and have no effect.
- Renamed `Performance.measure2` to `measureWithOptions`, removed `~endMark` because passing it with
  non-empty options throws.
- Renamed `~startOrMeasureOptions` to `~startMark` in `Performance.measure` because it only takes a
  mark name.
- Removed `Versionchange` from the `~mode` values accepted by `IDBDatabase.transaction` and
  `transaction2` because passing it throws.
- `DOMTree.element` no longer exposes a generic `className`. Specific HTML interfaces retain a
  string `className`; `SVGElement.t.className` is `SVGElement.svgAnimatedString` with
  `baseVal` and `animVal`.
- `CustomElementRegistry.define` takes a `DOM.customElementConstructor`; it does not take an
  element instance.
- Request destination, referrer-policy, and media `canPlayType` result types now include `Empty`
  for native empty-string values. `HTMLCanvasElement.toBlob` callbacks receive a
  `Null.t<WebAPI.Blob.t>` because the browser can return null (including for a zero-sized
  canvas). An `ifAvailable` Web Locks callback receives a nullable lock when the lock is
  unavailable. `IDBFactory.deleteDatabase` has an operation-specific `unit` result because the
  browser's successful result is `undefined`, not a database.
- `WebAPI.Notification.t` no longer contains a static permission field. Read that value through
  `WebAPI.Notification.permission`.

For the intended installation, compiler range, runtime/browser checks, and known limitations,
see the [project status](https://rescript-lang.github.io/experimental-rescript-webapi/project-status/)
and [API surface guide](https://rescript-lang.github.io/experimental-rescript-webapi/api-surface/).
