# ietf-rfc-1035

An independent implementation of IETF RFC 1035. Not affiliated with, endorsed by or certified by the IETF.

Domain model for RFC 1035, Domain Names - Implementation and Specification: IETF.RFC.1035.Domain and its Labels (the section 2.3.1 preferred syntax through init(_:), arbitrary section 3.1 octets through Label(octets:) with the section 5.1 escaping in rawValue), Message, Header, Question, ResourceRecord with its typed Data (A, NS...

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-1035", branch: "main")`
- `.product(name: "IETF RFC 1035", package: "ietf-rfc-1035")`
- `.product(name: "IETF RFC 1035 Foundation Integration", package: "ietf-rfc-1035")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 1035` (library)
- `IETF RFC 1035 Foundation Integration` (library)

## Traits

- `Coder`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_1035

- `IETF.RFC.1035` (enum)
- `IETF.RFC.1035.CharacterString` (struct)
- `IETF.RFC.1035.CharacterString.Error` (enum)
- `IETF.RFC.1035.Domain` (struct)
- `IETF.RFC.1035.Domain.Coder` (struct)
- `IETF.RFC.1035.Domain.Coder.Failure` (typealias)
- `IETF.RFC.1035.Domain.Coder.Output` (typealias)
- `IETF.RFC.1035.Domain.Error` (enum)
- `IETF.RFC.1035.Domain.Label` (struct)
- `IETF.RFC.1035.Domain.Label.Coder` (struct)
- `IETF.RFC.1035.Domain.Label.Coder.Failure` (typealias)
- `IETF.RFC.1035.Domain.Label.Coder.Output` (typealias)
- `IETF.RFC.1035.Domain.Label.Error` (enum)
- `IETF.RFC.1035.Domain.Limits` (enum)
- `IETF.RFC.1035.Message` (struct)
- `IETF.RFC.1035.Message.Coder` (struct)
- `IETF.RFC.1035.Message.Coder.Failure` (typealias)
- `IETF.RFC.1035.Message.Coder.Output` (typealias)
- `IETF.RFC.1035.Message.Error` (enum)
- `IETF.RFC.1035.Message.Failure` (enum)
- `IETF.RFC.1035.Message.Header` (struct)
- `IETF.RFC.1035.Message.Header.Kind` (enum)
- `IETF.RFC.1035.Message.Header.Opcode` (struct)
- `IETF.RFC.1035.Message.Header.Options` (struct)
- `IETF.RFC.1035.Message.Header.Rcode` (struct)
- `IETF.RFC.1035.Question` (struct)
- `IETF.RFC.1035.RecordClass` (struct)
- `IETF.RFC.1035.RecordType` (struct)
- `IETF.RFC.1035.ResourceRecord` (struct)
- `IETF.RFC.1035.ResourceRecord.A` (struct)
- `IETF.RFC.1035.ResourceRecord.A.Error` (enum)
- `IETF.RFC.1035.ResourceRecord.Data` (enum)
- `IETF.RFC.1035.ResourceRecord.Error` (enum)
- `IETF.RFC.1035.ResourceRecord.SOA` (struct)
