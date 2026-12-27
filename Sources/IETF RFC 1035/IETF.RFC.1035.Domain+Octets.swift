extension IETF.RFC.`1035`.Domain {

    var octetCount: Int {
        labels.reduce(1) { $0 &+ 1 &+ $1.octetCount }
    }
}
