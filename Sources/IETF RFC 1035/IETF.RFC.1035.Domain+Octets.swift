extension IETF.RFC.`1035`.Domain {

    var octetCount: Int {
        Self.octetCount(of: labels)
    }

    static func octetCount(of labels: [Label]) -> Int {
        labels.reduce(1) { $0 &+ 1 &+ $1.octetCount }
    }

    @usableFromInline
    static func checkLimits(of labels: [Label]) throws(Error) {
        guard labels.count <= Limits.maxLabels else {
            throw Error.tooManyLabels
        }

        let length = octetCount(of: labels)
        guard length <= Limits.maxLength else {
            throw Error.tooLong(length)
        }
    }
}
