#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Coder
    import Binary
    import IETF_RFC_1035
    import Testing

    extension Allocations {
        @Test
        func `IETF.RFC.1035.Domain.Label.octets keeps one array of octets`() throws {
            let label = try IETF.RFC.`1035`.Domain.Label("example")
            Self.record("IETF.RFC.`1035`.Domain.Label.octets", expected: 1) {
                Benchmark.consume(label.octets)
            }
        }

        @Test
        func `IETF.RFC.1035.Domain.init(labels: [Label]) copies no label`() throws {
            let labels = try [IETF.RFC.`1035`.Domain.Label("example"), IETF.RFC.`1035`.Domain.Label("com")]
            Self.record("IETF.RFC.`1035`.Domain.init(labels: [IETF.RFC.`1035`.Domain.Label])", expected: 0) {
                Benchmark.consume(Result { () throws(IETF.RFC.`1035`.Domain.Error) in try IETF.RFC.`1035`.Domain(labels: labels) })
            }
        }

        @Test
        func `IETF.RFC.1035.Domain.Coder.parse(_:) allocates at most three times`() throws {
            let coder = IETF.RFC.`1035`.Domain.coder
            let bytes = [Byte](utf8: "example.com")[...]
            Self.record("IETF.RFC.`1035`.Domain.Coder.parse(_:)", expected: 3) {
                var input = bytes
                Benchmark.consume(Result { () throws(IETF.RFC.`1035`.Domain.Error) in try coder.parse(&input) })
            }
        }

        @Test
        func `IETF.RFC.1035.Message.Coder.parse(_:) allocates at most six times for one question`() throws {
            let coder = IETF.RFC.`1035`.Message.coder
            let question = try IETF.RFC.`1035`.Question(name: IETF.RFC.`1035`.Domain("example.com"), type: .a)
            let message = try IETF.RFC.`1035`.Message(header: IETF.RFC.`1035`.Message.Header(id: 1, kind: .query), questions: [question])
            let bytes = message.bytes[...]
            Self.record("IETF.RFC.`1035`.Message.Coder.parse(_:)", expected: 6) {
                var input = bytes
                Benchmark.consume(Result { () throws(IETF.RFC.`1035`.Message.Failure) in try coder.parse(&input) })
            }
        }
    }
#endif
