import IETF_RFC_7515
import Testing

@Suite struct `IETF.RFC.7515.JWS Tests` {

    static let claims =
        "eyJpc3MiOiJqb2UiLA0KICJleHAiOjEzMDA4MTkzODAsDQogImh0dHA6Ly9leGFtcGxlLmNvbS9pc19yb290Ijp0cnVlfQ"

    static let examples: [(algorithm: String, header: String, encoded: String, signature: String)] = [
        (
            "HS256", "{\"typ\":\"JWT\",\r\n \"alg\":\"HS256\"}", "eyJ0eXAiOiJKV1QiLA0KICJhbGciOiJIUzI1NiJ9",
            "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk"
        ),
        (
            "RS256", #"{"alg":"RS256"}"#, "eyJhbGciOiJSUzI1NiJ9",
            "cC4hiUPoj9Eetdgtv3hF80EGrhuB__dzERat0XF9g2VtQgr9PJbu3XOiZj5RZmh7"
                + "AAuHIm4Bh-0Qc_lF5YKt_O8W2Fp5jujGbds9uJdbF9CUAr7t1dnZcAcQjbKBYNX4"
                + "BAynRFdiuB--f_nZLgrnbyTyWzO75vRK5h6xBArLIARNPvkSjtQBMHlb1L07Qe7K"
                + "0GarZRmB_eSN9383LcOLn6_dO--xi12jzDwusC-eOkHWEsqtFZESc6BfI7noOPqv"
                + "hJ1phCnvWh6IeYI2w9QOYEUipUTI8np6LbgGY9Fs98rqVt5AXLIhWkWywlVmtVrB"
                + "p0igcN_IoypGlUPQGe77Rw"
        ),
        (
            "ES256", #"{"alg":"ES256"}"#, "eyJhbGciOiJFUzI1NiJ9",
            "DtEhU3ljbEg8L38VWAfUAqOyKAM6-Xx-F4GawxaepmXFCgfTjDxw5djxLa8ISlSApmWQxfKTUJqPP3-Kg6NU1Q"
        ),
        ("none", #"{"alg":"none"}"#, "eyJhbGciOiJub25lIn0", ""),
    ]

    @Test(arguments: examples.indices)
    func `A.1, A.2, A.3 and A.5 are read, written and give their signing input`(_ index: Int) throws {
        let example = Self.examples[index]
        let text = "\(example.encoded).\(Self.claims).\(example.signature)"
        let jws = try IETF.RFC.`7515`.JWS(text)
        #expect(jws.header.algorithm == example.algorithm)
        #expect(jws.description == text)
        #expect(String(decoding: jws.signingInput, as: UTF8.self) == "\(example.encoded).\(Self.claims)")
        #expect(
            String(decoding: jws.payload, as: UTF8.self)
                == "{\"iss\":\"joe\",\r\n \"exp\":1300819380,\r\n \"http://example.com/is_root\":true}"
        )
        let made = try IETF.RFC.`7515`.JWS(header: [Byte](utf8: example.header), payload: jws.payload)
        #expect(made.signed(jws.signature) == jws)
        #expect(made.signed(jws.signature).description == text)
    }

    @Test
    func `A.4 a payload that is not JSON gives its signing input`() throws {
        let jws = try IETF.RFC.`7515`.JWS(header: .init(algorithm: "ES512"), payload: [Byte](utf8: "Payload"))
        #expect(String(decoding: jws.signingInput, as: UTF8.self) == "eyJhbGciOiJFUzUxMiJ9.UGF5bG9hZA")
    }
    @Test(arguments: [("", 0), ("e30", 0), ("e30.e30", 1), ("e30.e30.AQ.AQ", 3), ("....", 4)])
    func `7.1 every count of periods but two is refused`(_ text: String, _ periods: Int) {
        #expect(throws: IETF.RFC.`7515`.Error.periods(periods)) { try IETF.RFC.`7515`.JWS(text) }
        #expect(throws: IETF.RFC.`7515`.Error.periods(periods)) { try IETF.RFC.`7515`.JWS(ascii: [Byte](utf8: text)) }
    }

    @Test(arguments: ["eyJhbGciOiJub25lIn0..", "eyJhbGciOiJub25lIn0.AQ.", "eyJhbGciOiJub25lIn0..AQ"])
    func `7.1 two periods are read, with an empty payload or signature`(_ text: String) throws {
        #expect(try IETF.RFC.`7515`.JWS(text).description == text)
        #expect(try IETF.RFC.`7515`.JWS(ascii: [Byte](utf8: text)).description == text)
    }

    @Test(arguments: ["A", "AQ==", "AR", "A+/A", "AQ ID", "AQI\n", "é"])
    func `2 Base64URL with padding, spare bits or a foreign character is refused`(_ part: String) {
        let header = "eyJhbGciOiJub25lIn0"
        #expect(throws: IETF.RFC.`7515`.Error.base64URL(.header)) { try IETF.RFC.`7515`.JWS("\(part)..") }
        #expect(throws: IETF.RFC.`7515`.Error.base64URL(.payload)) { try IETF.RFC.`7515`.JWS("\(header).\(part).") }
        #expect(throws: IETF.RFC.`7515`.Error.base64URL(.signature)) { try IETF.RFC.`7515`.JWS("\(header)..\(part)") }
    }

    @Test
    func `two headers that differ in white space are two tokens`() throws {
        let tight = try IETF.RFC.`7515`.JWS(header: [Byte](utf8: #"{"alg":"none"}"#), payload: [])
        let loose = try IETF.RFC.`7515`.JWS(header: [Byte](utf8: #"{ "alg":"none"}"#), payload: [])
        #expect(tight.header == loose.header)
        #expect(Set([tight, loose, tight]).count == 2)
    }
    struct Refused: Swift.Error, Equatable {}

    static let reversed: @Sendable ([Byte]) -> [Byte] = { Array($0.reversed()) }

    @Test
    func `5 what the caller's function signs, the caller's function checks`() throws {
        let jws = try IETF.RFC.`7515`.JWS(header: .init(algorithm: "X"), payload: [Byte](utf8: "a")).signed(by: Self.reversed)
        let read = try IETF.RFC.`7515`.JWS(jws.description)
        #expect(read.isValid { header, input, signature in header.algorithm == "X" && signature == Self.reversed(input) })
        #expect(!read.signed([Byte(0x01)]).isValid { _, input, signature in signature == Self.reversed(input) })
    }

    @Test
    func `5 the function's failure is the call's`() throws {
        let jws = try IETF.RFC.`7515`.JWS(header: .init(algorithm: "X"), payload: [], signature: [Byte(0x01)])
        #expect(throws: Refused()) { try jws.signed { _ throws(Refused) in throw Refused() } }
        #expect(throws: Refused()) { try jws.isValid { _, _, _ throws(Refused) in throw Refused() } }
    }

    @Test
    func `an unsecured or unsigned token is never valid`() throws {
        let unsecured = try IETF.RFC.`7515`.JWS(header: .init(algorithm: "none"), payload: [], signature: [Byte(0x01)])
        #expect(!unsecured.isValid { _, _, _ in true })
        let unsigned = try IETF.RFC.`7515`.JWS(header: .init(algorithm: "X"), payload: [])
        #expect(!unsigned.isValid { _, _, _ in true })
    }
}
