#if Coder
    import IETF_RFC_1035
    import Testing

    enum `IETF.RFC.1035.Message.Header Tests` {}

    extension `IETF.RFC.1035.Message.Header Tests` {
        @Suite
        struct `IETF.RFC.1035.Message.Header Flags Tests` {

            private typealias Header = IETF.RFC.`1035`.Message.Header

            @Test
            func `query has QR clear`() {
                #expect(Header(id: 0x1234, kind: .query).flags == 0x0000)
            }

            @Test
            func `response sets QR`() {
                #expect(Header(id: 0x1234, kind: .response).flags == 0x8000)
            }

            @Test
            func `opcode packs into bits 11 through 14`() {
                #expect(Header(id: 0, kind: .query, opcode: .query).flags == 0x0000)
                #expect(Header(id: 0, kind: .query, opcode: .inverseQuery).flags == 0x0800)
                #expect(Header(id: 0, kind: .query, opcode: .status).flags == 0x1000)
                #expect(
                    Header(id: 0, kind: .query, opcode: IETF.RFC.`1035`.Message.Header.Opcode(rawValue: 15)).flags
                        == 0x7800
                )
            }

            @Test
            func `each option bit occupies its RFC 1035 position`() {
                #expect(Header(id: 0, kind: .query, options: .authoritativeAnswer).flags == 0x0400)
                #expect(Header(id: 0, kind: .query, options: .truncation).flags == 0x0200)
                #expect(Header(id: 0, kind: .query, options: .recursionDesired).flags == 0x0100)
                #expect(Header(id: 0, kind: .query, options: .recursionAvailable).flags == 0x0080)
                #expect(
                    Header(
                        id: 0,
                        kind: .query,
                        options: [
                            .authoritativeAnswer, .truncation, .recursionDesired, .recursionAvailable,
                        ]
                    ).flags == 0x0780
                )
            }

            @Test
            func `rcode packs into the low four bits`() {
                #expect(Header(id: 0, kind: .query, rcode: .noError).flags == 0x0000)
                #expect(Header(id: 0, kind: .query, rcode: .formatError).flags == 0x0001)
                #expect(Header(id: 0, kind: .query, rcode: .serverFailure).flags == 0x0002)
                #expect(Header(id: 0, kind: .query, rcode: .nameError).flags == 0x0003)
                #expect(Header(id: 0, kind: .query, rcode: .notImplemented).flags == 0x0004)
                #expect(Header(id: 0, kind: .query, rcode: .refused).flags == 0x0005)
                #expect(
                    Header(id: 0, kind: .query, rcode: IETF.RFC.`1035`.Message.Header.Rcode(rawValue: 15)).flags
                        == 0x000F
                )
            }

            @Test
            func `RFC 4035 section 3.2: the AD and CD bits are options that round-trip`() throws {
                #expect(Header(id: 0, kind: .response, options: .authenticData).flags == 0x8020)
                #expect(Header(id: 0, kind: .query, options: .checkingDisabled).flags == 0x0010)
                #expect(try Header(id: 0, flags: 0x8020).options == .authenticData)
                #expect(try Header(id: 0, flags: 0x0010).options == .checkingDisabled)
                #expect(
                    try Header(id: 0, flags: 0x81B0).options
                        == [.recursionDesired, .recursionAvailable, .authenticData, .checkingDisabled]
                )
            }

            @Test
            func `flags never emits the reserved Z bit`() {
                let header = Header(
                    id: 0xFFFF,
                    kind: .response,
                    opcode: IETF.RFC.`1035`.Message.Header.Opcode(rawValue: 15),
                    rcode: IETF.RFC.`1035`.Message.Header.Rcode(rawValue: 15),
                    options: [.authoritativeAnswer, .truncation, .recursionDesired, .recursionAvailable, .authenticData, .checkingDisabled]
                )
                #expect(header.flags & 0x0040 == 0)
                #expect(header.flags == 0xFFBF)
            }

            @Test
            func `decoding rejects a nonzero Z`() {
                #expect(throws: IETF.RFC.`1035`.Message.Failure.nonzeroReserved) {
                    _ = try Header(id: 0, flags: 0x0140)
                }
            }

            @Test
            func `decodes the captured response flags word`() throws {
                let header = try Header(id: 0x2b7d, flags: 0x8180)
                #expect(header.id == 0x2b7d)
                #expect(header.kind == .response)
                #expect(header.opcode == .query)
                #expect(header.rcode == .noError)
                #expect(header.options == [.recursionDesired, .recursionAvailable])
            }

            @Test
            func `flags encode and decode round-trips`() throws {
                let headers = [
                    Header(id: 0x0000, kind: .query),
                    Header(id: 0xABCD, kind: .response, options: [.recursionDesired, .recursionAvailable]),
                    Header(id: 0x1000, kind: .query, opcode: .status, options: .recursionDesired),
                    Header(
                        id: 0x7FFF,
                        kind: .response,
                        opcode: .inverseQuery,
                        rcode: .refused,
                        options: [.authoritativeAnswer, .truncation]
                    ),
                ]
                for header in headers {
                    let round = try Header(id: header.id, flags: header.flags)
                    #expect(round == header)
                    #expect(round.flags == header.flags)
                }
            }
        }
    }
#endif
