import IETF_RFC_1035
import Testing

enum `RFC 1035 Tests` {}

extension `RFC 1035 Tests` {
    @Suite
    struct `RFC 1035 Domain Tests` {
        @Test
        func `Successfully creates valid domain`() throws {
            let domain = try IETF.RFC.`1035`.Domain("example.com")
            #expect(domain.name == "example.com")
        }

        @Test
        func `Successfully creates domain from Substring`() throws {
            let fullString = "www.example.com"
            let substring = fullString.dropFirst(4)
            let domain = try IETF.RFC.`1035`.Domain(substring)
            #expect(domain.name == "example.com")
        }

        @Test
        func `Successfully creates label from Substring`() throws {
            let labelStr = "test-label"
            let substring = labelStr.dropLast(6)
            let label = try IETF.RFC.`1035`.Domain.Label(substring)
            #expect(label == "test")
        }

        @Test
        func `Successfully creates subdomain`() throws {
            let domain = try IETF.RFC.`1035`.Domain("sub.example.com")
            #expect(domain.name == "sub.example.com")
        }

        @Test
        func `Successfully gets TLD`() throws {
            let domain = try IETF.RFC.`1035`.Domain("example.com")
            #expect(domain.tld! == "com")
        }

        @Test
        func `Successfully gets SLD`() throws {
            let domain = try IETF.RFC.`1035`.Domain("example.com")
            #expect(domain.sld! == "example")
        }

        @Test
        func `Exposes its labels in presentation order`() throws {
            let domain = try IETF.RFC.`1035`.Domain("api.example.com")
            #expect(domain.labels.map(\.rawValue) == ["api", "example", "com"])
        }

        @Test
        func `Describes itself as its name`() throws {
            let domain = try IETF.RFC.`1035`.Domain("Example.COM")
            #expect(domain.description == "Example.COM")
            #expect(domain == "example.com")
        }

        @Test
        func `Fails with empty domain`() throws {
            #expect(throws: IETF.RFC.`1035`.Domain.Error.empty) {
                _ = try IETF.RFC.`1035`.Domain("")
            }
        }

        @Test
        func `Fails with too many labels`() throws {
            let longDomain = Array(repeating: "a", count: 128).joined(separator: ".")
            #expect(throws: IETF.RFC.`1035`.Domain.Error.tooManyLabels) {
                _ = try IETF.RFC.`1035`.Domain(longDomain)
            }
        }

        @Test
        func `Fails with too long domain`() throws {
            let longLabel = String(repeating: "a", count: 63)
            let longDomain = Array(repeating: longLabel, count: 5).joined(separator: ".")
            #expect(throws: IETF.RFC.`1035`.Domain.Error.tooLong(319)) {
                _ = try IETF.RFC.`1035`.Domain(longDomain)
            }
        }

        @Test
        func `Fails with invalid label starting with hyphen`() throws {
            #expect(throws: IETF.RFC.`1035`.Domain.Error.invalidLabel(.startsWithHyphen("-example"))) {
                _ = try IETF.RFC.`1035`.Domain("-example.com")
            }
        }

        @Test
        func `Fails with invalid label ending with hyphen`() throws {
            #expect(throws: IETF.RFC.`1035`.Domain.Error.invalidLabel(.endsWithHyphen("example-"))) {
                _ = try IETF.RFC.`1035`.Domain("example-.com")
            }
        }

        @Test
        func `Fails with invalid label starting with digit`() throws {
            #expect(throws: IETF.RFC.`1035`.Domain.Error.invalidLabel(.startsWithDigit("3com"))) {
                _ = try IETF.RFC.`1035`.Domain("3com.com")
            }
        }

        @Test
        func `Successfully detects subdomain relationship`() throws {
            let parent = try IETF.RFC.`1035`.Domain("example.com")
            let child = try IETF.RFC.`1035`.Domain("sub.example.com")
            #expect(child.isSubdomain(of: parent))
        }

        @Test
        func `Successfully adds subdomain`() throws {
            let domain = try IETF.RFC.`1035`.Domain("example.com")
            let subdomain = try domain.addingSubdomain("sub")
            #expect(subdomain.name == "sub.example.com")
        }

        @Test
        func `Successfully gets parent domain`() throws {
            let domain = try IETF.RFC.`1035`.Domain("sub.example.com")
            let parent = try domain.parent()
            #expect(parent?.name == "example.com")
        }

        @Test
        func `Successfully gets root domain`() throws {
            let domain = try IETF.RFC.`1035`.Domain("sub.example.com")
            let root = try domain.root()
            #expect(root?.name == "example.com")
        }

        @Test
        func `Successfully creates domain from root components`() throws {
            let domain = try IETF.RFC.`1035`.Domain.root("example", "com")
            #expect(domain.name == "example.com")
        }

        @Test
        func `Successfully creates domain from subdomain components`() throws {
            let domain = try IETF.RFC.`1035`.Domain.subdomain("com", "example", "sub")
            #expect(domain.name == "sub.example.com")
        }

        @Test
        func `The root name has no labels`() {
            #expect(IETF.RFC.`1035`.Domain.root.isRoot)
            #expect(IETF.RFC.`1035`.Domain.root.labels.isEmpty)
            #expect(IETF.RFC.`1035`.Domain.root.name == ".")
        }

        @Test
        func `Limits follow section 2.3.4`() {
            #expect(IETF.RFC.`1035`.Domain.Limits.maxLength == 255)
            #expect(IETF.RFC.`1035`.Domain.Limits.maxLabels == 127)
            #expect(IETF.RFC.`1035`.Domain.Limits.maxLabelLength == 63)
        }
    }
}

extension `RFC 1035 Tests` {
    @Suite
    struct `RFC 1035 names compare without case` {
        @Test
        func `labels and domains that differ only in case are one`() throws {
            let labels: Set<IETF.RFC.`1035`.Domain.Label> = [try .init("Example"), try .init("example")]
            #expect(labels.count == 1)
            #expect("EXAMPLE" == (try IETF.RFC.`1035`.Domain.Label("example")))

            let domains: Set<IETF.RFC.`1035`.Domain> = [try .init("Example.COM"), try .init("example.com")]
            #expect(domains.count == 1)
        }

        @Test
        func `an opcode names itself as RFC 1035 does`() {
            #expect(IETF.RFC.`1035`.Message.Header.Opcode.query.description == "QUERY")
            #expect(IETF.RFC.`1035`.Message.Header.Opcode.inverseQuery.description == "IQUERY")
            #expect(IETF.RFC.`1035`.Message.Header.Opcode.status.description == "STATUS")
            #expect(IETF.RFC.`1035`.Message.Header.Opcode(rawValue: 9).description == "OPCODE9")
        }
    }
}
