extension IETF.RFC.`1035` {

    public struct ResourceRecord: Sendable, Hashable {

        public let name: IETF.RFC.`1035`.Domain

        public let type: IETF.RFC.`1035`.RecordType

        public let `class`: IETF.RFC.`1035`.RecordClass

        public let ttl: UInt32

        public let data: IETF.RFC.`1035`.ResourceRecord.Data

        init(
            __unchecked _: Void,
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

extension IETF.RFC.`1035`.ResourceRecord {

    public static let maxDataLength = 65535

    public init(
        name: IETF.RFC.`1035`.Domain,
        type: IETF.RFC.`1035`.RecordType,
        `class`: IETF.RFC.`1035`.RecordClass,
        ttl: UInt32,
        data: IETF.RFC.`1035`.ResourceRecord.Data
    ) throws(Error) {
        switch data {
        case .txt, .opaque:
            let length = data.octetCount
            guard length <= Self.maxDataLength else {
                throw .dataTooLong(length)
            }

        case .a, .ns, .cname, .ptr, .mx, .soa:
            break
        }
        self.init(__unchecked: (), name: name, type: type, class: `class`, ttl: ttl, data: data)
    }
}
