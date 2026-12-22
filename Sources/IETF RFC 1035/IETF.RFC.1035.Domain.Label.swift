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
        lhs.folded == rhs.lowercased()
    }

    public static func == (lhs: String, rhs: Self) -> Bool {
        lhs.lowercased() == rhs.folded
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
        guard let firstByte = bytes.first else {
            throw Error.empty
        }

        var count = 0
        var lastByte = firstByte

        for byte in bytes {
            count += 1
            lastByte = byte

            let code: ASCII.Code
            do throws(ASCII.Code.Error) {
                code = try ASCII.Code(byte)
            } catch {
                let string = String(decoding: bytes, as: UTF8.self)
                throw Error.invalidCharacters(
                    string,
                    byte: byte,
                    reason: "Only letters, digits, and hyphens allowed"
                )
            }
            let validInterior = code.isLetter || code.isDigit || code == ASCII.Code.hyphen
            guard validInterior else {
                let string = String(decoding: bytes, as: UTF8.self)
                throw Error.invalidCharacters(
                    string,
                    byte: byte,
                    reason: "Only letters, digits, and hyphens allowed"
                )
            }
        }

        guard count <= IETF.RFC.`1035`.Domain.Limits.maxLabelLength else {
            let string = String(decoding: bytes, as: UTF8.self)
            throw Error.tooLong(count, label: string)
        }

        let firstCode: ASCII.Code
        do throws(ASCII.Code.Error) {
            firstCode = try ASCII.Code(firstByte)
        } catch {
            let string = String(decoding: bytes, as: UTF8.self)
            throw Error.invalidCharacters(
                string,
                byte: firstByte,
                reason: "Must start with a letter"
            )
        }
        guard firstCode.isLetter else {
            let string = String(decoding: bytes, as: UTF8.self)
            if firstCode == ASCII.Code.hyphen {
                throw Error.startsWithHyphen(string)
            } else if firstCode.isDigit {
                throw Error.startsWithDigit(string)
            } else {
                throw Error.invalidCharacters(
                    string,
                    byte: firstByte,
                    reason: "Must start with a letter"
                )
            }
        }

        let lastCode: ASCII.Code
        do throws(ASCII.Code.Error) {
            lastCode = try ASCII.Code(lastByte)
        } catch {
            let string = String(decoding: bytes, as: UTF8.self)
            throw Error.invalidCharacters(
                string,
                byte: lastByte,
                reason: "Must end with a letter or digit"
            )
        }
        guard lastCode.isLetter || lastCode.isDigit else {
            let string = String(decoding: bytes, as: UTF8.self)
            if lastCode == ASCII.Code.hyphen {
                throw Error.endsWithHyphen(string)
            }
            throw Error.invalidCharacters(
                string,
                byte: lastByte,
                reason: "Must end with a letter or digit"
            )
        }
    }
}
