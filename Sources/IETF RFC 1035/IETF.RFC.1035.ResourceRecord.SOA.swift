import Product_Macro

extension IETF.RFC.`1035`.ResourceRecord {

    @Memberwise
    public struct SOA: Sendable, Hashable {

        public let mname: IETF.RFC.`1035`.Domain

        public let rname: IETF.RFC.`1035`.Domain

        public let serial: UInt32

        public let refresh: UInt32

        public let retry: UInt32

        public let expire: UInt32

        public let minimum: UInt32
    }
}
