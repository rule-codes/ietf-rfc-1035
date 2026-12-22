#if Coder
    import Byte

    extension IETF.RFC.`1035`.Wire {

        static func appendName<Buffer: RangeReplaceableCollection>(
            _ domain: IETF.RFC.`1035`.Domain,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            for label in domain.labels {
                buffer.append(Byte(bitPattern: UInt8(Self.octetCount(label))))
                label.forEachOctet { buffer.append($0) }
            }
            buffer.append(Byte(bitPattern: 0))
        }

        static func octetCount(_ label: IETF.RFC.`1035`.Domain.Label) -> Int {
            var count = 0
            label.forEachOctet { _ in count += 1 }
            return count
        }

        static func nameLength(_ domain: IETF.RFC.`1035`.Domain) -> Int {
            domain.labels.reduce(1) { $0 + 1 + octetCount($1) }
        }
    }
#endif
