import Byte
import IETF_RFC_1035
import Testing

@Suite
struct `IETF.RFC.1035.Domain Tests` {
    private typealias Domain = IETF.RFC.`1035`.Domain

    private static let octets63 = String(repeating: "a", count: 63)

    private static let octets61 = String(repeating: "a", count: 61)

    private static let longest = [octets63, octets63, octets63, octets61].joined(separator: ".")

    @Test
    func `a name of 255 octets, its length octets and the root counted, is the longest`() throws {
        let name = Self.longest
        #expect(name.utf8.count == 253)
        #expect(try Domain(name).labels.count == 4)
        #expect(try Domain(name + ".").labels.count == 4)
        #expect(throws: Domain.Error.tooLong(256)) { try Domain(name + "a") }
        #expect(throws: Domain.Error.tooLong(256)) { try Domain(ascii: [Byte](utf8: name + "a")) }

        let labels = try Domain(name).labels
        #expect(try Domain(labels: labels).name == name)
        #expect(throws: Domain.Error.tooLong(257)) {
            try Domain(labels: labels + [Domain.Label("b")])
        }
    }

    @Test
    func `RFC 2181 section 11: the limit of a name counts octets, not the text of their escapes`() throws {
        let binary = try Domain.Label(octets: [Byte](repeating: Byte(bitPattern: 0xFF), count: 63))
        let last = try Domain.Label(octets: [Byte](repeating: Byte(bitPattern: 0x00), count: 61))
        let name = try Domain(labels: [binary, binary, binary, last])
        #expect(name.labels.map(\.octets.count) == [63, 63, 63, 61])
        #expect(throws: Domain.Error.tooLong(256)) {
            try Domain(labels: [binary, binary, binary, Domain.Label(octets: last.octets + [Byte(bitPattern: 0x00)])])
        }

        let parent = try Domain(labels: [binary, binary, binary])
        #expect(try parent.addingSubdomain(Self.octets61).labels.count == 4)
        #expect(throws: Domain.Error.tooLong(256)) { try parent.addingSubdomain(Self.octets61 + "a") }
    }

    @Test
    func `RFC 4343 section 3: only the case of ASCII letters is ignored beside a text`() throws {
        let domain = try Domain("k.com")
        #expect(domain == "K.COM")
        #expect(!(domain == "\u{212A}.com"))
        #expect(!(domain == "k.co"))

        let label = try Domain.Label("k")
        #expect(label == "K")
        #expect("K" == label)
        #expect(!(label == "\u{212A}"))
        #expect(!("\u{212A}" == label))
    }

    @Test
    func `a name of 127 labels has the most`() throws {
        let labels = try [Domain.Label](repeating: Domain.Label("a"), count: 127)
        let name = labels.map(\.rawValue).joined(separator: ".")
        #expect(try Domain(name).labels.count == 127)
        #expect(try Domain(labels: labels).name == name)
        #expect(throws: Domain.Error.tooManyLabels) {
            try Domain(labels: labels + [Domain.Label("a")])
        }
    }

    @Test
    func `periods beside each other or at an end leave no label`() throws {
        #expect(try Domain("example.com.").labels.map(\.rawValue) == ["example", "com"])
        #expect(try Domain(".example..com").labels.map(\.rawValue) == ["example", "com"])
        #expect(throws: Domain.Error.empty) { try Domain("..") }
    }

    @Test
    func `the bytes of a name read as its text does`() throws {
        let domain = try Domain(ascii: [Byte](utf8: "www.example.com"))
        #expect(domain.name == "www.example.com")
        #expect(domain.labels.map(\.rawValue) == ["www", "example", "com"])
        #expect(throws: Domain.Error.invalidLabel(.endsWithHyphen("b-"))) {
            try Domain(ascii: [Byte](utf8: "a.b-.c"))
        }
    }

    @Test
    func `names that differ are not equal`() throws {
        let domain = try Domain("example.com")
        #expect(try domain != Domain("example.org"))
        #expect(!(domain == "example.org"))
        #expect(domain == "EXAMPLE.com")
    }

    @Test
    func `a name of one label has a top level and nothing below it`() throws {
        let domain = try Domain("com")
        #expect(domain.tld == domain.labels.first)
        #expect(domain.sld == nil)
        #expect(!domain.isRoot)
        #expect(try domain.parent() == nil)
        #expect(try domain.root() == nil)
        #expect(Domain.root.tld == nil)
    }

    @Test
    func `the parent and the root of a name of two labels`() throws {
        let domain = try Domain("example.com")
        #expect(try domain.parent()?.labels.map(\.rawValue) == ["com"])
        #expect(try domain.root()?.labels.map(\.rawValue) == ["example", "com"])
    }

    @Test
    func `a name is no subdomain of itself, of a longer name or of another name`() throws {
        let domain = try Domain("example.com")
        #expect(!domain.isSubdomain(of: domain))
        #expect(try !domain.isSubdomain(of: Domain("www.example.com")))
        #expect(try !Domain("www.example.com").isSubdomain(of: Domain("example.org")))
    }

    @Test
    func `a subdomain keeps the limits of a name`() throws {
        let single = try Domain("a")
        let labels = [String](repeating: "a", count: 126)
        #expect(try single.addingSubdomain(labels).labels.count == 127)
        #expect(throws: Domain.Error.tooManyLabels) { try single.addingSubdomain(labels + ["a"]) }

        let octets63 = Self.octets63
        let long = try Domain(Self.octets61)
        #expect(try long.addingSubdomain(octets63, octets63, octets63).name == Self.longest)
        #expect(throws: Domain.Error.tooLong(257)) {
            try long.addingSubdomain("b", octets63, octets63, octets63)
        }
        #expect(throws: Domain.Error.invalidLabel(.startsWithDigit("3a"))) {
            try single.addingSubdomain("3a")
        }
    }

    @Test
    func `a name of labels needs at least one, and each valid`() {
        #expect(throws: Domain.Error.empty) { try Domain(labels: [Domain.Label]()) }
        #expect(throws: Domain.Error.invalidLabel(.endsWithHyphen("a-"))) { try Domain(labels: ["a-", "com"]) }
        #expect(throws: Domain.Error.invalidLabel(.empty)) { try Domain.root("", "com") }
    }
}
