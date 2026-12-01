extension IETF.RFC.`1035` {

    public struct Message: Sendable, Hashable {

        public let header: IETF.RFC.`1035`.Message.Header

        public let questions: [IETF.RFC.`1035`.Question]

        public let answers: [IETF.RFC.`1035`.ResourceRecord]

        public let authority: [IETF.RFC.`1035`.ResourceRecord]

        public let additional: [IETF.RFC.`1035`.ResourceRecord]

        public init(
            header: IETF.RFC.`1035`.Message.Header,
            questions: [IETF.RFC.`1035`.Question] = [],
            answers: [IETF.RFC.`1035`.ResourceRecord] = [],
            authority: [IETF.RFC.`1035`.ResourceRecord] = [],
            additional: [IETF.RFC.`1035`.ResourceRecord] = []
        ) {
            self.header = header
            self.questions = questions
            self.answers = answers
            self.authority = authority
            self.additional = additional
        }
    }
}
