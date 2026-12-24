public import ASCII
public import Byte
public import IETF_RFC
import IETF_RFC_4648

extension IETF.RFC.`7515` {

    @frozen public struct JWS {

        public let header: Header

        public let payload: [Byte]

        public let signature: [Byte]

        let encodedHeader: [ASCII.Code]

        let encodedPayload: [ASCII.Code]
    }
}

extension IETF.RFC.`7515`.JWS {

    public init(header: IETF.RFC.`7515`.Header, payload: [Byte], signature: [Byte] = []) {
        self.init(
            header: header,
            payload: payload,
            signature: signature,
            encodedHeader: IETF.RFC.`4648`.Base64.URL.encode(header.bytes, padding: .omitted),
            encodedPayload: IETF.RFC.`4648`.Base64.URL.encode(payload, padding: .omitted)
        )
    }

    public init(
        header bytes: [Byte],
        payload: [Byte],
        signature: [Byte] = [],
        understanding understood: Set<String> = []
    ) throws(IETF.RFC.`7515`.Error) {
        try self.init(
            header: IETF.RFC.`7515`.Header(bytes, understanding: understood),
            payload: payload,
            signature: signature,
            encodedHeader: IETF.RFC.`4648`.Base64.URL.encode(bytes, padding: .omitted),
            encodedPayload: IETF.RFC.`4648`.Base64.URL.encode(payload, padding: .omitted)
        )
    }

    public var signingInput: [Byte] {
        var input: [Byte] = []
        input.reserveCapacity(encodedHeader.count + 1 + encodedPayload.count)
        input.append(contentsOf: encodedHeader.lazy.map { $0.byte })
        input.append(ASCII.Code.period.byte)
        input.append(contentsOf: encodedPayload.lazy.map { $0.byte })
        return input
    }

    public func signed(_ signature: [Byte]) -> Self {
        .init(
            header: header,
            payload: payload,
            signature: signature,
            encodedHeader: encodedHeader,
            encodedPayload: encodedPayload
        )
    }

    public func signed<Failure: Swift.Error>(
        by sign: (_ input: [Byte]) throws(Failure) -> [Byte]
    ) throws(Failure) -> Self {
        signed(try sign(signingInput))
    }

    public func isValid<Failure: Swift.Error>(
        by check: (
            _ header: IETF.RFC.`7515`.Header, _ input: [Byte], _ signature: [Byte]
        ) throws(Failure) -> Bool
    ) throws(Failure) -> Bool {
        guard header.algorithm != "none", !signature.isEmpty else { return false }
        return try check(header, signingInput, signature)
    }
}

extension IETF.RFC.`7515`.JWS: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.encodedHeader == rhs.encodedHeader
            && lhs.payload == rhs.payload
            && lhs.signature == rhs.signature
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(encodedHeader)
        hasher.combine(payload)
        hasher.combine(signature)
    }
}
