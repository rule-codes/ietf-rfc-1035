import IETF_RFC_1035
import Testing

@Suite
struct `IETF.RFC.1035.Message.Error Tests` {
    private typealias Message = IETF.RFC.`1035`.Message

    @Test
    func `each section holds at most 65535 entries`() throws {
        let header = Message.Header(id: 1, kind: .query)
        let questions = [IETF.RFC.`1035`.Question](
            repeating: IETF.RFC.`1035`.Question(name: .root, type: .a),
            count: 65536
        )
        let records = try [IETF.RFC.`1035`.ResourceRecord](
            repeating: IETF.RFC.`1035`.ResourceRecord(name: .root, type: .null, class: .internet, ttl: 0, data: .opaque([])),
            count: 65536
        )
        #expect(try Message(header: header, questions: Array(questions.dropFirst())).questions.count == 65535)
        #expect(throws: Message.Error.sectionTooLong(65536)) { try Message(header: header, questions: questions) }
        #expect(throws: Message.Error.sectionTooLong(65536)) { try Message(header: header, answers: records) }
        #expect(throws: Message.Error.sectionTooLong(65536)) { try Message(header: header, authority: records) }
        #expect(throws: Message.Error.sectionTooLong(65536)) { try Message(header: header, additional: records) }
    }

    @Test
    func `the error says the count and the maximum`() {
        #expect(
            Message.Error.sectionTooLong(65536).description
                == "Message section has too many entries (65536, maximum 65535)"
        )
        #expect(Message.maxSectionCount == 65535)
    }
}
