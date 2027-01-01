extension IETF.RFC.`1035`.Message {

    public enum Error: Swift::Error, Sendable, Equatable {

        case sectionTooLong(_ count: Int)

        case tooManyQuestions(_ count: Int)
    }
}

extension IETF.RFC.`1035`.Message.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .sectionTooLong(let count):
            return "Message section has too many entries (\(count), maximum 65535)"

        case .tooManyQuestions(let count):
            return "Standard query has too many questions (\(count), maximum 1)"
        }
    }
}

extension IETF.RFC.`1035`.Message.Error: Swift.Hashable {}
