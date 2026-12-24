public import ASCII
public import Byte
public import IETF_RFC
import IETF_RFC_4648

extension IETF.RFC.`7515`.JWS: ASCII.Parseable {

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(IETF.RFC.`7515`.Error)
    where Bytes.Element == Byte {
        try self.init(ascii: bytes, understanding: [])
    }

    public init<Bytes: Swift::Collection>(
        ascii bytes: Bytes,
        understanding understood: Set<String>
    ) throws(IETF.RFC.`7515`.Error) where Bytes.Element == Byte {
        let bytes = Swift.Array(bytes)
        try Self.check(periods: bytes.count { $0 == ASCII.Code.period.byte })
        try self.init(bytes: bytes, understanding: understood)
    }

    public init(
        _ text: some StringProtocol,
        understanding understood: Set<String> = []
    ) throws(IETF.RFC.`7515`.Error) {
        try Self.check(periods: text.utf8.count { $0 == UInt8(ascii: ".") })
        try self.init(bytes: text.utf8.map(Byte.init(bitPattern:)), understanding: understood)
    }

    private init(bytes: [Byte], understanding understood: Set<String>) throws(IETF.RFC.`7515`.Error) {
        guard let first = bytes.firstIndex(of: ASCII.Code.period.byte),
            let second = bytes.lastIndex(of: ASCII.Code.period.byte)
        else {
            throw .periods(0)
        }
        let header = try Self.codes(bytes[..<first], .header)
        let payload = try Self.codes(bytes[(first + 1)..<second], .payload)
        let signature = try Self.codes(bytes[(second + 1)...], .signature)
        try self.init(
            header: IETF.RFC.`7515`.Header(Self.decoded(header, .header), understanding: understood),
            payload: Self.decoded(payload, .payload),
            signature: Self.decoded(signature, .signature),
            encodedHeader: header,
            encodedPayload: payload
        )
    }

    private static func check(periods: Int) throws(IETF.RFC.`7515`.Error) {
        guard periods == 2 else { throw .periods(periods) }
    }

    private static func codes(
        _ bytes: ArraySlice<Byte>,
        _ part: IETF.RFC.`7515`.Error.Part
    ) throws(IETF.RFC.`7515`.Error) -> [ASCII.Code] {
        guard bytes.allSatisfy({ $0.bitPattern < 0x80 && $0 != ASCII.Code.equalsSign.byte }) else {
            throw .base64URL(part)
        }
        return bytes.map { ASCII.Code(unchecked: $0) }
    }

    private static func decoded(
        _ codes: [ASCII.Code],
        _ part: IETF.RFC.`7515`.Error.Part
    ) throws(IETF.RFC.`7515`.Error) -> [Byte] {
        guard let bytes = IETF.RFC.`4648`.Base64.URL.decode(codes, strictness: .strict) else {
            throw .base64URL(part)
        }
        return bytes
    }
}

extension IETF.RFC.`7515`.JWS: ASCII.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ jws: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        buffer.append(contentsOf: jws.encodedHeader)
        buffer.append(ASCII.Code.period)
        buffer.append(contentsOf: jws.encodedPayload)
        buffer.append(ASCII.Code.period)
        IETF.RFC.`4648`.Base64.URL.encode(jws.signature, into: &buffer, padding: .omitted)
    }
}

extension IETF.RFC.`7515`.JWS: CustomStringConvertible {

    public var description: String { String(ascii: codes) }
}
