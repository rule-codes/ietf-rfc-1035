extension IETF.RFC.`1035` {

    public struct Message: Sendable, Hashable {

        public let header: IETF.RFC.`1035`.Message.Header

        public let questions: [IETF.RFC.`1035`.Question]

        public let answers: [IETF.RFC.`1035`.ResourceRecord]

        public let authority: [IETF.RFC.`1035`.ResourceRecord]

        public let additional: [IETF.RFC.`1035`.ResourceRecord]

        init(
            __unchecked _: Void,
            header: IETF.RFC.`1035`.Message.Header,
            questions: [IETF.RFC.`1035`.Question],
            answers: [IETF.RFC.`1035`.ResourceRecord],
            authority: [IETF.RFC.`1035`.ResourceRecord],
            additional: [IETF.RFC.`1035`.ResourceRecord]
        ) {
            self.header = header
            self.questions = questions
            self.answers = answers
            self.authority = authority
            self.additional = additional
        }
    }
}

extension IETF.RFC.`1035`.Message {

    public static let maxSectionCount = 65535

    public init(
        header: IETF.RFC.`1035`.Message.Header,
        questions: [IETF.RFC.`1035`.Question] = [],
        answers: [IETF.RFC.`1035`.ResourceRecord] = [],
        authority: [IETF.RFC.`1035`.ResourceRecord] = [],
        additional: [IETF.RFC.`1035`.ResourceRecord] = []
    ) throws(Error) {
        let longest = max(questions.count, answers.count, authority.count, additional.count)
        guard longest <= Self.maxSectionCount else {
            throw .sectionTooLong(longest)
        }
        guard header.opcode != .query || questions.count <= 1 else {
            throw .tooManyQuestions(questions.count)
        }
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
