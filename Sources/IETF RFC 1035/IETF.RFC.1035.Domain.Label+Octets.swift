public import Byte

extension IETF.RFC.`1035`.Domain.Label {

    @inlinable
    public init(octets: some Swift::Collection<Byte>) throws(Error) {
        guard !octets.isEmpty else {
            throw Error.empty
        }

        let presentation = Self.presentation(of: octets)
        guard octets.count <= IETF.RFC.`1035`.Domain.Limits.maxLabelLength else {
            throw Error.tooLong(octets.count, label: presentation)
        }

        self.init(__unchecked: (), rawValue: presentation)
    }

    @inlinable
    static func presentation(of octets: some Swift::Collection<Byte>) -> String {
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
                if value < 100 { presentation.append("0") }
                if value < 10 { presentation.append("0") }
                presentation.append(String(value))
            }
        }
        return presentation
    }

    public var octets: [Byte] {
        var octets: [Byte] = []
        octets.reserveCapacity(rawValue.utf8.count)
        forEachOctet { octets.append($0) }
        return octets
    }

    func forEachOctet(_ body: (Byte) -> Void) {
        var value: UInt8 = 0
        var digits = 0
        var isEscaped = false
        for scalar in rawValue.utf8 {
            if digits > 0 {
                value = value &* 10 &+ (scalar &- 0x30)
                digits &-= 1
                if digits == 0 { body(Byte(bitPattern: value)) }
            } else if isEscaped {
                isEscaped = false
                if (0x30...0x39).contains(scalar) {
                    value = scalar &- 0x30
                    digits = 2
                } else {
                    body(Byte(bitPattern: scalar))
                }
            } else if scalar == 0x5C {
                isEscaped = true
            } else {
                body(Byte(bitPattern: scalar))
            }
        }
    }

    var octetCount: Int {
        var count = 0
        forEachOctet { _ in count &+= 1 }
        return count
    }
}
