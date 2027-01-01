#if Coder
    import Binary
    import Byte
    import Coder
    import Cursor
    import Parser
    import IETF_RFC_1035
    import Serializer
    import Testing

    @Suite
    struct `IETF.RFC.1035.Message.Coder Tests` {
    }

    extension `IETF.RFC.1035.Message.Coder Tests` {
        @Suite struct `Captured Vectors` {}

        @Suite struct `RDATA` {}

        @Suite struct `Structure` {}

        @Suite struct `Name Compression` {}

        @Suite struct `Wire Labels` {}
    }

    extension `IETF.RFC.1035.Message.Coder Tests`.`Captured Vectors` {

        @Test
        func `example.com A query serializes byte-exactly`() throws {
            let question = IETF.RFC.`1035`.Question(name: try IETF.RFC.`1035`.Domain("example.com"), type: .a)
            let header = IETF.RFC.`1035`.Message.Header(id: 0x2b7d, kind: .query, options: [.recursionDesired])
            let message = try IETF.RFC.`1035`.Message(header: header, questions: [question])

            #expect(try IETF.RFC.`1035`.Message.coder.serialize(message) == Hex.bytes(Vectors.queryExampleA))

            var input = try IETF.RFC.`1035`.Message.coder.serialize(message)[...]
            #expect(try IETF.RFC.`1035`.Message.coder.parse(&input) == message)
            #expect(input.isEmpty)
        }

        @Test
        func `example.com AAAA query serializes byte-exactly`() throws {
            let question = IETF.RFC.`1035`.Question(
                name: try IETF.RFC.`1035`.Domain("example.com"),
                type: IETF.RFC.`1035`.RecordType(rawValue: 28)
            )
            let header = IETF.RFC.`1035`.Message.Header(id: 0x2b7d, kind: .query, options: [.recursionDesired])
            let message = try IETF.RFC.`1035`.Message(header: header, questions: [question])

            #expect(try IETF.RFC.`1035`.Message.coder.serialize(message) == Hex.bytes(Vectors.queryExampleAAAA))
        }

        @Test
        func `www.example.com A query serializes byte-exactly`() throws {
            let question = IETF.RFC.`1035`.Question(name: try IETF.RFC.`1035`.Domain("www.example.com"), type: .a)
            let header = IETF.RFC.`1035`.Message.Header(id: 0x2b7d, kind: .query, options: [.recursionDesired])
            let message = try IETF.RFC.`1035`.Message(header: header, questions: [question])

            #expect(try IETF.RFC.`1035`.Message.coder.serialize(message) == Hex.bytes(Vectors.queryWWWExampleA))

            var input = try IETF.RFC.`1035`.Message.coder.serialize(message)[...]
            #expect(try IETF.RFC.`1035`.Message.coder.parse(&input) == message)
        }

        @Test
        func `example.com A response parses with resolved answer names`() throws {
            var input = Hex.bytes(Vectors.responseExampleA)[...]
            let message = try IETF.RFC.`1035`.Message.coder.parse(&input)

            #expect(message.header.id == 0x2b7d)
            #expect(message.header.kind == .response)
            #expect(message.header.opcode == .query)
            #expect(message.header.rcode == .noError)
            #expect(message.header.options.contains(.recursionDesired))
            #expect(message.header.options.contains(.recursionAvailable))
            #expect(!message.header.options.contains(.authoritativeAnswer))

            #expect(message.questions.count == 1)
            #expect(message.answers.count == 2)
            #expect(message.authority.isEmpty)
            #expect(message.additional.isEmpty)

            let expectedName = try IETF.RFC.`1035`.Domain("example.com")
            #expect(message.questions[0].name == expectedName)
            #expect(message.questions[0].type == .a)
            #expect(message.questions[0].`class` == .internet)

            #expect(message.answers[0].name == expectedName)
            #expect(message.answers[1].name == expectedName)
            #expect(message.answers[0].ttl == 29)
            #expect(message.answers[0].data == .a(IETF.RFC.`1035`.ResourceRecord.A(172, 66, 147, 243)))
            #expect(message.answers[1].data == .a(IETF.RFC.`1035`.ResourceRecord.A(104, 20, 23, 154)))
        }

        @Test
        func `example.com AAAA response parses AAAA answers as opaque`() throws {
            var input = Hex.bytes(Vectors.responseExampleAAAA)[...]
            let message = try IETF.RFC.`1035`.Message.coder.parse(&input)

            #expect(message.answers.count == 2)
            #expect(message.answers[0].type == IETF.RFC.`1035`.RecordType(rawValue: 28))
            #expect(message.answers[0].data == .opaque(Hex.bytes("260647000010000000000000ac4293f3")))
        }

        @Test
        func `www.example.com A response parses with resolved answer names`() throws {
            var input = Hex.bytes(Vectors.responseWWWExampleA)[...]
            let message = try IETF.RFC.`1035`.Message.coder.parse(&input)

            let expectedName = try IETF.RFC.`1035`.Domain("www.example.com")
            #expect(message.questions[0].name == expectedName)
            #expect(message.answers.count == 2)
            #expect(message.answers[0].name == expectedName)
            #expect(message.answers[1].name == expectedName)
            #expect(message.answers[0].ttl == 0x51)
            #expect(message.answers[0].data == .a(IETF.RFC.`1035`.ResourceRecord.A(104, 20, 23, 154)))
            #expect(message.answers[1].data == .a(IETF.RFC.`1035`.ResourceRecord.A(172, 66, 147, 243)))
        }

        @Test
        func `responses round-trip logically through uncompressed re-serialization`() throws {
            for hex in [
                Vectors.responseExampleA,
                Vectors.responseExampleAAAA,
                Vectors.responseWWWExampleA,
            ] {
                let original = Hex.bytes(hex)
                var input = original[...]
                let message = try IETF.RFC.`1035`.Message.coder.parse(&input)

                let reserialized = try IETF.RFC.`1035`.Message.coder.serialize(message)
                var reinput = reserialized[...]
                #expect(try IETF.RFC.`1035`.Message.coder.parse(&reinput) == message)

                #expect(reserialized.count > original.count)
                #expect(reserialized != original)
            }
        }
    }

    extension `IETF.RFC.1035.Message.Coder Tests`.`RDATA` {

        private typealias Record = IETF.RFC.`1035`.ResourceRecord

        @Test
        func `every typed RDATA format round-trips through the wire`() throws {
            let owner = try IETF.RFC.`1035`.Domain("example.com")

            let ns = try Record(
                name: owner,
                type: .ns,
                class: .internet,
                ttl: 3600,
                data: .ns(try IETF.RFC.`1035`.Domain("ns1.example.com"))
            )
            let cname = try Record(
                name: try IETF.RFC.`1035`.Domain("www.example.com"),
                type: .cname,
                class: .internet,
                ttl: 300,
                data: .cname(owner)
            )
            let ptr = try Record(
                name: owner,
                type: .ptr,
                class: .internet,
                ttl: 60,
                data: .ptr(try IETF.RFC.`1035`.Domain("host.example.com"))
            )
            let mx = try Record(
                name: owner,
                type: .mx,
                class: .internet,
                ttl: 3600,
                data: .mx(preference: 10, exchange: try IETF.RFC.`1035`.Domain("mail.example.com"))
            )
            let txt = try Record(
                name: owner,
                type: .txt,
                class: .internet,
                ttl: 3600,
                data: .txt([
                    try IETF.RFC.`1035`.CharacterString("v=spf1 -all"), try IETF.RFC.`1035`.CharacterString("hello"),
                ])
            )
            let soa = try Record(
                name: owner,
                type: .soa,
                class: .internet,
                ttl: 3600,
                data: .soa(
                    IETF.RFC.`1035`.ResourceRecord.SOA(
                        mname: try IETF.RFC.`1035`.Domain("ns1.example.com"),
                        rname: try IETF.RFC.`1035`.Domain("hostmaster.example.com"),
                        serial: 2_021_010_101,
                        refresh: 7200,
                        retry: 3600,
                        expire: 1_209_600,
                        minimum: 3600
                    )
                )
            )
            let a = try Record(
                name: owner,
                type: .a,
                class: .internet,
                ttl: 3600,
                data: .a(IETF.RFC.`1035`.ResourceRecord.A(93, 184, 216, 34))
            )
            let opaque = try Record(
                name: owner,
                type: IETF.RFC.`1035`.RecordType(rawValue: 99),
                class: .internet,
                ttl: 3600,
                data: .opaque(Hex.bytes("deadbeef"))
            )

            let message = try IETF.RFC.`1035`.Message(
                header: IETF.RFC.`1035`.Message.Header(id: 0x1234, kind: .response),
                answers: [ns, cname, ptr, mx, txt, soa, a, opaque]
            )

            var input = try IETF.RFC.`1035`.Message.coder.serialize(message)[...]
            let parsed = try IETF.RFC.`1035`.Message.coder.parse(&input)
            #expect(parsed == message)
            #expect(parsed.answers.count == 8)

            #expect(parsed.answers[0].data == .ns(try IETF.RFC.`1035`.Domain("ns1.example.com")))
            #expect(parsed.answers[1].data == .cname(owner))
            #expect(parsed.answers[2].data == .ptr(try IETF.RFC.`1035`.Domain("host.example.com")))
            #expect(
                parsed.answers[3].data
                    == .mx(preference: 10, exchange: try IETF.RFC.`1035`.Domain("mail.example.com"))
            )
            #expect(parsed.answers[6].data == .a(IETF.RFC.`1035`.ResourceRecord.A(93, 184, 216, 34)))

            #expect(parsed.answers[7].type == IETF.RFC.`1035`.RecordType(rawValue: 99))
            #expect(parsed.answers[7].data == .opaque(Hex.bytes("deadbeef")))
        }

        @Test
        func `TXT preserves multiple character-strings`() throws {
            let owner = try IETF.RFC.`1035`.Domain("example.com")
            let strings = [
                try IETF.RFC.`1035`.CharacterString("first"),
                try IETF.RFC.`1035`.CharacterString(""),
                try IETF.RFC.`1035`.CharacterString("third chunk"),
            ]
            let record = try Record(
                name: owner,
                type: .txt,
                class: .internet,
                ttl: 3600,
                data: .txt(strings)
            )
            let message = try IETF.RFC.`1035`.Message(
                header: IETF.RFC.`1035`.Message.Header(id: 1, kind: .response),
                answers: [record]
            )

            var input = try IETF.RFC.`1035`.Message.coder.serialize(message)[...]
            let parsed = try IETF.RFC.`1035`.Message.coder.parse(&input)
            #expect(parsed.answers[0].data == .txt(strings))
        }

        @Test
        func `an A record whose RDLENGTH is not four is rejected`() throws {
            var input = Hex.bytes(
                "00008180000000010000000000" + "000100010000001d0003ac4293"
            )[...]
            #expect(throws: IETF.RFC.`1035`.Message.Failure.rdataLengthMismatch) {
                try IETF.RFC.`1035`.Message.coder.parse(&input)
            }
        }
    }

    extension `IETF.RFC.1035.Message.Coder Tests`.`Structure` {

        @Test
        func `truncation at every offset is rejected and the cursor is restored`() throws {
            let full = Hex.bytes(Vectors.queryExampleA)
            for cut in [0, 4, 11, 12, 15, 20, full.endIndex - 1] {
                var input = full.prefix(cut)
                #expect(throws: IETF.RFC.`1035`.Message.Failure.truncated) {
                    try IETF.RFC.`1035`.Message.coder.parse(&input)
                }
                #expect(input.count == cut)
            }
        }

        @Test
        func `trailing bytes after a complete message are rejected`() {
            var input = (Hex.bytes(Vectors.queryExampleA) + [Byte(bitPattern: 0xFF)])[...]
            #expect(throws: IETF.RFC.`1035`.Message.Failure.trailingData(1)) {
                try IETF.RFC.`1035`.Message.coder.parse(&input)
            }
        }

        @Test
        func `an ANCOUNT smaller than the records present leaves trailing data`() {
            var bytes = Hex.bytes(Vectors.responseExampleA)
            bytes[7] = Byte(bitPattern: 0x01)
            var input = bytes[...]
            #expect(throws: IETF.RFC.`1035`.Message.Failure.trailingData(16)) {
                try IETF.RFC.`1035`.Message.coder.parse(&input)
            }
        }

        @Test
        func `an ANCOUNT larger than the records present truncates`() {
            var bytes = Hex.bytes(Vectors.responseExampleA)
            bytes[7] = Byte(bitPattern: 0x03)
            var input = bytes[...]
            #expect(throws: IETF.RFC.`1035`.Message.Failure.truncated) {
                try IETF.RFC.`1035`.Message.coder.parse(&input)
            }
        }

        @Test
        func `a nonzero Z bit in the header is rejected`() {
            var bytes = Hex.bytes(Vectors.queryExampleA)
            bytes[3] = Byte(bitPattern: 0x40)
            var input = bytes[...]
            #expect(throws: IETF.RFC.`1035`.Message.Failure.nonzeroReserved) {
                try IETF.RFC.`1035`.Message.coder.parse(&input)
            }
        }
    }

    extension `IETF.RFC.1035.Message.Coder Tests`.`Structure` {

        @Test
        func `RFC 4035 section 3.2: a message with the AD and CD bits is read and written`() throws {
            var bytes = Hex.bytes(Vectors.queryExampleA)
            bytes[3] = Byte(bitPattern: 0x30)
            var input = bytes[...]
            let message = try IETF.RFC.`1035`.Message.coder.parse(&input)
            #expect(message.header.options == [.recursionDesired, .authenticData, .checkingDisabled])
            #expect(try IETF.RFC.`1035`.Message.coder.serialize(message) == bytes)
        }

        @Test
        func `RFC 9619 section 4: a message of opcode 0 with two questions is refused`() {
            let question = "00" + "00010001"
            for flags in ["0000", "8000"] {
                var input = Hex.bytes("0000" + flags + "0002" + "000000000000" + question + question)[...]
                #expect(throws: IETF.RFC.`1035`.Message.Failure.tooManyQuestions(2)) {
                    try IETF.RFC.`1035`.Message.coder.parse(&input)
                }
                #expect(input.count == 22)
            }
        }
    }

    extension `IETF.RFC.1035.Message.Coder Tests`.`Name Compression` {

        private func names(_ hexNames: [String]) throws(IETF.RFC.`1035`.Message.Failure) -> [IETF.RFC.`1035`.Domain] {
            var input = Vectors.questions(hexNames)
            return try IETF.RFC.`1035`.Message.coder.parse(&input).questions.map(\.name)
        }

        @Test
        func `reads an uncompressed name`() throws {
            #expect(try names(["03666f6f00"]) == [try IETF.RFC.`1035`.Domain("foo")])
        }

        @Test
        func `resolves a multi-level pointer chase`() throws {
            let read = try names(["03666f6f00", "03626172c00c", "c015"])
            #expect(read[0] == (try IETF.RFC.`1035`.Domain("foo")))
            #expect(read[1] == (try IETF.RFC.`1035`.Domain("bar.foo")))
            #expect(read[2] == (try IETF.RFC.`1035`.Domain("bar.foo")))
        }

        @Test
        func `rejects a forward pointer`() {
            #expect(throws: IETF.RFC.`1035`.Message.Failure.pointerNotBackward) {
                try names(["c020"])
            }
        }

        @Test
        func `rejects a self-pointer`() {
            #expect(throws: IETF.RFC.`1035`.Message.Failure.pointerNotBackward) {
                try names(["c00c"])
            }
        }

        @Test
        func `rejects a pointer loop`() {
            #expect(throws: IETF.RFC.`1035`.Message.Failure.pointerLoop) {
                try names(["03626172c00c"])
            }
        }

        @Test
        func `rejects the reserved 0b01 label discriminant`() {
            #expect(throws: IETF.RFC.`1035`.Message.Failure.reservedLabelBits) {
                try names(["40"])
            }
        }

        @Test
        func `rejects the reserved 0b10 label discriminant`() {
            #expect(throws: IETF.RFC.`1035`.Message.Failure.reservedLabelBits) {
                try names(["80"])
            }
        }

        @Test
        func `rejects a name exceeding 255 octets`() {
            let label = "3f" + String(repeating: "61", count: 63)
            #expect(throws: IETF.RFC.`1035`.Message.Failure.nameTooLong) {
                try names([String(repeating: label, count: 4)])
            }
        }

        @Test
        func `decodes the root name`() throws {
            #expect(try names(["00"]) == [IETF.RFC.`1035`.Domain.root])
        }

        @Test
        func `reads a name of 255 octets and refuses one more`() throws {
            let three = String(repeating: "3f" + String(repeating: "61", count: 63), count: 3)
            let read = try names([three + "3d" + String(repeating: "61", count: 61) + "00"])
            #expect(read.first?.name.utf8.count == 253)
            #expect(throws: IETF.RFC.`1035`.Message.Failure.nameTooLong) {
                try names([three + "3e" + String(repeating: "61", count: 62) + "00"])
            }
        }

        @Test
        func `RFC 2181 section 11: reads a name whose text form is longer than 255 characters`() throws {
            let label = "3f" + String(repeating: "ff", count: 63)
            let read = try names([label + label + "00"])
            #expect(read.first?.labels.map(\.octets.count) == [63, 63])
            #expect(read.first?.name.utf8.count == 505)
        }

        @Test
        func `reads on after the first pointer of a name`() throws {
            let read = try names(["03666f6f00", "03626172c00c", "0161c015", "0162c00c"])
            #expect(read.map(\.name) == ["foo", "bar.foo", "a.bar.foo", "b.foo"])
        }

        @Test
        func `reads a pointer past the first 255 octets`() throws {
            let filler = [String](repeating: "3f" + String(repeating: "61", count: 63) + "00", count: 4)
            let read = try names(filler + ["03666f6f00", "c120"])
            #expect(read.last?.name == "foo")
        }

        @Test
        func `refuses a pointer cut short`() {
            var input = Hex.bytes("000000000001000000000000" + "c0")[...]
            #expect(throws: IETF.RFC.`1035`.Message.Failure.truncated) { try IETF.RFC.`1035`.Message.coder.parse(&input) }
        }

        @Test
        func `rejects a truncated label`() {
            #expect(throws: IETF.RFC.`1035`.Message.Failure.truncated) {
                try names(["056162"])
            }
        }
    }

    extension `IETF.RFC.1035.Message.Coder Tests`.`Wire Labels` {

        private func name(_ hex: String) throws(IETF.RFC.`1035`.Message.Failure) -> IETF.RFC.`1035`.Domain? {
            var input = Vectors.questions([hex])
            let message = try IETF.RFC.`1035`.Message.coder.parse(&input)
            return message.questions.first?.name
        }

        @Test
        func `decodes a digit-first label`() throws {
            let domain = try #require(try name("0433636f6d03636f6d00"))
            #expect(domain.labels.map(\.rawValue) == ["3com", "com"])
        }

        @Test
        func `decodes an underscore label`() throws {
            let domain = try #require(try name("065f646d617263076578616d706c6500"))
            #expect(domain.labels.map(\.rawValue) == ["_dmarc", "example"])
            #expect(domain.name == "_dmarc.example")
        }

        @Test
        func `escapes a period inside a label`() throws {
            let domain = try #require(try name("03612e6200"))
            #expect(domain.labels.map(\.rawValue) == [#"a\.b"#])
        }

        @Test
        func `decodes the root name`() throws {
            let domain = try #require(try name("00"))
            #expect(domain.labels.isEmpty)
            #expect(domain.rawValue == ".")
        }

        @Test
        func `round-trips a wire-legal name through the writer`() throws {
            let hex = "065f646d617263076578616d706c6500"
            let question = IETF.RFC.`1035`.Question(name: try #require(try name(hex)), type: .a)
            #expect(Hex.string(question.bytes) == hex + "00010001")
        }

        @Test
        func `round-trips the root name through the writer`() throws {
            let question = IETF.RFC.`1035`.Question(name: IETF.RFC.`1035`.Domain.root, type: .a)
            #expect(Hex.string(question.bytes) == "0000010001")
        }
    }
#endif
