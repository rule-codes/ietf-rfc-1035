public import ASCII
public import Byte

extension IETF.RFC.`1035` {

    public struct Domain: Sendable {

        public let rawValue: String

        public let labels: [IETF.RFC.`1035`.Domain.Label]

        @usableFromInline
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

    @inlinable
    public init(_ string: some StringProtocol) throws(Error) {
        let labels = try Self.labels(
            of: string.utf8,
            separator: ASCII.Code.period.byte.bitPattern
        ) { label throws(Label.Error) in
            try Label(text: String(decoding: label, as: UTF8.self))
        }
        self.init(__unchecked: (), rawValue: String(string), labels: labels)
    }

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        let labels = try Self.labels(of: bytes, separator: ASCII.Code.period.byte) { label throws(Label.Error) in
            try Label(ascii: label)
        }
        self.init(__unchecked: (), rawValue: String(decoding: bytes, as: UTF8.self), labels: labels)
    }

    @inlinable
    static func labels<Bytes: Swift::Collection>(
        of bytes: Bytes,
        separator: Bytes.Element,
        label: (Bytes.SubSequence) throws(Label.Error) -> Label
    ) throws(Error) -> [Label]
    where Bytes.Element: Equatable {
        guard !bytes.isEmpty else {
            throw Error.empty
        }

        let length = bytes.count
        guard length <= Limits.maxLength else {
            throw Error.tooLong(length)
        }

        var labels: [Label] = []
        var start = bytes.startIndex
        func append(_ part: Bytes.SubSequence) throws(Error) {
            guard !part.isEmpty else { return }
            let parsed: Label
            do throws(Label.Error) {
                parsed = try label(part)
            } catch {
                throw Error.invalidLabel(error)
            }
            if labels.isEmpty {
                labels.reserveCapacity(bytes.count { $0 == separator } + 1)
            }
            labels.append(parsed)
        }

        for index in bytes.indices where bytes[index] == separator {
            try append(bytes[start..<index])
            start = bytes.index(after: index)
        }
        try append(bytes[start...])

        guard !labels.isEmpty else {
            throw Error.empty
        }

        guard labels.count <= Limits.maxLabels else {
            throw Error.tooManyLabels
        }

        return labels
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
        guard components.count + labels.count <= Limits.maxLabels else {
            throw Error.tooManyLabels
        }
        var allLabels: [Label] = []
        allLabels.reserveCapacity(components.count + labels.count)
        for component in components {
            do throws(Label.Error) {
                try allLabels.append(Label(component))
            } catch {
                throw Error.invalidLabel(error)
            }
        }
        allLabels.append(contentsOf: labels)
        let newName = Self.name(of: allLabels)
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
        let parentName = Self.name(of: parentLabels)
        return IETF.RFC.`1035`.Domain(__unchecked: (), rawValue: parentName, labels: parentLabels)
    }

    public func root() throws(Error) -> IETF.RFC.`1035`.Domain? {
        guard labels.count >= 2 else { return nil }
        let rootLabels = Array(labels.suffix(2))
        let rootName = Self.name(of: rootLabels)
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

        let name = Self.name(of: labels)
        guard name.count <= Limits.maxLength else {
            throw Error.tooLong(name.count)
        }

        self.init(__unchecked: (), rawValue: name, labels: labels)
    }

    @inlinable
    public init<S: Swift::Sequence>(labels labelStrings: S) throws(Error)
    where S.Element: StringProtocol {
        var validatedLabels: [Label] = []
        validatedLabels.reserveCapacity(labelStrings.underestimatedCount)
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
        let labels: [Label]
        do throws(Label.Error) {
            labels = [try Label(sld), try Label(tld)]
        } catch {
            throw Error.invalidLabel(error)
        }
        return try IETF.RFC.`1035`.Domain(labels: labels)
    }

    static func name(of labels: [Label]) -> String {
        var name = ""
        var length = labels.dropFirst().count
        for label in labels { length &+= label.description.utf8.count }
        name.reserveCapacity(length)
        for label in labels {
            if !name.isEmpty { name.append(".") }
            name.append(label.description)
        }
        return name
    }

    public static func subdomain(_ components: String...) throws(Error) -> IETF.RFC.`1035`.Domain {
        try IETF.RFC.`1035`.Domain(labels: components.reversed())
    }
}
