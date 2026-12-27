#if Coder
    import Byte
    import Cursor

    enum Scan {
    }

    extension Scan {
        static func drain<Input: Cursor.`Protocol`<Byte, Never>>(_ input: inout Input) -> [Byte] {
            var bytes: [Byte] = []
            while let byte = input.next() {
                bytes.append(byte)
            }
            return bytes
        }
    }
#endif
