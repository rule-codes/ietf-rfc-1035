import Byte
import IETF_RFC_1035
import Testing

@Suite
struct `IETF.RFC.1035.Domain.Label.Error Tests` {

    @Test(arguments: [
        (IETF.RFC.`1035`.Domain.Label.Error.empty, "Domain label cannot be empty"),
        (.tooLong(64, label: "aa"), "Domain label 'aa' is too long (64 bytes, maximum 63)"),
        (
            .invalidCharacters("a_b", byte: Byte(bitPattern: 0x5F), reason: "no underscore"),
            "Domain label 'a_b' has invalid byte 0x5f: no underscore"
        ),
        (.startsWithHyphen("-a"), "Domain label '-a' cannot start with a hyphen"),
        (.endsWithHyphen("a-"), "Domain label 'a-' cannot end with a hyphen"),
        (.startsWithDigit("3a"), "Domain label '3a' must start with a letter (RFC 1035)"),
    ])
    func `each error says what is wrong with the label`(error: IETF.RFC.`1035`.Domain.Label.Error, text: String) {
        #expect(error.description == text)
    }
}
