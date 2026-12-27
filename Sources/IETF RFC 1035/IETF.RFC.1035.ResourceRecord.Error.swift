extension IETF.RFC.`1035`.ResourceRecord {

    public enum Error: Swift::Error, Sendable, Equatable {

        case dataTooLong(_ length: Int)
    }
}

extension IETF.RFC.`1035`.ResourceRecord.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .dataTooLong(let length):
            return "Resource record data is too long (\(length) bytes, maximum 65535)"
        }
    }
}

extension IETF.RFC.`1035`.ResourceRecord.Error: Swift.Hashable {}
