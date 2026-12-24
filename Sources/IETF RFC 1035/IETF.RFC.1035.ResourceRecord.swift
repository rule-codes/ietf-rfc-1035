import Product_Macro

extension IETF.RFC.`1035` {

    @Memberwise
    public struct ResourceRecord: Sendable, Hashable {

        public let name: IETF.RFC.`1035`.Domain

        public let type: IETF.RFC.`1035`.RecordType

        public let `class`: IETF.RFC.`1035`.RecordClass

        public let ttl: UInt32

        public let data: IETF.RFC.`1035`.ResourceRecord.Data
    }
}
