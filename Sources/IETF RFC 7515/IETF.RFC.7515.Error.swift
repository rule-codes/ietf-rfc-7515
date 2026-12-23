public import IETF_RFC
public import IETF_RFC_8259

extension IETF.RFC.`7515` {

    @frozen public enum Error: Swift.Error, Hashable {

        case periods(Int)

        case base64URL(Part)

        case json(IETF.RFC.`8259`.Error)

        case notAnObject

        case duplicate(String)

        case missing(String)

        case invalid(String, reason: String)

        case notUnderstood(String)
    }
}

extension IETF.RFC.`7515`.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .periods(let count):
            return "The compact form has \(count) periods, not 2"

        case .base64URL(let part):
            return "The \(part.rawValue) is not unpadded Base64URL"

        case .json(let error):
            return "The header is not JSON: \(error)"

        case .notAnObject:
            return "The header is not a JSON object"

        case .duplicate(let name):
            return "The header holds '\(name)' twice"

        case .missing(let name):
            return "The header has no '\(name)'"

        case .invalid(let name, let reason):
            return "The header parameter '\(name)' \(reason)"

        case .notUnderstood(let name):
            return "The critical header parameter '\(name)' is not understood"
        }
    }
}
