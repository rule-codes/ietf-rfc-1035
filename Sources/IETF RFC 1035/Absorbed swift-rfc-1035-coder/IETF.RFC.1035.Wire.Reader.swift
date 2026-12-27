#if Coder
    import Binary
    import Byte

    extension IETF.RFC.`1035`.Wire {

        struct Reader {
            let bytes: [Byte]

            var rest: ArraySlice<Byte>

            init(_ bytes: [Byte]) {
                self.bytes = bytes
                self.rest = bytes[...]
            }
        }
    }

    extension IETF.RFC.`1035`.Wire.Reader {

        mutating func uint16() throws(IETF.RFC.`1035`.Message.Failure) -> UInt16 {
            guard let value = UInt16(bytes: rest.prefix(2), endianness: .big) else { throw .truncated }
            rest = rest.dropFirst(2)
            return value
        }

        mutating func uint32() throws(IETF.RFC.`1035`.Message.Failure) -> UInt32 {
            guard let value = UInt32(bytes: rest.prefix(4), endianness: .big) else { throw .truncated }
            rest = rest.dropFirst(4)
            return value
        }

        mutating func take(_ count: UInt16) throws(IETF.RFC.`1035`.Message.Failure) -> [Byte] {
            let slice = rest.prefix(Int(count))
            guard slice.count == Int(count) else { throw .truncated }
            rest = rest.dropFirst(Int(count))
            return Array(slice)
        }

        func expectEnd() throws(IETF.RFC.`1035`.Message.Failure) {
            guard rest.isEmpty else { throw .trailingData(rest.count) }
        }
    }

    extension IETF.RFC.`1035`.Wire.Reader {

        private static var discriminantMask: UInt8 { 0xC0 }

        private static var pointerDiscriminant: UInt8 { 0xC0 }

        private static var lengthMask: UInt8 { 0x3F }

        mutating func name() throws(IETF.RFC.`1035`.Message.Failure) -> IETF.RFC.`1035`.Domain {
            var labels: [IETF.RFC.`1035`.Domain.Label] = []
            var totalLength = 0
            var cursor = rest
            var followedPointer = false
            var lowestPointerPosition = Int.max

            while true {
                let position = cursor.startIndex
                guard let lengthOctet = cursor.popFirst()?.bitPattern else { throw .truncated }

                switch lengthOctet & Self.discriminantMask {
                case 0x00:
                    let labelLength = lengthOctet & Self.lengthMask
                    if labelLength == 0 {
                        if !followedPointer { rest = cursor }
                        return try Self.domain(labels)
                    }
                    let label = try IETF.RFC.`1035`.Domain.Label(from: &cursor, length: labelLength)
                    totalLength &+= 1 &+ Int(labelLength)
                    guard totalLength <= IETF.RFC.`1035`.Domain.Limits.maxLength else {
                        throw .nameTooLong
                    }
                    labels.append(label)

                case Self.pointerDiscriminant:
                    guard let low = cursor.popFirst()?.bitPattern else { throw .truncated }
                    let offset = Int(UInt16(lengthOctet & Self.lengthMask) << 8 | UInt16(low))
                    guard offset < position else { throw .pointerNotBackward }
                    guard position < lowestPointerPosition else { throw .pointerLoop }
                    lowestPointerPosition = position
                    if !followedPointer {
                        rest = cursor
                        followedPointer = true
                    }
                    cursor = bytes.dropFirst(offset)

                default:
                    throw .reservedLabelBits
                }
            }
        }

        private static func domain(
            _ labels: [IETF.RFC.`1035`.Domain.Label]
        ) throws(IETF.RFC.`1035`.Message.Failure) -> IETF.RFC.`1035`.Domain {
            guard !labels.isEmpty else { return .root }
            do throws(IETF.RFC.`1035`.Domain.Error) {
                return try IETF.RFC.`1035`.Domain(labels: labels)
            } catch {
                throw .invalidDomain(error)
            }
        }
    }

    extension IETF.RFC.`1035`.Wire.Reader {

        mutating func question() throws(IETF.RFC.`1035`.Message.Failure) -> IETF.RFC.`1035`.Question {
            let name = try self.name()
            let type = IETF.RFC.`1035`.RecordType(rawValue: try uint16())
            let recordClass = IETF.RFC.`1035`.RecordClass(rawValue: try uint16())
            return IETF.RFC.`1035`.Question(name: name, type: type, class: recordClass)
        }

        private mutating func address(_ rdlength: UInt16) throws(IETF.RFC.`1035`.Message.Failure) -> IETF.RFC.`1035`.ResourceRecord.A {
            let octets = try take(rdlength)
            do throws(IETF.RFC.`1035`.ResourceRecord.A.Error) {
                return try IETF.RFC.`1035`.ResourceRecord.A(octets: octets)
            } catch {
                throw .rdataLengthMismatch
            }
        }

        mutating func recordData(
            type: IETF.RFC.`1035`.RecordType,
            rdlength: UInt16,
            rdataEnd: Int
        ) throws(IETF.RFC.`1035`.Message.Failure) -> IETF.RFC.`1035`.ResourceRecord.Data {
            switch type {
            case .a:
                return .a(try address(rdlength))

            case .ns:
                return .ns(try name())

            case .cname:
                return .cname(try name())

            case .ptr:
                return .ptr(try name())

            case .mx:
                let preference = try uint16()
                let exchange = try name()
                return .mx(preference: preference, exchange: exchange)

            case .soa:
                let mname = try name()
                let rname = try name()
                let serial = try uint32()
                let refresh = try uint32()
                let retry = try uint32()
                let expire = try uint32()
                let minimum = try uint32()
                return .soa(
                    IETF.RFC.`1035`.ResourceRecord.SOA(
                        mname: mname,
                        rname: rname,
                        serial: serial,
                        refresh: refresh,
                        retry: retry,
                        expire: expire,
                        minimum: minimum
                    )
                )

            case .txt:
                var strings: [IETF.RFC.`1035`.CharacterString] = []
                while rest.startIndex < rdataEnd, let length = rest.popFirst()?.bitPattern {
                    strings.append(try IETF.RFC.`1035`.CharacterString(from: &self, length: length))
                }
                return .txt(strings)

            default:
                return .opaque(try take(rdlength))
            }
        }
    }
#endif
