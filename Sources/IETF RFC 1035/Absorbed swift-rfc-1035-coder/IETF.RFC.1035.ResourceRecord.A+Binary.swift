#if Coder
    public import Binary
    public import Byte

    extension IETF.RFC.`1035`.ResourceRecord.A: Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            buffer.append(value.first)
            buffer.append(value.second)
            buffer.append(value.third)
            buffer.append(value.fourth)
        }
    }
#endif
