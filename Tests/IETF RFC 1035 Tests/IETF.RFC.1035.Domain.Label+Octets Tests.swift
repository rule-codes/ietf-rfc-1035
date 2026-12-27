import Byte
import IETF_RFC_1035
import Testing

enum `IETF.RFC.1035.Domain.Label+Octets Tests` {}

extension `IETF.RFC.1035.Domain.Label+Octets Tests` {
    @Suite
    struct `RFC 1035 Label Octets Tests` {

        @Test
        func `A label built from octets keeps its octets`() throws {
            let label = try IETF.RFC.`1035`.Domain.Label(octets: [Byte](utf8: "example"))
            #expect(label.rawValue == "example")
            #expect(label.octets == [Byte](utf8: "example"))
        }

        @Test
        func `Octets outside the preferred syntax are admitted`() throws {
            let underscore = try IETF.RFC.`1035`.Domain.Label(octets: [Byte](utf8: "_dmarc"))
            #expect(underscore.rawValue == "_dmarc")

            let digitFirst = try IETF.RFC.`1035`.Domain.Label(octets: [Byte](utf8: "3com"))
            #expect(digitFirst.rawValue == "3com")
        }

        @Test
        func `A period and a backslash are escaped in the presentation form`() throws {
            let label = try IETF.RFC.`1035`.Domain.Label(octets: [Byte](utf8: "a.b\\c"))
            #expect(label.rawValue == #"a\.b\\c"#)
            #expect(label.octets == [Byte](utf8: "a.b\\c"))
        }

        @Test
        func `Non-printable octets are escaped as three decimal digits`() throws {
            let label = try IETF.RFC.`1035`.Domain.Label(octets: [Byte(bitPattern: 0x00), Byte(bitPattern: 0x20), Byte(bitPattern: 0xFF)])
            #expect(label.rawValue == #"\000\032\255"#)
            #expect(label.octets == [Byte(bitPattern: 0x00), Byte(bitPattern: 0x20), Byte(bitPattern: 0xFF)])
        }

        @Test
        func `Every octet keeps its value and has the escape of section 5.1`() throws {
            for value in UInt8.min...UInt8.max {
                let label = try IETF.RFC.`1035`.Domain.Label(octets: [Byte(bitPattern: value)])
                let digits = String(value)
                let expected =
                    switch value {
                    case 0x2E, 0x5C: "\\\(Unicode.Scalar(value))"
                    case 0x21...0x7E: "\(Unicode.Scalar(value))"
                    default: "\\" + String(repeating: "0", count: 3 - digits.count) + digits
                    }
                #expect(label.rawValue == expected)
                #expect(label.octets == [Byte(bitPattern: value)])
            }
        }

        @Test
        func `An escape ends where the next octet begins`() throws {
            let octets = [0x00, 0x31, 0x32, 0x5C, 0x33, 0xFF, 0x39].map(Byte.init(bitPattern:))
            let label = try IETF.RFC.`1035`.Domain.Label(octets: octets)
            #expect(label.rawValue == #"\00012\\3\2559"#)
            #expect(label.octets == octets)
        }

        @Test
        func `A label of 63 octets is the longest`() throws {
            let octets = [Byte](repeating: Byte(bitPattern: 0xFF), count: 63)
            #expect(try IETF.RFC.`1035`.Domain.Label(octets: octets).octets == octets)
        }

        @Test
        func `An empty octet sequence is rejected`() {
            #expect(throws: IETF.RFC.`1035`.Domain.Label.Error.empty) {
                _ = try IETF.RFC.`1035`.Domain.Label(octets: [Byte]())
            }
        }

        @Test
        func `More than 63 octets are rejected`() {
            let octets = [Byte](repeating: Byte(bitPattern: 0x61), count: 64)
            #expect(throws: IETF.RFC.`1035`.Domain.Label.Error.tooLong(64, label: String(repeating: "a", count: 64))) {
                _ = try IETF.RFC.`1035`.Domain.Label(octets: octets)
            }
        }

        @Test
        func `Octet labels compose into a domain`() throws {
            let domain = try IETF.RFC.`1035`.Domain(labels: [
                try IETF.RFC.`1035`.Domain.Label(octets: [Byte](utf8: "_dmarc")),
                try IETF.RFC.`1035`.Domain.Label("example"),
                try IETF.RFC.`1035`.Domain.Label("com"),
            ])
            #expect(domain.name == "_dmarc.example.com")
            #expect(domain.labels.count == 3)
        }
    }
}
