#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_1035
    import Testing

    extension Allocations {
        @Test
        func `IETF.RFC.1035.ResourceRecord.A.serialize(_:into:) allocates nothing`() {
            let value = IETF.RFC.`1035`.ResourceRecord.A(192, 0, 2, 1)
            var buffer: [Byte] = []
            buffer.reserveCapacity(4096)
            Self.record("IETF.RFC.`1035`.ResourceRecord.A.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                IETF.RFC.`1035`.ResourceRecord.A.serialize(value, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.1035.ResourceRecord.Data.serialize(_:into:) allocates nothing`() throws {
            let value = IETF.RFC.`1035`.ResourceRecord.Data.mx(preference: 10, exchange: try IETF.RFC.`1035`.Domain("mail.example.com"))
            var buffer: [Byte] = []
            buffer.reserveCapacity(4096)
            Self.record("IETF.RFC.`1035`.ResourceRecord.Data.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                IETF.RFC.`1035`.ResourceRecord.Data.serialize(value, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.1035.ResourceRecord.SOA.serialize(_:into:) allocates nothing`() throws {
            let name = try IETF.RFC.`1035`.Domain("www.example.com")
            let value = IETF.RFC.`1035`.ResourceRecord.SOA(
                mname: name,
                rname: name,
                serial: 1,
                refresh: 2,
                retry: 3,
                expire: 4,
                minimum: 5
            )
            var buffer: [Byte] = []
            buffer.reserveCapacity(4096)
            Self.record("IETF.RFC.`1035`.ResourceRecord.SOA.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                IETF.RFC.`1035`.ResourceRecord.SOA.serialize(value, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.1035.ResourceRecord.serialize(_:into:) allocates nothing`() throws {
            let name = try IETF.RFC.`1035`.Domain("www.example.com")
            let value = try IETF.RFC.`1035`.ResourceRecord(name: name, type: .cname, class: .internet, ttl: 60, data: .cname(name))
            var buffer: [Byte] = []
            buffer.reserveCapacity(4096)
            Self.record("IETF.RFC.`1035`.ResourceRecord.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                IETF.RFC.`1035`.ResourceRecord.serialize(value, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.1035.Question.serialize(_:into:) allocates nothing`() throws {
            let name = try IETF.RFC.`1035`.Domain("www.example.com")
            let value = IETF.RFC.`1035`.Question(name: name, type: .a)
            var buffer: [Byte] = []
            buffer.reserveCapacity(4096)
            Self.record("IETF.RFC.`1035`.Question.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                IETF.RFC.`1035`.Question.serialize(value, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.1035.Message.serialize(_:into:) allocates nothing`() throws {
            let name = try IETF.RFC.`1035`.Domain("www.example.com")
            let answer = try IETF.RFC.`1035`.ResourceRecord(name: name, type: .cname, class: .internet, ttl: 60, data: .cname(name))
            let value = try IETF.RFC.`1035`.Message(
                header: IETF.RFC.`1035`.Message.Header(id: 1, kind: .response),
                questions: [IETF.RFC.`1035`.Question(name: name, type: .a)],
                answers: [answer]
            )
            var buffer: [Byte] = []
            buffer.reserveCapacity(4096)
            Self.record("IETF.RFC.`1035`.Message.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                IETF.RFC.`1035`.Message.serialize(value, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }
    }
#endif
