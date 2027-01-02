#if Coder
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`1035`.Domain {
        public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`1035`.Domain.Coder {
        public typealias Output = IETF.RFC.`1035`.Domain

        public typealias Failure = IETF.RFC.`1035`.Domain.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            let bytes = input.take { IETF.RFC.`1035`.Domain.Label.isPermitted($0) || $0.bitPattern == 0x2E }
            do throws(Failure) {
                return try IETF.RFC.`1035`.Domain(ascii: bytes)
            } catch {
                input.seek(to: start)
                throw error
            }
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            buffer.append(utf8: output.description)
        }
    }

    extension IETF.RFC.`1035`.Domain.Coder: Swift.Sendable where Input: Swift.Sendable, Buffer: Swift.Sendable {}
    extension IETF.RFC.`1035`.Domain.Coder: Swift.Equatable where Input: Swift.Equatable, Buffer: Swift.Equatable {}
    extension IETF.RFC.`1035`.Domain.Coder: Swift.Hashable where Input: Swift.Hashable, Buffer: Swift.Hashable {}
#endif
