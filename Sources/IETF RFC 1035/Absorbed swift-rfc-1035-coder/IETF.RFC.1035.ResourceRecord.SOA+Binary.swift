#if Coder
    public import Binary
    public import Byte

    extension IETF.RFC.`1035`.ResourceRecord.SOA: Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            IETF.RFC.`1035`.Wire.appendName(value.mname, into: &buffer)
            IETF.RFC.`1035`.Wire.appendName(value.rname, into: &buffer)
            value.serial.bytes(into: &buffer, endianness: .big)
            value.refresh.bytes(into: &buffer, endianness: .big)
            value.retry.bytes(into: &buffer, endianness: .big)
            value.expire.bytes(into: &buffer, endianness: .big)
            value.minimum.bytes(into: &buffer, endianness: .big)
        }
    }
#endif
