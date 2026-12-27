#if Coder
    import Byte

    extension IETF.RFC.`1035`.CharacterString {

        init(
            from reader: inout IETF.RFC.`1035`.Wire.Reader,
            length: UInt8
        ) throws(IETF.RFC.`1035`.Message.Failure) {
            self.init(__unchecked: (), bytes: try reader.take(UInt16(length)))
        }
    }
#endif
