public import Byte
public import IETF_RFC
import IETF_RFC_3986
import IETF_RFC_4648
public import IETF_RFC_8259

extension IETF.RFC.`7515`.Header {

    public init(
        _ bytes: [Byte],
        understanding understood: Set<String> = []
    ) throws(IETF.RFC.`7515`.Error) {
        let value: IETF.RFC.`8259`.Value
        do throws(IETF.RFC.`8259`.Error) {
            value = try IETF.RFC.`8259`.Decode.parse(bytes)
        } catch {
            throw .json(error)
        }
        guard let json = value.object else { throw .notAnObject }
        try self.init(json: json, understanding: understood)
    }

    public init(
        json: IETF.RFC.`8259`.Object,
        understanding understood: Set<String> = []
    ) throws(IETF.RFC.`7515`.Error) {
        _ = try Self.names(json)
        guard let algorithm = try Self.string(json, "alg") else { throw .missing("alg") }
        let critical = try Self.strings(json, "crit")
        if critical?.isEmpty == true { throw .invalid("crit", reason: "is empty") }
        try self.init(
            algorithm: algorithm,
            keys: Self.uri(json, "jku"),
            key: Self.object(json, "jwk"),
            identifier: Self.string(json, "kid"),
            url: Self.uri(json, "x5u"),
            chain: Self.chain(json),
            thumbprint: Self.digest(json, "x5t"),
            thumbprintSHA256: Self.digest(json, "x5t#S256"),
            type: Self.string(json, "typ"),
            content: Self.string(json, "cty"),
            critical: critical ?? [],
            extensions: .init(json.filter { !Self.registered.contains($0.key) })
        )
        for name in self.critical where !understood.contains(name) {
            throw .notUnderstood(name)
        }
    }

    public var json: IETF.RFC.`8259`.Object {
        var members: [(key: String, value: IETF.RFC.`8259`.Value)] = []
        members.reserveCapacity(Self.registered.count + extensions.count)
        if let type { members.append((key: "typ", value: .string(type))) }
        members.append((key: "alg", value: .string(algorithm)))
        if let keys { members.append((key: "jku", value: .string(keys.value))) }
        if let key { members.append((key: "jwk", value: .object(key))) }
        if let identifier { members.append((key: "kid", value: .string(identifier))) }
        if let url { members.append((key: "x5u", value: .string(url.value))) }
        if let chain {
            let certificates = chain.map { certificate in
                IETF.RFC.`8259`.Value.string(String(ascii: IETF.RFC.`4648`.Base64.encode(certificate)))
            }
            members.append((key: "x5c", value: .array(.init(certificates))))
        }
        if let thumbprint {
            members.append((key: "x5t", value: .string(IETF.RFC.`4648`.Base64.URL.Encoder()(thumbprint, padding: .omitted))))
        }
        if let thumbprintSHA256 {
            members.append((key: "x5t#S256", value: .string(IETF.RFC.`4648`.Base64.URL.Encoder()(thumbprintSHA256, padding: .omitted))))
        }
        if let content { members.append((key: "cty", value: .string(content))) }
        if !critical.isEmpty {
            members.append((key: "crit", value: .array(.init(critical.map { .string($0) }))))
        }
        members.append(contentsOf: extensions)
        return .init(members)
    }

    public var bytes: [Byte] {
        IETF.RFC.`8259`.Encode.encode(.object(json)).map(Byte.init(bitPattern:))
    }
}

extension IETF.RFC.`7515`.Header {

    static func string(
        _ json: IETF.RFC.`8259`.Object,
        _ name: String
    ) throws(IETF.RFC.`7515`.Error) -> String? {
        guard let value = json[name] else { return nil }
        guard let string = value.string else { throw .invalid(name, reason: "is not a string") }
        return string
    }

    static func strings(
        _ json: IETF.RFC.`8259`.Object,
        _ name: String
    ) throws(IETF.RFC.`7515`.Error) -> [String]? {
        guard let value = json[name] else { return nil }
        guard let array = value.array else { throw .invalid(name, reason: "is not an array") }
        var strings: [String] = []
        strings.reserveCapacity(array.count)
        for element in array {
            guard let string = element.string else {
                throw .invalid(name, reason: "holds a value that is not a string")
            }
            strings.append(string)
        }
        return strings
    }

    static func object(
        _ json: IETF.RFC.`8259`.Object,
        _ name: String
    ) throws(IETF.RFC.`7515`.Error) -> IETF.RFC.`8259`.Object? {
        guard let value = json[name] else { return nil }
        guard let object = value.object else { throw .invalid(name, reason: "is not an object") }
        return object
    }

    static func uri(
        _ json: IETF.RFC.`8259`.Object,
        _ name: String
    ) throws(IETF.RFC.`7515`.Error) -> IETF.RFC.`3986`.URI? {
        guard let text = try string(json, name) else { return nil }
        do throws(IETF.RFC.`3986`.Error) {
            return try IETF.RFC.`3986`.URI(text)
        } catch {
            throw .invalid(name, reason: "is not a URI")
        }
    }

    static func chain(_ json: IETF.RFC.`8259`.Object) throws(IETF.RFC.`7515`.Error) -> [[Byte]]? {
        guard let texts = try strings(json, "x5c") else { return nil }
        var chain: [[Byte]] = []
        chain.reserveCapacity(texts.count)
        for text in texts {
            guard let bytes = IETF.RFC.`4648`.Base64.decode(text, strictness: .strict, padding: .included) else {
                throw .invalid("x5c", reason: "holds a value that is not padded Base64")
            }
            chain.append(bytes)
        }
        return chain
    }

    static func digest(
        _ json: IETF.RFC.`8259`.Object,
        _ name: String
    ) throws(IETF.RFC.`7515`.Error) -> [Byte]? {
        guard let text = try string(json, name) else { return nil }
        guard !text.utf8.contains(UInt8(ascii: "=")),
            let bytes = IETF.RFC.`4648`.Base64.URL.decode(text, strictness: .strict)
        else {
            throw .invalid(name, reason: "is not unpadded Base64URL")
        }
        return bytes
    }
}
