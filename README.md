# ietf-rfc-7515

An independent implementation of IETF RFC 7515. Not affiliated with, endorsed by or certified by the IETF.

RFC 7515: JSON Web Signature.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-7515", branch: "main")`
- `.product(name: "IETF RFC 7515", package: "ietf-rfc-7515")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 7515` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_7515

- `IETF.RFC.7515` (enum)
- `IETF.RFC.7515.Error` (enum)
- `IETF.RFC.7515.Error.Part` (enum)
- `IETF.RFC.7515.Header` (struct)
- `IETF.RFC.7515.JWS` (struct)
