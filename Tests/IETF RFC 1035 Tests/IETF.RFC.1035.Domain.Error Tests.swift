import IETF_RFC_1035
import Testing

@Suite
struct `IETF.RFC.1035.Domain.Error Tests` {

    @Test(arguments: [
        (IETF.RFC.`1035`.Domain.Error.empty, "Domain name cannot be empty"),
        (.tooLong(256), "Domain name is too long (256 bytes, maximum 255)"),
        (.tooManyLabels, "Domain has too many labels (maximum 127)"),
        (.invalidLabel(.empty), "Invalid label: Domain label cannot be empty"),
    ])
    func `each error says what is wrong with the name`(error: IETF.RFC.`1035`.Domain.Error, text: String) {
        #expect(error.description == text)
    }
}
