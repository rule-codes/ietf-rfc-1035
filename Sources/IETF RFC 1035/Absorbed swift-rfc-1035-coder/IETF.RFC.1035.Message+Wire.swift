#if Coder
    extension IETF.RFC.`1035`.Message {

        init(from reader: inout IETF.RFC.`1035`.Wire.Reader) throws(IETF.RFC.`1035`.Message.Failure) {
            let id = try reader.uint16()
            let flags = try reader.uint16()
            let qdcount = Int(try reader.uint16())
            let ancount = Int(try reader.uint16())
            let nscount = Int(try reader.uint16())
            let arcount = Int(try reader.uint16())

            let header = try IETF.RFC.`1035`.Message.Header(id: id, flags: flags)
            guard header.opcode != .query || qdcount <= 1 else {
                throw .tooManyQuestions(qdcount)
            }

            var questions: [IETF.RFC.`1035`.Question] = []
            questions.reserveCapacity(qdcount)
            for _ in 0..<qdcount { questions.append(try reader.question()) }

            var answers: [IETF.RFC.`1035`.ResourceRecord] = []
            answers.reserveCapacity(ancount)
            for _ in 0..<ancount { answers.append(try IETF.RFC.`1035`.ResourceRecord(from: &reader)) }

            var authority: [IETF.RFC.`1035`.ResourceRecord] = []
            authority.reserveCapacity(nscount)
            for _ in 0..<nscount { authority.append(try IETF.RFC.`1035`.ResourceRecord(from: &reader)) }

            var additional: [IETF.RFC.`1035`.ResourceRecord] = []
            additional.reserveCapacity(arcount)
            for _ in 0..<arcount { additional.append(try IETF.RFC.`1035`.ResourceRecord(from: &reader)) }

            try reader.expectEnd()

            self.init(
                __unchecked: (),
                header: header,
                questions: questions,
                answers: answers,
                authority: authority,
                additional: additional
            )
        }
    }
#endif
