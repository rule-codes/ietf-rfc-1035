extension IETF.RFC.`1035` {

    public struct Question: Sendable, Hashable {

        public let name: IETF.RFC.`1035`.Domain

        public let type: IETF.RFC.`1035`.RecordType

        public let `class`: IETF.RFC.`1035`.RecordClass

        public init(
            name: IETF.RFC.`1035`.Domain,
            type: IETF.RFC.`1035`.RecordType,
            `class`: IETF.RFC.`1035`.RecordClass = .internet
        ) {
            self.name = name
            self.type = type
            self.`class` = `class`
        }
    }
}
