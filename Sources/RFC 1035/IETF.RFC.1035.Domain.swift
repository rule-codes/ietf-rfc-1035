import ASCII
public import Byte

extension IETF.RFC.`1035` {

    public struct Domain: Sendable {

        public let rawValue: String

        public let labels: [IETF.RFC.`1035`.Domain.Label]

        init(
            __unchecked _: Void,
            rawValue: String,
            labels: [IETF.RFC.`1035`.Domain.Label]
        ) {
            self.rawValue = rawValue
            self.labels = labels
        }
    }
}

extension IETF.RFC.`1035`.Domain {

    var folded: String {
        let raw = rawValue
        return raw.lowercased()
    }
}

extension IETF.RFC.`1035`.Domain: Hashable {

    public func hash(into hasher: inout Hasher) {
        hasher.combine(folded)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.folded == rhs.folded
    }

    public static func == (lhs: Self, rhs: String) -> Bool {
        lhs.folded == rhs.lowercased()
    }
}

extension IETF.RFC.`1035`.Domain: CustomStringConvertible {

    public var description: String {
        rawValue
    }
}

extension IETF.RFC.`1035`.Domain {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {

        guard !bytes.isEmpty else {
            throw Error.empty
        }

        guard bytes.count <= Limits.maxLength else {
            throw Error.tooLong(bytes.count)
        }

        var labels: [IETF.RFC.`1035`.Domain.Label] = []
        var currentStart = bytes.startIndex
        var currentIndex = bytes.startIndex

        while currentIndex < bytes.endIndex {

            if bytes[currentIndex] == ASCII.Code.period.byte {

                if currentStart < currentIndex {
                    let labelBytes = bytes[currentStart..<currentIndex]
                    do throws(Label.Error) {
                        try labels.append(IETF.RFC.`1035`.Domain.Label(ascii: labelBytes))
                    } catch {
                        throw Error.invalidLabel(error)
                    }
                }
                currentStart = bytes.index(after: currentIndex)
            }
            currentIndex = bytes.index(after: currentIndex)
        }

        if currentStart < bytes.endIndex {
            let labelBytes = bytes[currentStart...]
            do throws(Label.Error) {
                try labels.append(IETF.RFC.`1035`.Domain.Label(ascii: labelBytes))
            } catch {
                throw Error.invalidLabel(error)
            }
        }

        guard !labels.isEmpty else {
            throw Error.empty
        }

        guard labels.count <= Limits.maxLabels else {
            throw Error.tooManyLabels
        }

        let rawValue = String(decoding: bytes, as: UTF8.self)
        self.init(
            __unchecked: (),
            rawValue: rawValue,
            labels: labels
        )
    }
}

extension IETF.RFC.`1035`.Domain {

    public var name: String {
        rawValue
    }

    public var tld: IETF.RFC.`1035`.Domain.Label? {
        labels.last
    }

    public var sld: IETF.RFC.`1035`.Domain.Label? {
        labels.dropLast().last
    }
}

extension IETF.RFC.`1035`.Domain {

    public func isSubdomain(of parent: IETF.RFC.`1035`.Domain) -> Bool {
        guard labels.count > parent.labels.count else { return false }
        return labels.suffix(parent.labels.count) == parent.labels
    }

    public func addingSubdomain(_ components: [String]) throws(Error) -> IETF.RFC.`1035`.Domain {
        var newLabels: [Label] = []
        for component in components {
            do throws(Label.Error) {
                try newLabels.append(Label(component))
            } catch {
                throw Error.invalidLabel(error)
            }
        }

        let allLabels = newLabels + labels
        guard allLabels.count <= Limits.maxLabels else {
            throw Error.tooManyLabels
        }

        let newName = (components + labels.map({ $0.description })).joined(separator: ".")
        guard newName.count <= Limits.maxLength else {
            throw Error.tooLong(newName.count)
        }

        return IETF.RFC.`1035`.Domain(__unchecked: (), rawValue: newName, labels: allLabels)
    }

    public func addingSubdomain(_ components: String...) throws(Error) -> IETF.RFC.`1035`.Domain {
        try addingSubdomain(components)
    }

    public func parent() throws(Error) -> IETF.RFC.`1035`.Domain? {
        guard labels.count > 1 else { return nil }
        let parentLabels = Array(labels.dropFirst())
        let parentName = parentLabels.map({ $0.description }).joined(separator: ".")
        return IETF.RFC.`1035`.Domain(__unchecked: (), rawValue: parentName, labels: parentLabels)
    }

    public func root() throws(Error) -> IETF.RFC.`1035`.Domain? {
        guard labels.count >= 2 else { return nil }
        let rootLabels = Array(labels.suffix(2))
        let rootName = rootLabels.map({ $0.description }).joined(separator: ".")
        return IETF.RFC.`1035`.Domain(__unchecked: (), rawValue: rootName, labels: rootLabels)
    }
}

extension IETF.RFC.`1035`.Domain {

    public static let root = IETF.RFC.`1035`.Domain(__unchecked: (), rawValue: ".", labels: [])

    public var isRoot: Bool {
        labels.isEmpty
    }
}

extension IETF.RFC.`1035`.Domain {

    public init(labels: [IETF.RFC.`1035`.Domain.Label]) throws(Error) {
        guard !labels.isEmpty else {
            throw Error.empty
        }

        guard labels.count <= Limits.maxLabels else {
            throw Error.tooManyLabels
        }

        let name = labels.map({ $0.description }).joined(separator: ".")
        guard name.count <= Limits.maxLength else {
            throw Error.tooLong(name.count)
        }

        self.init(__unchecked: (), rawValue: name, labels: labels)
    }

    public init<S: Swift::Sequence>(labels labelStrings: S) throws(Error)
    where S.Element: StringProtocol {
        var validatedLabels: [Label] = []
        for labelString in labelStrings {
            do throws(Label.Error) {
                try validatedLabels.append(Label(labelString))
            } catch {
                throw Error.invalidLabel(error)
            }
        }
        try self.init(labels: validatedLabels)
    }

    public static func root(_ sld: String, _ tld: String) throws(Error) -> IETF.RFC.`1035`.Domain {
        try IETF.RFC.`1035`.Domain(labels: [sld, tld])
    }

    public static func subdomain(_ components: String...) throws(Error) -> IETF.RFC.`1035`.Domain {
        try IETF.RFC.`1035`.Domain(labels: components.reversed())
    }
}
