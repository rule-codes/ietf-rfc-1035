public import Byte

extension IETF.RFC.`1035`.ResourceRecord {

    public enum Data: Sendable, Hashable {

        case a(IETF.RFC.`1035`.ResourceRecord.A)

        case ns(IETF.RFC.`1035`.Domain)

        case cname(IETF.RFC.`1035`.Domain)

        case ptr(IETF.RFC.`1035`.Domain)

        case mx(preference: UInt16, exchange: IETF.RFC.`1035`.Domain)

        case txt([IETF.RFC.`1035`.CharacterString])

        case soa(IETF.RFC.`1035`.ResourceRecord.SOA)

        case opaque([Byte])
    }
}
