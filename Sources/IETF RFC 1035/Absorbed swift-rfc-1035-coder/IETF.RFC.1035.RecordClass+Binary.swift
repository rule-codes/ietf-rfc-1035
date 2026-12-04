#if Coder
    import Binary
    import Byte

    extension IETF.RFC.`1035`.RecordClass {

        func serialize<Buffer: RangeReplaceableCollection>(
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            let raw = rawValue
            buffer.append(contentsOf: raw.bytes(endianness: .big))
        }
    }
#endif
