# ietf-rfc-1035

An independent implementation of IETF RFC 1035. Not affiliated with, endorsed by or certified by the IETF.

Domain model for RFC 1035, Domain Names - Implementation and Specification: IETF.RFC.1035.Domain and its Labels (the section 2.3.1 preferred syntax through init(_:), arbitrary section 3.1 octets through Label(octets:) with the section 5.1 escaping in rawValue), Message, Header, Question, ResourceRecord with its typed Data (A, NS...

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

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

## Later documents

- Follows RFC 1101: Section 3 of RFC 1101 adds a convention for naming IP networks with PTR and A records, which a caller can build from the records this package already has.
- Follows RFC 1183: RFC 1183 adds the optional record types AFSDB, RP, X25, ISDN and RT (sections 1 to 3); the package carries unknown types as opaque bytes.
- Follows RFC 1706: Section 5 of RFC 1706 defines the optional NSAP record; the package carries unknown types as opaque bytes.
- Follows RFC 1876: Section 2 of RFC 1876 defines the optional LOC record; the package carries unknown types as opaque bytes.
- Follows RFC 1982: Section 7 of RFC 1982 says how to compare SOA serial numbers; this package reads and writes the serial and does not compare serials.
- Follows RFC 1995: Section 3 of RFC 1995 defines incremental zone transfer (IXFR), an optional operation that this package need not have.
- Follows RFC 1996: Section 3 of RFC 1996 defines NOTIFY, an optional operation; the package's opcode type accepts any value.
- Follows RFC 2136: Section 2 of RFC 2136 defines dynamic UPDATE, an optional operation; this package need not decode its empty-data records.
- Follows RFC 2181: Section 11 of RFC 2181 lets a label hold any bytes and limits a name to 255 octets, which the package counts as octets and not as escaped text; the TTL rule of its section 8 was replaced by section 4 of RFC 8767.
- Follows RFC 2308: Section 4 of RFC 2308 makes the SOA minimum field the TTL of negative answers; this package reads and writes the field and caches nothing.
- Follows RFC 3007: RFC 3007 says how dynamic updates are secured (section 3); this package implements no dynamic update.
- Follows RFC 3425: Section 3 of RFC 3425 retires the inverse query; the package only names opcode 1 and performs no inverse query, and a receiver still needs the number to refuse it.
- Follows RFC 4033: RFC 4033 introduces DNSSEC, an extension whose signing and validation this package does not implement (section 3).
- Follows RFC 4034: RFC 4034 adds the DNSSEC record types (sections 2 to 5), which are optional; the package carries them as opaque bytes.
- Follows RFC 4035: Section 3.2 of RFC 4035 uses the AD and CD header bits, which the package reads and writes as the options authenticData and checkingDisabled.
- Follows RFC 4343: Section 3 of RFC 4343 requires names to match without regard to ASCII case, which the package already does for labels and domains.
- Follows RFC 5936: Section 2 of RFC 5936 redefines zone transfer; this package encodes single messages and transfers no zones.
- Follows RFC 6604: Section 3 of RFC 6604 says which response code a server sets after following CNAMEs; this package resolves no names.
- Follows RFC 6891: Section 6 of RFC 6891 defines EDNS(0), an optional extension; the package keeps an OPT record as opaque data and rejects the retired extended label bits.
- Follows RFC 7766: RFC 7766 changes how DNS runs over TCP (sections 5 to 8); this package has no transport.
- Follows RFC 8482: Section 4 of RFC 8482 lets a server answer an ANY query with less data; this package only encodes and decodes messages.
- Follows RFC 8490: Section 5 of RFC 8490 defines DNS Stateful Operations, an optional operation with its own message body that this package need not have.
- Follows RFC 8767: Section 4 of RFC 8767 makes the TTL an unsigned 32-bit number that caches should cap; the package already reads it unsigned and caches nothing.
- Follows RFC 8945: Section 4 of RFC 8945 defines the optional TSIG record for signing messages, which this package need not have.
- Follows RFC 9619: Section 4 of RFC 9619 allows at most one question in a message with opcode 0; the package refuses a second one both when a message is built and when it is decoded.
