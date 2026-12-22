extension IETF.RFC.`1035`.ResourceRecord.A {

    public enum Error: Swift::Error, Sendable, Equatable {

        case invalidOctetCount(_ count: Int)
    }
}

extension IETF.RFC.`1035`.ResourceRecord.A.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .invalidOctetCount(let count):
            return "A record address requires exactly 4 octets (got \(count))"
        }
    }
}

extension IETF.RFC.`1035`.ResourceRecord.A.Error: Swift.Hashable {}
