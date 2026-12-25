# ietf-rfc-6266

RFC 6266: the response header field `Content-Disposition` of HTTP, which says whether a response is shown or saved and under which file name, such as `attachment; filename="EURO rates"; filename*=UTF-8''%E2%82%AC%20rates`.

It prefers `filename*` when a field holds both names. It writes both when plain ASCII cannot carry the name safely.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-6266", branch: "main")`
- `.product(name: "IETF RFC 6266", package: "ietf-rfc-6266")`

## Products

- `IETF RFC 6266` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27
