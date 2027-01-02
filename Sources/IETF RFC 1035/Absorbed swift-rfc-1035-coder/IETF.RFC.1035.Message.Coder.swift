#if Coder
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`1035`.Message {

        public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>> {

            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`1035`.Message.Coder: Coding {

        public typealias Output = IETF.RFC.`1035`.Message

        public typealias Failure = IETF.RFC.`1035`.Message.Failure

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            var reader = IETF.RFC.`1035`.Wire.Reader(Scan.drain(&input))

            do throws(Failure) {
                return try IETF.RFC.`1035`.Message(from: &reader)
            } catch {
                input.seek(to: start)
                throw error
            }
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            IETF.RFC.`1035`.Message.serialize(output, into: &buffer)
        }
    }

    extension IETF.RFC.`1035`.Message.Coder: Swift.Sendable where Input: Swift.Sendable, Buffer: Swift.Sendable {}
    extension IETF.RFC.`1035`.Message.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`1035`.Message.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
