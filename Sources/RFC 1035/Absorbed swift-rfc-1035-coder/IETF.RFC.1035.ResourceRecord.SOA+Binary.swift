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
            buffer.append(contentsOf: value.serial.bytes(endianness: .big))
            buffer.append(contentsOf: value.refresh.bytes(endianness: .big))
            buffer.append(contentsOf: value.retry.bytes(endianness: .big))
            buffer.append(contentsOf: value.expire.bytes(endianness: .big))
            buffer.append(contentsOf: value.minimum.bytes(endianness: .big))
        }
    }
#endif
