import Byte
import IETF_RFC_1035
import Testing

@Suite
struct `IETF.RFC.1035.Domain.Label Tests` {
    private typealias Label = IETF.RFC.`1035`.Domain.Label

    @Test
    func `every letter, digit and hyphen has its place in a label`() throws {
        for byte in UInt8.min...UInt8.max {
            let scalar = Unicode.Scalar(byte)
            let bytes = [0x61, byte, 0x7A].map(Byte.init(bitPattern:))
            if ("a"..."z").contains(scalar) || ("A"..."Z").contains(scalar) || ("0"..."9").contains(scalar)
                || scalar == "-"
            {
                #expect(try Label(ascii: bytes).rawValue == "a\(scalar)z")
            } else {
                #expect(
                    throws: Label.Error.invalidCharacters(
                        String(decoding: bytes.map(\.bitPattern), as: UTF8.self),
                        byte: Byte(bitPattern: byte),
                        reason: "Only letters, digits, and hyphens allowed"
                    )
                ) {
                    try Label(ascii: bytes)
                }
            }
        }
    }

    @Test
    func `a label has 1 to 63 octets`() throws {
        let longest = String(repeating: "a", count: 63)
        #expect(try Label(longest).rawValue == longest)
        #expect(throws: Label.Error.tooLong(64, label: longest + "a")) { try Label(longest + "a") }
        #expect(throws: Label.Error.empty) { try Label("") }
        #expect(try Label("a").description == "a")
    }

    @Test
    func `a label may end with a digit`() throws {
        #expect(try Label("a1").rawValue == "a1")
    }

    @Test
    func `a label equals its text without regard to case, from either side`() throws {
        let label = try Label("Example")
        #expect(label == "eXAMPLE")
        #expect("eXAMPLE" == label)
        #expect(!(label == "other"))
        #expect(!("other" == label))
        #expect(try label != Label("other"))
    }
}
