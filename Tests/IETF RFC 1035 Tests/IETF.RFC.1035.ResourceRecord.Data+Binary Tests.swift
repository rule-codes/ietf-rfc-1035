#if Coder
    import Binary
    import Byte
    import Coder
    import Cursor
    import IETF_RFC_1035
    import Parser
    import Serializer
    import Testing

    @Suite
    struct `IETF.RFC.1035.ResourceRecord.Data+Binary Tests` {
        private typealias Record = IETF.RFC.`1035`.ResourceRecord

        private static let header = "000180000000000100000000"

        private func wire(_ type: IETF.RFC.`1035`.RecordType, _ data: Record.Data) throws -> String {
            let record = try Record(name: .root, type: type, class: .internet, ttl: 0x0102_0304, data: data)
            return Hex.string(record.bytes)
        }

        private func read(_ record: String) throws(IETF.RFC.`1035`.Message.Failure) -> Record? {
            var input = Hex.bytes(Self.header + record)[...]
            return try IETF.RFC.`1035`.Message.coder.parse(&input).answers.first
        }

        @Test
        func `each form of record data has its exact octets`() throws {
            let name = try IETF.RFC.`1035`.Domain("a.bc")
            #expect(try wire(.a, .a(Record.A(1, 2, 3, 4))) == "00" + "0001000101020304" + "0004" + "01020304")
            #expect(try wire(.ns, .ns(name)) == "00" + "0002000101020304" + "0006" + "016102626300")
            #expect(try wire(.cname, .cname(name)) == "00" + "0005000101020304" + "0006" + "016102626300")
            #expect(try wire(.ptr, .ptr(name)) == "00" + "000c000101020304" + "0006" + "016102626300")
            #expect(
                try wire(.mx, .mx(preference: 0x1234, exchange: name))
                    == "00" + "000f000101020304" + "0008" + "1234016102626300"
            )
            #expect(
                try wire(.txt, .txt([IETF.RFC.`1035`.CharacterString("hi"), IETF.RFC.`1035`.CharacterString("")]))
                    == "00" + "0010000101020304" + "0004" + "02686900"
            )
            #expect(
                try wire(
                    .soa,
                    .soa(Record.SOA(mname: name, rname: .root, serial: 1, refresh: 2, retry: 3, expire: 4, minimum: 5))
                ) == "00" + "0006000101020304" + "001b" + "01610262630000" + "0000000100000002000000030000000400000005"
            )
            #expect(try wire(.null, .opaque(Hex.bytes("beef"))) == "00" + "000a000101020304" + "0002" + "beef")
        }

        @Test
        func `the longest text and the longest opaque data round-trip`() throws {
            let texts = [IETF.RFC.`1035`.CharacterString](
                repeating: try IETF.RFC.`1035`.CharacterString(String(repeating: "a", count: 255)),
                count: 255
            )
            let last = try IETF.RFC.`1035`.CharacterString(String(repeating: "a", count: 254))
            let opaque = [Byte](repeating: Byte(bitPattern: 0x61), count: 65535)
            let message = try IETF.RFC.`1035`.Message(
                header: IETF.RFC.`1035`.Message.Header(id: 1, kind: .response),
                answers: [
                    Record(name: .root, type: .txt, class: .internet, ttl: 0, data: .txt(texts + [last])),
                    Record(name: .root, type: .null, class: .internet, ttl: 0, data: .opaque(opaque)),
                ]
            )
            var input = try IETF.RFC.`1035`.Message.coder.serialize(message)[...]
            #expect(try IETF.RFC.`1035`.Message.coder.parse(&input) == message)
        }

        @Test
        func `a section of 65535 questions round-trips`() throws {
            let message = try IETF.RFC.`1035`.Message(
                header: IETF.RFC.`1035`.Message.Header(id: 1, kind: .query, opcode: .status),
                questions: [IETF.RFC.`1035`.Question](
                    repeating: IETF.RFC.`1035`.Question(name: .root, type: .a),
                    count: 65535
                )
            )
            var input = try IETF.RFC.`1035`.Message.coder.serialize(message)[...]
            #expect(input.dropFirst(4).prefix(2).elementsEqual(Hex.bytes("ffff")))
            #expect(try IETF.RFC.`1035`.Message.coder.parse(&input) == message)
        }

        @Test
        func `record data that ends beside its stated length is refused`() {
            let record = "00" + "0002000100000000"
            #expect(throws: IETF.RFC.`1035`.Message.Failure.rdataLengthMismatch) { try read(record + "0004" + "01610000") }
            #expect(throws: IETF.RFC.`1035`.Message.Failure.rdataLengthMismatch) { try read(record + "0002" + "016100") }
            #expect(throws: IETF.RFC.`1035`.Message.Failure.rdataLengthMismatch) {
                try read("00" + "0010000100000000" + "0002" + "026869")
            }
        }

        @Test
        func `a record cut short is refused wherever it ends`() {
            let soa = "00" + "0006000100000000" + "0016" + "0000" + "0000000100000002000000030000000400000005"
            #expect(throws: Never.self) { try read(soa) }
            for count in stride(from: 0, to: soa.utf8.count, by: 2) {
                #expect(throws: IETF.RFC.`1035`.Message.Failure.truncated) { try read(String(soa.prefix(count))) }
            }
            #expect(throws: IETF.RFC.`1035`.Message.Failure.truncated) { try read("00" + "0010000100000000" + "0001" + "02") }
        }

        @Test
        func `empty record data reads as no text and as no octets`() throws {
            #expect(try read("00" + "0010000100000000" + "0000")?.data == .txt([]))
            #expect(try read("00" + "000a000100000000" + "0000")?.data == .opaque([]))
        }

        @Test
        func `the four sections keep their order on the wire`() throws {
            func record(_ value: UInt8) throws -> Record {
                try Record(name: .root, type: .null, class: .internet, ttl: 0, data: .opaque([Byte(bitPattern: value)]))
            }
            let message = try IETF.RFC.`1035`.Message(
                header: IETF.RFC.`1035`.Message.Header(id: 0xABCD, kind: .response),
                answers: [record(1)],
                authority: [record(2), record(3)],
                additional: [record(4), record(5), record(6)]
            )
            let prefix = "00000a0001000000000001"
            #expect(
                Hex.string(message.bytes)
                    == "abcd80000000000100020003" + (1...6).map { "\(prefix)0\($0)" }.joined()
            )
            var input = message.bytes[...]
            #expect(try IETF.RFC.`1035`.Message.coder.parse(&input) == message)
        }
    }
#endif
