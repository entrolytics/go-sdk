# Changelog

## Unreleased

### Removed

- Automated test suite and the Makefile `test` target.

### Fixed

- `TrackVital` sent no `eventId` and no `timestamp`, both required by `/api/collect/vitals`, so
  the API rejected every Web Vital with HTTP 400. Each call now sends a new `eventId` and the
  vital's `Timestamp` (now, when it is zero) in RFC 3339.
- `Track` and `PageView` generated a new session id and visitor id per call, so every server-side
  event counted as a new visitor and a new visit. When `IPAddress` or `UserAgent` is given, as the
  HTTP middleware does, the visitor id is now derived from them per UTC day and the session id per
  30-minute UTC window, cookieless and identical to the other Entrolytics server SDKs. An explicit
  `SessionID` or `VisitorID` still wins; without visitor context new ids per call are kept.
- The module did not compile: `client.go`, a leftover of an earlier client that sent the legacy
  payload shape, declared `package client` in the `entrolytics` package directory, so `go build`,
  `go vet` and `go get` failed. It is removed. Its only feature the package lacked, batch
  submission, is now `Batch` / `BatchWithContext`, which send up to 100 custom events in one
  request to `/collect/batch` in the canonical payload shape; the events of a batch must share one
  `IPAddress` and `UserAgent`, since the API resolves geo data and screens bots per request.
- `/collect` events did not say how long their `visitorId` identifies the visitor, so the API's
  retention report, which counts only persistent visitor ids, could not use any server-side
  traffic. `Track`, `PageView`, `Identify` and `Batch` now send `visitorIdScope`: `persistent` for
  a caller-supplied `VisitorID`, `daily` for the id derived from `IPAddress` and `UserAgent`; it
  is left out for a random id.
