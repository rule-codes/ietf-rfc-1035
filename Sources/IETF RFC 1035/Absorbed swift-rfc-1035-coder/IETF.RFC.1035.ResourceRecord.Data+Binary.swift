#if Coder
    public import Binary
    public import Byte

    extension IETF.RFC.`1035`.ResourceRecord.Data: Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            switch value {
            case .a(let address):
                IETF.RFC.`1035`.ResourceRecord.A.serialize(address, into: &buffer)

            case .ns(let name), .cname(let name), .ptr(let name):
                IETF.RFC.`1035`.Wire.appendName(name, into: &buffer)

            case .mx(let preference, let exchange):
                preference.bytes(into: &buffer, endianness: .big)
                IETF.RFC.`1035`.Wire.appendName(exchange, into: &buffer)

            case .txt(let strings):
                for string in strings {
                    IETF.RFC.`1035`.CharacterString.serialize(string, into: &buffer)
                }

            case .soa(let soa):
                IETF.RFC.`1035`.ResourceRecord.SOA.serialize(soa, into: &buffer)

            case .opaque(let bytes):
                buffer.append(contentsOf: bytes)
            }
        }

        var encodedLength: Int {
            switch self {
            case .a:
                return 4

            case .ns(let name), .cname(let name), .ptr(let name):
                return IETF.RFC.`1035`.Wire.nameLength(name)

            case .mx(_, let exchange):
                return 2 + IETF.RFC.`1035`.Wire.nameLength(exchange)

            case .txt(let strings):
                return strings.reduce(0) { $0 + 1 + $1.bytes.count }

            case .soa(let soa):
                return IETF.RFC.`1035`.Wire.nameLength(soa.mname)
                    + IETF.RFC.`1035`.Wire.nameLength(soa.rname)
                    + 20

            case .opaque(let bytes):
                return bytes.count
            }
        }
    }
#endif
