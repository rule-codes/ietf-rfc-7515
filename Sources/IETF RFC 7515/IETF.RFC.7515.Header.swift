public import Byte
public import IETF_RFC
public import IETF_RFC_3986
public import IETF_RFC_8259

extension IETF.RFC.`7515` {

    @frozen public struct Header: Hashable {

        public let algorithm: String

        public let keys: IETF.RFC.`3986`.URI?

        public let key: IETF.RFC.`8259`.Object?

        public let identifier: String?

        public let url: IETF.RFC.`3986`.URI?

        public let chain: [[Byte]]?

        public let thumbprint: [Byte]?

        public let thumbprintSHA256: [Byte]?

        public let type: String?

        public let content: String?

        public let critical: [String]

        public let extensions: IETF.RFC.`8259`.Object

        public init(
            algorithm: String,
            keys: IETF.RFC.`3986`.URI? = nil,
            key: IETF.RFC.`8259`.Object? = nil,
            identifier: String? = nil,
            url: IETF.RFC.`3986`.URI? = nil,
            chain: [[Byte]]? = nil,
            thumbprint: [Byte]? = nil,
            thumbprintSHA256: [Byte]? = nil,
            type: String? = nil,
            content: String? = nil,
            critical: [String] = [],
            extensions: IETF.RFC.`8259`.Object = [:]
        ) throws(IETF.RFC.`7515`.Error) {
            guard !algorithm.isEmpty else { throw .invalid("alg", reason: "is empty") }
            if chain?.isEmpty == true { throw .invalid("x5c", reason: "holds no certificate") }
            if let thumbprint, thumbprint.count != 20 {
                throw .invalid("x5t", reason: "has \(thumbprint.count) bytes, not 20")
            }
            if let thumbprintSHA256, thumbprintSHA256.count != 32 {
                throw .invalid("x5t#S256", reason: "has \(thumbprintSHA256.count) bytes, not 32")
            }
            let names = try Self.names(extensions)
            for name in Self.registered where names.contains(name) {
                throw .invalid(name, reason: "is given as an extension")
            }
            var marked: Set<String> = []
            for name in critical {
                guard names.contains(name) else {
                    throw .invalid("crit", reason: "names '\(name)', which is no extension in the header")
                }
                guard marked.insert(name).inserted else {
                    throw .invalid("crit", reason: "names '\(name)' twice")
                }
            }
            self.algorithm = algorithm
            self.keys = keys
            self.key = key
            self.identifier = identifier
            self.url = url
            self.chain = chain
            self.thumbprint = thumbprint
            self.thumbprintSHA256 = thumbprintSHA256
            self.type = type
            self.content = content
            self.critical = critical
            self.extensions = extensions
        }
    }
}

extension IETF.RFC.`7515`.Header {

    static let registered: Set<String> = [
        "alg", "jku", "jwk", "kid", "x5u", "x5c", "x5t", "x5t#S256", "typ", "cty", "crit",
    ]

    public static func names(_ json: IETF.RFC.`8259`.Object) throws(IETF.RFC.`7515`.Error) -> Set<String> {
        var names: Set<String> = []
        names.reserveCapacity(json.count)
        for (name, _) in json {
            guard names.insert(name).inserted else { throw .duplicate(name) }
        }
        return names
    }
}
