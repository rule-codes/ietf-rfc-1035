public import Byte

extension IETF.RFC.`1035`.ResourceRecord {

    public struct A: Sendable, Hashable {

        let first: Byte
        let second: Byte
        let third: Byte
        let fourth: Byte

        init(__unchecked _: Void, _ first: Byte, _ second: Byte, _ third: Byte, _ fourth: Byte) {
            self.first = first
            self.second = second
            self.third = third
            self.fourth = fourth
        }
    }
}

extension IETF.RFC.`1035`.ResourceRecord.A {

    public static let octetCount = 4

    public var octets: [Byte] {
        [first, second, third, fourth]
    }

    public init(_ a: UInt8, _ b: UInt8, _ c: UInt8, _ d: UInt8) {
        self.init(
            __unchecked: (),
            Byte(bitPattern: a),
            Byte(bitPattern: b),
            Byte(bitPattern: c),
            Byte(bitPattern: d)
        )
    }

    public init(octets: [Byte]) throws(Error) {
        guard octets.count == Self.octetCount else {
            throw .invalidOctetCount(octets.count)
        }
        self.init(__unchecked: (), octets[0], octets[1], octets[2], octets[3])
    }
}

extension IETF.RFC.`1035`.ResourceRecord.A: CustomStringConvertible {

    public var description: String {
        "\(first.bitPattern).\(second.bitPattern).\(third.bitPattern).\(fourth.bitPattern)"
    }
}
