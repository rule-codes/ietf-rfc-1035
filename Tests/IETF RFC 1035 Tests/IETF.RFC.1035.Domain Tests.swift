import Byte
import IETF_RFC_1035
import Testing

@Suite
struct `IETF.RFC.1035.Domain Tests` {
    private typealias Domain = IETF.RFC.`1035`.Domain

    private static let octets63 = String(repeating: "a", count: 63)

    private static let characters255 = [octets63, octets63, octets63, octets63].joined(separator: ".")

    @Test
    func `a name of 255 characters is the longest`() throws {
        let name = Self.characters255
        #expect(name.utf8.count == 255)
        #expect(try Domain(name).labels.count == 4)
        #expect(throws: Domain.Error.tooLong(256)) { try Domain(name + ".") }

        let labels = try Domain(name).labels
        #expect(try Domain(labels: labels).name == name)
        #expect(throws: Domain.Error.tooLong(257)) {
            try Domain(labels: labels + [Domain.Label("b")])
        }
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
        let com = try Domain("com")
        let labels = [String](repeating: "a", count: 126)
        #expect(try com.addingSubdomain(labels).labels.count == 127)
        #expect(throws: Domain.Error.tooManyLabels) { try com.addingSubdomain(labels + ["a"]) }

        let octets63 = Self.octets63
        let long = try Domain(octets63)
        #expect(try long.addingSubdomain(octets63, octets63, octets63).name == Self.characters255)
        #expect(throws: Domain.Error.tooLong(257)) {
            try long.addingSubdomain("b", octets63, octets63, octets63)
        }
        #expect(throws: Domain.Error.invalidLabel(.startsWithDigit("3a"))) {
            try com.addingSubdomain("3a")
        }
    }

    @Test
    func `a name of labels needs at least one, and each valid`() {
        #expect(throws: Domain.Error.empty) { try Domain(labels: [Domain.Label]()) }
        #expect(throws: Domain.Error.invalidLabel(.endsWithHyphen("a-"))) { try Domain(labels: ["a-", "com"]) }
        #expect(throws: Domain.Error.invalidLabel(.empty)) { try Domain.root("", "com") }
    }
}
