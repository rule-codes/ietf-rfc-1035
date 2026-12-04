extension IETF.RFC.`1035` {

    public struct ResourceRecord: Sendable, Hashable {

        public let name: IETF.RFC.`1035`.Domain

        public let type: IETF.RFC.`1035`.RecordType

        public let `class`: IETF.RFC.`1035`.RecordClass

        public let ttl: UInt32

        public let data: IETF.RFC.`1035`.ResourceRecord.Data

        public init(
            name: IETF.RFC.`1035`.Domain,
            type: IETF.RFC.`1035`.RecordType,
            `class`: IETF.RFC.`1035`.RecordClass,
            ttl: UInt32,
            data: IETF.RFC.`1035`.ResourceRecord.Data
        ) {
            self.name = name
            self.type = type
            self.`class` = `class`
            self.ttl = ttl
            self.data = data
        }
    }
}
