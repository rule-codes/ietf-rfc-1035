extension IETF.RFC.`1035`.Message {

    public struct Header: Sendable, Hashable {

        public let id: UInt16

        public let kind: Kind

        public let opcode: Opcode

        public let options: Options

        public let rcode: Rcode

        public init(
            id: UInt16,
            kind: Kind,
            opcode: Opcode = .query,
            rcode: Rcode = .noError,
            options: Options = []
        ) {
            self.id = id
            self.kind = kind
            self.opcode = opcode
            self.options = options
            self.rcode = rcode
        }
    }
}

extension IETF.RFC.`1035`.Message.Header {

    @available(*, deprecated, renamed: "init(id:kind:opcode:rcode:options:)")
    public init(
        id: UInt16,
        kind: Kind,
        opcode: Opcode = .query,
        options: Options,
        rcode: Rcode
    ) {
        self.init(id: id, kind: kind, opcode: opcode, rcode: rcode, options: options)
    }
}
