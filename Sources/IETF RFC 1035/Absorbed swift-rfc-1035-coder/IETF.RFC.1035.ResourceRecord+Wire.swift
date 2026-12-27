#if Coder
    extension IETF.RFC.`1035`.ResourceRecord {

        init(from reader: inout IETF.RFC.`1035`.Wire.Reader) throws(IETF.RFC.`1035`.Message.Failure) {
            let name = try reader.name()
            let type = IETF.RFC.`1035`.RecordType(rawValue: try reader.uint16())
            let recordClass = IETF.RFC.`1035`.RecordClass(rawValue: try reader.uint16())
            let ttl = try reader.uint32()
            let rdlength = try reader.uint16()
            guard reader.rest.count >= Int(rdlength) else { throw .truncated }
            let rdataEnd = reader.rest.dropFirst(Int(rdlength)).startIndex
            let data = try reader.recordData(type: type, rdlength: rdlength, rdataEnd: rdataEnd)
            guard reader.rest.startIndex == rdataEnd else { throw .rdataLengthMismatch }
            self.init(__unchecked: (), name: name, type: type, class: recordClass, ttl: ttl, data: data)
        }
    }
#endif
