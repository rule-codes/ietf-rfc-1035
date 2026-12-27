import Byte
import IETF_RFC_1035
import Testing

enum `IETF.RFC.1035.CharacterString Tests` {}

extension `IETF.RFC.1035.CharacterString Tests` {
    @Suite
    struct `RFC 1035 CharacterString Tests` {

        @Test
        func `A character-string holds up to 255 octets`() throws {
            let text = try IETF.RFC.`1035`.CharacterString("v=spf1 -all")
            #expect(text.bytes.count == 11)
            #expect(IETF.RFC.`1035`.CharacterString.maxLength == 255)
        }

        @Test
        func `A character-string longer than 255 octets is rejected`() {
            let tooLong = [Byte](repeating: Byte(bitPattern: 0x61), count: 256)
            #expect(throws: IETF.RFC.`1035`.CharacterString.Error.tooLong(256)) {
                _ = try IETF.RFC.`1035`.CharacterString(bytes: tooLong)
            }
        }

        @Test
        func `A character-string of 255 octets is the longest`() throws {
            let longest = [Byte](repeating: Byte(bitPattern: 0x61), count: 255)
            #expect(try IETF.RFC.`1035`.CharacterString(bytes: longest).bytes == longest)
            #expect(
                IETF.RFC.`1035`.CharacterString.Error.tooLong(256).description
                    == "<character-string> is too long (256 bytes, maximum 255)"
            )
        }
    }
}
