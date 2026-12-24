public import Byte

extension IETF.RFC.`1035`.Domain.Label {

    @inlinable
    public init(octets: some Swift::Collection<Byte>) throws(Error) {
        guard !octets.isEmpty else {
            throw Error.empty
        }

        var presentation = ""
        presentation.reserveCapacity(octets.count)
        for octet in octets {
            let value = octet.bitPattern
            switch value {
            case 0x2E, 0x5C:
                presentation.append("\\")
                presentation.append(Character(Unicode.Scalar(value)))

            case 0x21...0x7E:
                presentation.append(Character(Unicode.Scalar(value)))

            default:
                presentation.append("\\")
                let decimal = String(value)
                presentation.append(String(repeating: "0", count: 3 - decimal.count))
                presentation.append(decimal)
            }
        }

        guard octets.count <= IETF.RFC.`1035`.Domain.Limits.maxLabelLength else {
            throw Error.tooLong(octets.count, label: presentation)
        }

        self.init(__unchecked: (), rawValue: presentation)
    }

    public var octets: [Byte] {
        var octets: [Byte] = []
        octets.reserveCapacity(rawValue.utf8.count)
        forEachOctet { octets.append($0) }
        return octets
    }

    func forEachOctet(_ body: (Byte) -> Void) {
        var rest = rawValue.utf8[rawValue.utf8.startIndex...]
        while let scalar = rest.popFirst() {
            guard scalar == 0x5C, let next = rest.first else {
                body(Byte(bitPattern: scalar))
                continue
            }
            let digits = rest.prefix(3)
            if digits.count == 3, digits.allSatisfy({ (0x30...0x39).contains($0) }) {
                let value = digits.reduce(UInt16(0)) { $0 * 10 + UInt16($1 - 0x30) }
                body(Byte(bitPattern: UInt8(truncatingIfNeeded: value)))
                rest.removeFirst(3)
            } else {
                body(Byte(bitPattern: next))
                rest.removeFirst()
            }
        }
    }
}
