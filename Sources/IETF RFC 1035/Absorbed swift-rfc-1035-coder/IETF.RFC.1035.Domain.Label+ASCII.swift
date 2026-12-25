#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
    public import Byte

    extension IETF.RFC.`1035`.Domain.Label: ASCII.Parseable {}

    extension IETF.RFC.`1035`.Domain.Label: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            let raw = value.rawValue
            for byte in raw.utf8 { buffer.append(ASCII.Code(byte)) }
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            let raw = value.rawValue
            buffer.append(contentsOf: raw.utf8.lazy.map(Byte.init(bitPattern:)))
        }
    }
#endif
