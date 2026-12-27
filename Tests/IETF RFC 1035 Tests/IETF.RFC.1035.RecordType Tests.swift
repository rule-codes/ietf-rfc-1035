import IETF_RFC_1035
import Testing

@Suite
struct `IETF.RFC.1035.RecordType Tests` {

    @Test(arguments: [
        (IETF.RFC.`1035`.RecordType.a, 1, "A"),
        (.ns, 2, "NS"),
        (.md, 3, "MD"),
        (.mf, 4, "MF"),
        (.cname, 5, "CNAME"),
        (.soa, 6, "SOA"),
        (.mb, 7, "MB"),
        (.mg, 8, "MG"),
        (.mr, 9, "MR"),
        (.null, 10, "NULL"),
        (.wks, 11, "WKS"),
        (.ptr, 12, "PTR"),
        (.hinfo, 13, "HINFO"),
        (.minfo, 14, "MINFO"),
        (.mx, 15, "MX"),
        (.txt, 16, "TXT"),
        (.axfr, 252, "AXFR"),
        (.mailb, 253, "MAILB"),
        (.maila, 254, "MAILA"),
        (.any, 255, "*"),
        (IETF.RFC.`1035`.RecordType(rawValue: 28), 28, "TYPE28"),
    ])
    func `a type has the value and the mnemonic of section 3.2.2`(type: IETF.RFC.`1035`.RecordType, value: UInt16, text: String) {
        #expect(type.rawValue == value)
        #expect(type.description == text)
        #expect(type == IETF.RFC.`1035`.RecordType(rawValue: value))
    }
}
