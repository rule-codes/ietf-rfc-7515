import IETF_RFC_7515
import Testing

@Suite struct `IETF.RFC.7515.JWS+Compact Tests` {

    @Test(
        arguments: [
            (Cookbook.rsa15, nil),
            (Cookbook.rsaPSS, nil),
            (Cookbook.ecdsa, nil),
            (Cookbook.hmac, nil),
            (Cookbook.ed25519, nil),
            (Cookbook.nesting, "sign"),
        ] as [(String, String?)]
    )
    func `a compact example of the JOSE cookbook is read and written byte for byte`(
        document: String,
        member: String?
    ) throws {
        let example = try Self.example(document, member)
        let compact = try #require(example["output"]?["compact"]?.string)
        let jws = try IETF.RFC.`7515`.JWS(compact)
        #expect(jws.header.algorithm == example["input"]?["alg"]?.string)
        #expect(jws.payload == Self.bytes(try #require(example["input"]?["payload"]?.string)))
        #expect(jws.signingInput == Self.bytes(try #require(example["signing"]?["sig-input"]?.string)))
        #expect(String(describing: jws) == compact)
    }

    @Test
    func `the detached example of the JOSE cookbook is completed with its payload`() throws {
        let example = try Self.example(Cookbook.detached)
        let detached = try IETF.RFC.`7515`.JWS(try #require(example["output"]?["compact"]?.string))
        #expect(detached.payload.isEmpty)
        let jws = IETF.RFC.`7515`.JWS(
            header: detached.header,
            payload: Self.bytes(try #require(example["input"]?["payload"]?.string)),
            signature: detached.signature
        )
        #expect(jws.signingInput == Self.bytes(try #require(example["signing"]?["sig-input"]?.string)))
    }

    @Test
    func `the protected parts of the flattened JSON example with an unprotected header are a compact JWS`() throws {
        let example = try Self.example(Cookbook.headerFields)
        let flat = try #require(example["output"]?["json_flat"])
        let jws = try IETF.RFC.`7515`.JWS(try Self.compact(flat, payload: flat))
        #expect(jws.header.identifier == nil)
        #expect(jws.signingInput == Self.bytes(try #require(example["signing"]?["sig-input"]?.string)))
    }

    @Test
    func `each protected signature of the multiple signatures example is a compact JWS`() throws {
        let example = try Self.example(Cookbook.multiple)
        let payload = try #require(example["output"]?["json"])
        var read: [String] = []
        for signing in try #require(example["signing"]?.array) where signing["protected"] != nil {
            let jws = try IETF.RFC.`7515`.JWS(try Self.compact(try #require(signing["json"]), payload: payload))
            #expect(jws.signingInput == Self.bytes(try #require(signing["sig-input"]?.string)))
            read.append(jws.header.algorithm)
        }
        #expect(read == ["RS256", "HS256"])
    }

    @Test
    func `the example without a protected header is no compact JWS`() throws {
        let example = try Self.example(Cookbook.contentOnly)
        let flat = try #require(example["output"]?["json_flat"])
        let payload = try #require(flat["payload"]?.string)
        let signature = try #require(flat["signature"]?.string)
        #expect(throws: IETF.RFC.`7515`.Error.self) {
            try IETF.RFC.`7515`.JWS(".\(payload).\(signature)")
        }
    }

    @Test
    func `the unencoded payload examples of RFC 7797 are refused for their critical b64`() throws {
        let detached = try Self.example(Cookbook.unencodedJSON)
        let protected = try #require(detached["signing"]?["protected"]?.object)
        #expect(throws: IETF.RFC.`7515`.Error.notUnderstood("b64")) {
            try IETF.RFC.`7515`.Header(json: protected)
        }
        let compact = try #require(try Self.example(Cookbook.unencodedCompact)["output"]?["compact"]?.string)
        #expect(throws: IETF.RFC.`7515`.Error.notUnderstood("b64")) {
            try IETF.RFC.`7515`.JWS(compact)
        }
    }

    private static func example(
        _ document: String,
        _ member: String? = nil
    ) throws -> IETF.RFC.`8259`.Value {
        let value = try IETF.RFC.`8259`.Decode.parse(bytes(document))
        guard let member else { return value }
        return try #require(value[member])
    }

    private static func bytes(_ text: String) -> [Byte] {
        text.utf8.map(Byte.init(bitPattern:))
    }

    private static func compact(
        _ signature: IETF.RFC.`8259`.Value,
        payload: IETF.RFC.`8259`.Value
    ) throws -> String {
        let header = try #require(signature["protected"]?.string)
        let body = try #require(payload["payload"]?.string)
        let tail = try #require(signature["signature"]?.string)
        return "\(header).\(body).\(tail)"
    }
}
