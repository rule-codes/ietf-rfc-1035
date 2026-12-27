import IETF_RFC_1035
import Testing

@Suite
struct `IETF.RFC.1035.RecordClass Tests` {

    @Test(arguments: [
        (IETF.RFC.`1035`.RecordClass.internet, 1, "IN"),
        (.csnet, 2, "CS"),
        (.chaos, 3, "CH"),
        (.hesiod, 4, "HS"),
        (.any, 255, "*"),
        (IETF.RFC.`1035`.RecordClass(rawValue: 254), 254, "CLASS254"),
    ])
    func `a class has the value and the mnemonic of section 3.2.4`(class: IETF.RFC.`1035`.RecordClass, value: UInt16, text: String) {
        #expect(`class`.rawValue == value)
        #expect(`class`.description == text)
        #expect(`class` == IETF.RFC.`1035`.RecordClass(rawValue: value))
    }
}
