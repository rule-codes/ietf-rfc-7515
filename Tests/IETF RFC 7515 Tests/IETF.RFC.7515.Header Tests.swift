import IETF_RFC_7515
import Testing

@Suite struct `IETF.RFC.7515.Header Tests` {

    static func header(_ json: String, understanding: Set<String> = []) throws(IETF.RFC.`7515`.Error) -> IETF.RFC.`7515`.Header {
        try .init([Byte](utf8: json), understanding: understanding)
    }

    @Test
    func `4.1 every registered parameter is read and written back`() throws {
        let sha1 = String(repeating: "A", count: 27)
        let sha256 = String(repeating: "A", count: 43)
        let text =
            #"{"typ":"JOSE","alg":"ES256","jku":"https://example.com/keys","jwk":{"kty":"EC"},"kid":"1","#
            + #""x5u":"https://example.com/chain","x5c":["AQI=","AwQ="],"x5t":"\#(sha1)","x5t#S256":"\#(sha256)","#
            + #""cty":"example","crit":["exp"],"exp":1363284000,"private":[true]}"#
        let header = try Self.header(text, understanding: ["exp"])
        #expect(header.algorithm == "ES256")
        #expect(header.keys?.value == "https://example.com/keys")
        #expect(header.key == ["kty": "EC"])
        #expect(header.identifier == "1")
        #expect(header.url?.value == "https://example.com/chain")
        #expect(header.chain == [[Byte(0x01), Byte(0x02)], [Byte(0x03), Byte(0x04)]])
        #expect(header.thumbprint?.count == 20)
        #expect(header.thumbprintSHA256?.count == 32)
        #expect(header.type == "JOSE")
        #expect(header.content == "example")
        #expect(header.critical == ["exp"])
        #expect(header.extensions.keys == ["exp", "private"])
        #expect(try Self.header(String(decoding: header.bytes, as: UTF8.self), understanding: ["exp"]) == header)
    }

    @Test
    func `4.1.11 a critical name that is not understood refuses the token`() throws {
        let json = #"{"alg":"ES256","crit":["exp"],"exp":1363284000}"#
        #expect(throws: IETF.RFC.`7515`.Error.notUnderstood("exp")) { try Self.header(json) }
        #expect(throws: IETF.RFC.`7515`.Error.notUnderstood("exp")) { try Self.header(json, understanding: ["b64"]) }
        let text = try IETF.RFC.`7515`.JWS(header: Self.header(json, understanding: ["exp"]), payload: []).description
        #expect(throws: IETF.RFC.`7515`.Error.notUnderstood("exp")) { try IETF.RFC.`7515`.JWS(text) }
        #expect(throws: IETF.RFC.`7515`.Error.notUnderstood("exp")) { try IETF.RFC.`7515`.JWS(ascii: [Byte](utf8: text)) }
        #expect(try IETF.RFC.`7515`.JWS(text, understanding: ["exp"]).header.critical == ["exp"])
        #expect(try IETF.RFC.`7515`.JWS(ascii: [Byte](utf8: text), understanding: ["exp"]).header.critical == ["exp"])
    }

    @Test(arguments: [
        #"[]"#, #""exp""#, #"["exp"]"#, #"["alg"]"#, #"["a","a"]"#, #"[1]"#,
    ])
    func `4.1.11 a malformed crit is refused, also where its names are understood`(_ crit: String) {
        #expect {
            try Self.header(#"{"alg":"ES256","a":1,"crit":\#(crit)}"#, understanding: ["a", "exp", "alg"])
        } throws: { error in
            guard case .invalid("crit", _)? = error as? IETF.RFC.`7515`.Error else { return false }
            return true
        }
    }

    @Test
    func `4 a duplicate member is refused, registered or not`() {
        #expect(throws: IETF.RFC.`7515`.Error.duplicate("alg")) { try Self.header(#"{"alg":"none","alg":"ES256"}"#) }
        #expect(throws: IETF.RFC.`7515`.Error.duplicate("a")) { try Self.header(#"{"alg":"ES256","a":1,"a":1}"#) }
        #expect(throws: IETF.RFC.`7515`.Error.duplicate("alg")) { try Self.header(#"{"alg":"none","\u0061lg":"ES256"}"#) }
        #expect(throws: IETF.RFC.`7515`.Error.duplicate("a")) {
            try IETF.RFC.`7515`.Header(algorithm: "ES256", extensions: .init([("a", 1), ("a", 2)]))
        }
    }

    @Test
    func `4 a header that is no JSON object, or has no algorithm, is refused`() {
        #expect(throws: IETF.RFC.`7515`.Error.notAnObject) { try Self.header("[]") }
        #expect(throws: IETF.RFC.`7515`.Error.missing("alg")) { try Self.header("{}") }
        #expect(throws: IETF.RFC.`7515`.Error.invalid("alg", reason: "is empty")) { try Self.header(#"{"alg":""}"#) }
        #expect(throws: IETF.RFC.`7515`.Error.invalid("alg", reason: "is not a string")) { try Self.header(#"{"alg":1}"#) }
        #expect {
            try Self.header("")
        } throws: { error in
            guard case .json? = error as? IETF.RFC.`7515`.Error else { return false }
            return "\(error)".contains("not JSON")
        }
    }

    @Test(arguments: [
        ("jku", #""http://[""#), ("jku", "1"), ("jwk", #""a""#), ("kid", "1"), ("x5u", "{}"),
        ("x5c", "[]"), ("x5c", #""AQI=""#), ("x5c", #"["AQI"]"#), ("x5c", "[1]"),
        ("x5t", #""AQI""#), ("x5t", #""AQI=""#), ("x5t#S256", #""AQI""#), ("x5t", #""é""#), ("x5c", ##"["é"]"##), ("typ", "null"), ("cty", "[]"),
    ])
    func `4.1 a parameter of the wrong form is refused`(_ name: String, _ value: String) {
        #expect {
            try Self.header(#"{"alg":"ES256","\#(name)":\#(value)}"#)
        } throws: { error in
            guard case .invalid(name, _)? = error as? IETF.RFC.`7515`.Error else { return false }
            return true
        }
    }

    @Test
    func `4.2 a registered parameter given as an extension is refused`() {
        #expect(throws: IETF.RFC.`7515`.Error.invalid("kid", reason: "is given as an extension")) {
            try IETF.RFC.`7515`.Header(algorithm: "ES256", extensions: ["kid": "1"])
        }
    }

    @Test(arguments: [
        (IETF.RFC.`7515`.Error.periods(1), "1 periods"), (.base64URL(.payload), "payload"), (.notAnObject, "object"),
        (.duplicate("a"), "twice"), (.missing("alg"), "no 'alg'"), (.invalid("a", reason: "is b"), "'a' is b"),
        (.notUnderstood("a"), "not understood"),
    ])
    func `an error says what is wrong`(_ error: IETF.RFC.`7515`.Error, _ words: String) {
        #expect(error.description.contains(words))
    }
}
