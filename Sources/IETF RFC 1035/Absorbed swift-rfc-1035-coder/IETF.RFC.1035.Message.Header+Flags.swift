#if Coder
    extension IETF.RFC.`1035`.Message.Header {

        static let qrMask: UInt16 = 0x8000

        static let opcodeMask: UInt16 = 0x7800

        static let opcodeShift: UInt16 = 11

        static let reservedMask: UInt16 = 0x0040

        static let rcodeMask: UInt16 = 0x000F
    }

    extension IETF.RFC.`1035`.Message.Header.Options {

        static let mask: UInt16 = 0x07B0

        var flags: UInt16 {
            rawValue & Self.mask
        }
    }

    extension IETF.RFC.`1035`.Message.Header.Opcode {

        var flags: UInt16 {
            (UInt16(rawValue) << IETF.RFC.`1035`.Message.Header.opcodeShift)
                & IETF.RFC.`1035`.Message.Header.opcodeMask
        }
    }

    extension IETF.RFC.`1035`.Message.Header.Rcode {

        var flags: UInt16 {
            UInt16(rawValue) & IETF.RFC.`1035`.Message.Header.rcodeMask
        }
    }

    extension IETF.RFC.`1035`.Message.Header {

        public var flags: UInt16 {
            var word: UInt16 = 0
            if kind == .response { word |= Self.qrMask }
            word |= opcode.flags
            word |= options.flags
            word |= rcode.flags
            return word
        }

        public init(id: UInt16, flags: UInt16) throws(IETF.RFC.`1035`.Message.Failure) {
            guard flags & Self.reservedMask == 0 else {
                throw .nonzeroReserved
            }
            let kind: Kind = (flags & Self.qrMask) != 0 ? .response : .query
            let opcode = Opcode(rawValue: UInt8(truncatingIfNeeded: (flags & Self.opcodeMask) >> Self.opcodeShift))
            let options = Options(rawValue: flags & Options.mask)
            let rcode = Rcode(rawValue: UInt8(truncatingIfNeeded: flags & Self.rcodeMask))
            self.init(id: id, kind: kind, opcode: opcode, rcode: rcode, options: options)
        }
    }
#endif
