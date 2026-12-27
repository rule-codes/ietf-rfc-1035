extension IETF.RFC.`1035`.ResourceRecord.Data {

    var octetCount: Int {
        switch self {
        case .a:
            IETF.RFC.`1035`.ResourceRecord.A.octetCount

        case .ns(let name), .cname(let name), .ptr(let name):
            name.octetCount

        case .mx(_, let exchange):
            2 &+ exchange.octetCount

        case .txt(let strings):
            strings.reduce(0) { $0 &+ 1 &+ $1.bytes.count }

        case .soa(let soa):
            soa.mname.octetCount &+ soa.rname.octetCount &+ 20

        case .opaque(let bytes):
            bytes.count
        }
    }
}
