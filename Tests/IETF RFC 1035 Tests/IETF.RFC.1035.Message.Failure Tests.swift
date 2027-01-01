#if Coder
    import IETF_RFC_1035
    import Testing

    @Suite
    struct `IETF.RFC.1035.Message.Failure Tests` {

        @Test(arguments: [
            (IETF.RFC.`1035`.Message.Failure.truncated, "DNS message truncated before a field was complete"),
            (.trailingData(3), "DNS message has 3 trailing byte(s) after the declared sections"),
            (.reservedLabelBits, "Domain name label used a reserved length discriminant (0b01 or 0b10)"),
            (.pointerNotBackward, "Compression pointer did not point strictly backward"),
            (.pointerLoop, "Compression pointers formed a loop"),
            (.nameTooLong, "Assembled domain name exceeded 255 octets"),
            (.invalidDomain(.empty), "Invalid domain name on the wire: Domain name cannot be empty"),
            (.rdataLengthMismatch, "Decoded RDATA length did not match RDLENGTH"),
            (.nonzeroReserved, "Header Z (reserved) bit was nonzero"),
            (.tooManyQuestions(2), "Standard query has too many questions (2, maximum 1)"),
        ])
        func `each failure says what is wrong with the message`(failure: IETF.RFC.`1035`.Message.Failure, text: String) {
            #expect(failure.description == text)
        }
    }
#endif
