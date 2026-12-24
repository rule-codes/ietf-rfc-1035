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

        static func isPresentationByte(_ byte: UInt8) -> Bool {
            (0x30...0x39).contains(byte) || (0x41...0x5A).contains(byte) || (0x61...0x7A).contains(byte) || byte == 0x2D
        }
    }
#endif
