#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_1035
    import Testing

    extension Allocations {
        @Test
        func `IETF.RFC.1035.Domain.init(labels:) keeps one array of labels`() {
            let names = ["example", "com"]
            Self.record("IETF.RFC.`1035`.Domain.init(labels:)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1035`.Domain.Error) in try IETF.RFC.`1035`.Domain(labels: names) }
                )
            }
        }

        @Test
        func `IETF.RFC.1035.Domain.root(_:_:) keeps one array of labels`() {
            Self.record("IETF.RFC.`1035`.Domain.root(_:_:)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1035`.Domain.Error) in try IETF.RFC.`1035`.Domain.root("example", "com") }
                )
            }
        }

        @Test
        func `IETF.RFC.1035.Domain.addingSubdomain(_: [String]) keeps one array of labels`() throws {
            let domain = try IETF.RFC.`1035`.Domain("example.com")
            let components = ["www"]
            Self.record("IETF.RFC.`1035`.Domain.addingSubdomain(_: [String])", expected: 1) {
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1035`.Domain.Error) in try domain.addingSubdomain(components) }
                )
            }
        }

        @Test
        func `IETF.RFC.1035.Domain.addingSubdomain(_: String) keeps one array of labels`() throws {
            let domain = try IETF.RFC.`1035`.Domain("example.com")
            Self.record("IETF.RFC.`1035`.Domain.addingSubdomain(_: String)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1035`.Domain.Error) in try domain.addingSubdomain("www") }
                )
            }
        }

        @Test
        func `IETF.RFC.1035.Domain.init(labels: S) keeps one array of labels`() {
            let names: [Substring] = ["example", "com"]
            Self.record("IETF.RFC.`1035`.Domain.init(labels: S)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1035`.Domain.Error) in try IETF.RFC.`1035`.Domain(labels: names) }
                )
            }
        }

        @Test
        func `IETF.RFC.1035.Domain.subdomain(_:) keeps one array of labels`() {
            Self.record("IETF.RFC.`1035`.Domain.subdomain(_:)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1035`.Domain.Error) in try IETF.RFC.`1035`.Domain.subdomain("com", "example") }
                )
            }
        }

        @Test
        func `IETF.RFC.1035.Domain.init(_:) keeps one array of labels`() {
            let name = "example.com"
            Self.record("IETF.RFC.`1035`.Domain.init(_:)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1035`.Domain.Error) in try IETF.RFC.`1035`.Domain(name) }
                )
            }
        }

        @Test
        func `IETF.RFC.1035.CharacterString.init(_:) keeps one array of bytes`() {
            let text = "example"
            Self.record("IETF.RFC.`1035`.CharacterString.init(_:)", expected: 1) {
                Benchmark.consume(
                    Result { () throws(IETF.RFC.`1035`.CharacterString.Error) in try IETF.RFC.`1035`.CharacterString(text) }
                )
            }
        }
    }
#endif
