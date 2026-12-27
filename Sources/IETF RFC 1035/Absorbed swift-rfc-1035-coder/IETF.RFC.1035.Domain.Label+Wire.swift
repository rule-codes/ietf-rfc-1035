#if Coder
    import Byte

    extension IETF.RFC.`1035`.Domain.Label {

        init(
            from wire: inout ArraySlice<Byte>,
            length: UInt8
        ) throws(IETF.RFC.`1035`.Message.Failure) {
            let octets = wire.prefix(Int(length))
            guard octets.count == Int(length) else { throw .truncated }
            wire = wire.dropFirst(Int(length))
            self.init(__unchecked: (), rawValue: Self.presentation(of: octets))
        }
    }
#endif
