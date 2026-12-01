#if Coder
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`1035`.Message {

        public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public typealias Output = IETF.RFC.`1035`.Message

            public typealias Failure = IETF.RFC.`1035`.Message.Failure

            public init() {}

            public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
                let start = input.checkpoint
                var reader = IETF.RFC.`1035`.Wire.Reader(Scan.drain(&input))

                do throws(Failure) {
                    let id = try reader.uint16()
                    let flags = try reader.uint16()
                    let qdcount = Int(try reader.uint16())
                    let ancount = Int(try reader.uint16())
                    let nscount = Int(try reader.uint16())
                    let arcount = Int(try reader.uint16())

                    let header = try IETF.RFC.`1035`.Message.Header(id: id, flags: flags)

                    var questions: [IETF.RFC.`1035`.Question] = []
                    questions.reserveCapacity(qdcount)
                    for _ in 0..<qdcount { questions.append(try reader.question()) }

                    var answers: [IETF.RFC.`1035`.ResourceRecord] = []
                    answers.reserveCapacity(ancount)
                    for _ in 0..<ancount { answers.append(try reader.resourceRecord()) }

                    var authority: [IETF.RFC.`1035`.ResourceRecord] = []
                    authority.reserveCapacity(nscount)
                    for _ in 0..<nscount { authority.append(try reader.resourceRecord()) }

                    var additional: [IETF.RFC.`1035`.ResourceRecord] = []
                    additional.reserveCapacity(arcount)
                    for _ in 0..<arcount { additional.append(try reader.resourceRecord()) }

                    try reader.expectEnd()

                    return IETF.RFC.`1035`.Message(
                        header: header,
                        questions: questions,
                        answers: answers,
                        authority: authority,
                        additional: additional
                    )
                } catch {
                    input.seek(to: start)
                    throw error
                }
            }

            public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
                IETF.RFC.`1035`.Message.serialize(output, into: &buffer)
            }
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }
#endif
