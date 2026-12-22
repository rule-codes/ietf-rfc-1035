#if Coder
    import Binary
    import Byte

    extension IETF.RFC.`1035`.RecordType {

        func serialize<Buffer: RangeReplaceableCollection>(
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            let raw = rawValue
            raw.bytes(into: &buffer, endianness: .big)
        }
    }
#endif
