public import ASCII
public import Byte

extension IETF.RFC.`1035`.Domain {

    public struct Label: Sendable {

        public let rawValue: String

        @usableFromInline
        init(
            __unchecked _: Void,
            rawValue: String
        ) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`1035`.Domain.Label {

    var folded: String {
        let raw = rawValue
        return raw.lowercased()
    }
}

extension IETF.RFC.`1035`.Domain.Label: Hashable {

    public func hash(into hasher: inout Hasher) {
        hasher.combine(folded)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.folded == rhs.folded
    }

    public static func == (lhs: Self, rhs: String) -> Bool {
        lhs.folded.utf8.elementsEqual(ASCII.convert(rhs, to: .lower).utf8)
    }

    public static func == (lhs: String, rhs: Self) -> Bool {
        rhs == lhs
    }
}

extension IETF.RFC.`1035`.Domain.Label: CustomStringConvertible {

    public var description: String {
        rawValue
    }
}

extension IETF.RFC.`1035`.Domain.Label {

    @inlinable
    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(text: String(string))
    }

    @usableFromInline
    init(text: String) throws(Error) {
        try Self.validate(text.utf8.lazy.map(Byte.init(bitPattern:)))
        self.init(__unchecked: (), rawValue: text)
    }

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try Self.validate(bytes)
        self.init(__unchecked: (), rawValue: String(decoding: bytes, as: UTF8.self))
    }

    @inlinable
    static func validate<Bytes: Swift::Collection>(_ bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard let first = bytes.first else {
            throw Error.empty
        }

        var last = first
        for byte in bytes {
            guard isPermitted(byte) else {
                throw Error.invalidCharacters(
                    String(decoding: bytes, as: UTF8.self),
                    byte: byte,
                    reason: "Only letters, digits, and hyphens allowed"
                )
            }
            last = byte
        }

        let count = bytes.count
        guard count <= IETF.RFC.`1035`.Domain.Limits.maxLabelLength else {
            throw Error.tooLong(count, label: String(decoding: bytes, as: UTF8.self))
        }
        guard first != ASCII.Code.hyphen.byte else {
            throw Error.startsWithHyphen(String(decoding: bytes, as: UTF8.self))
        }
        guard ASCII.Classification.isLetter(first.bitPattern) else {
            throw Error.startsWithDigit(String(decoding: bytes, as: UTF8.self))
        }
        guard last != ASCII.Code.hyphen.byte else {
            throw Error.endsWithHyphen(String(decoding: bytes, as: UTF8.self))
        }
    }

    @inlinable
    static func isPermitted(_ byte: Byte) -> Bool {
        ASCII.Classification.isLetter(byte.bitPattern)
            || ASCII.Classification.isDigit(byte.bitPattern)
            || byte == ASCII.Code.hyphen.byte
    }
}
