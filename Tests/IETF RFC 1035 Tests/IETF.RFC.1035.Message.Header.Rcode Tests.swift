import IETF_RFC_1035
import Testing

@Suite
struct `IETF.RFC.1035.Message.Header.Rcode Tests` {

    @Test(arguments: [
        (IETF.RFC.`1035`.Message.Header.Rcode.noError, 0, "NoError"),
        (.formatError, 1, "FormErr"),
        (.serverFailure, 2, "ServFail"),
        (.nameError, 3, "NXDomain"),
        (.notImplemented, 4, "NotImp"),
        (.refused, 5, "Refused"),
        (IETF.RFC.`1035`.Message.Header.Rcode(rawValue: 6), 6, "RCODE6"),
    ])
    func `a response code has the value of section 4.1.1`(code: IETF.RFC.`1035`.Message.Header.Rcode, value: UInt8, text: String) {
        #expect(code.rawValue == value)
        #expect(code.description == text)
    }
}
