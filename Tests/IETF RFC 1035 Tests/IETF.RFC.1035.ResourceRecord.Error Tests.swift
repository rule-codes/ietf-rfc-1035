import Byte
import IETF_RFC_1035
import Testing

@Suite
struct `IETF.RFC.1035.ResourceRecord.Error Tests` {
    private typealias Record = IETF.RFC.`1035`.ResourceRecord

    private func record(_ data: Record.Data) throws(Record.Error) -> Record {
        try Record(name: .root, type: .null, class: .internet, ttl: 0, data: data)
    }

    @Test
    func `record data holds at most 65535 octets`() throws {
        let longest = [Byte](repeating: Byte(bitPattern: 0x61), count: 65535)
        #expect(try record(.opaque(longest)).data == .opaque(longest))
        #expect(throws: Record.Error.dataTooLong(65536)) { try record(.opaque(longest + longest.prefix(1))) }
    }

    @Test
    func `each text of a record counts with its length octet`() throws {
        let texts = [IETF.RFC.`1035`.CharacterString](
            repeating: try IETF.RFC.`1035`.CharacterString(String(repeating: "a", count: 255)),
            count: 255
        )
        let last = try IETF.RFC.`1035`.CharacterString(String(repeating: "a", count: 254))
        #expect(try record(.txt(texts + [last])).data == .txt(texts + [last]))
        #expect(throws: Record.Error.dataTooLong(65536)) { try record(.txt(texts + texts.prefix(1))) }
    }

    @Test
    func `the error says the length and the maximum`() {
        #expect(
            Record.Error.dataTooLong(65536).description == "Resource record data is too long (65536 bytes, maximum 65535)"
        )
        #expect(Record.maxDataLength == 65535)
    }
}
