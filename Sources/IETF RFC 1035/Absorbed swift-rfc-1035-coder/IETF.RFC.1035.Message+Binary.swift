#if Coder
    public import Binary
    public import Byte

    extension IETF.RFC.`1035`.Message: Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            value.header.id.bytes(into: &buffer, endianness: .big)
            value.header.flags.bytes(into: &buffer, endianness: .big)
            UInt16(truncatingIfNeeded: value.questions.count).bytes(into: &buffer, endianness: .big)
            UInt16(truncatingIfNeeded: value.answers.count).bytes(into: &buffer, endianness: .big)
            UInt16(truncatingIfNeeded: value.authority.count).bytes(into: &buffer, endianness: .big)
            UInt16(truncatingIfNeeded: value.additional.count).bytes(into: &buffer, endianness: .big)

            for question in value.questions {
                IETF.RFC.`1035`.Question.serialize(question, into: &buffer)
            }
            for record in value.answers {
                IETF.RFC.`1035`.ResourceRecord.serialize(record, into: &buffer)
            }
            for record in value.authority {
                IETF.RFC.`1035`.ResourceRecord.serialize(record, into: &buffer)
            }
            for record in value.additional {
                IETF.RFC.`1035`.ResourceRecord.serialize(record, into: &buffer)
            }
        }
    }
#endif
