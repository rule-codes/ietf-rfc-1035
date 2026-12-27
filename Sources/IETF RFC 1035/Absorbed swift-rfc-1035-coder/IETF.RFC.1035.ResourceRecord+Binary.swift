#if Coder
    public import Binary
    public import Byte

    extension IETF.RFC.`1035`.ResourceRecord: Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            IETF.RFC.`1035`.Wire.appendName(value.name, into: &buffer)
            value.type.serialize(into: &buffer)
            value.`class`.serialize(into: &buffer)
            value.ttl.bytes(into: &buffer, endianness: .big)

            UInt16(truncatingIfNeeded: value.data.octetCount).bytes(into: &buffer, endianness: .big)
            IETF.RFC.`1035`.ResourceRecord.Data.serialize(value.data, into: &buffer)
        }
    }
#endif
