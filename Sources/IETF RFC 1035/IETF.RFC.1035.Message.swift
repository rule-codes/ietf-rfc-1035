import Product_Macro

extension IETF.RFC.`1035` {

    @Memberwise
    public struct Message: Sendable, Hashable {

        public let header: IETF.RFC.`1035`.Message.Header

        @Default([])
        public let questions: [IETF.RFC.`1035`.Question]

        @Default([])
        public let answers: [IETF.RFC.`1035`.ResourceRecord]

        @Default([])
        public let authority: [IETF.RFC.`1035`.ResourceRecord]

        @Default([])
        public let additional: [IETF.RFC.`1035`.ResourceRecord]
    }
}
