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
        try self.init(bytes: Swift.Array(bytes), understanding: understood)
    }

    public init(
        _ text: some StringProtocol,
        understanding understood: Set<String> = []
    ) throws(IETF.RFC.`7515`.Error) {
        try self.init(bytes: text.utf8.map(Byte.init(bitPattern:)), understanding: understood)
    }

    private init(bytes: [Byte], understanding understood: Set<String>) throws(IETF.RFC.`7515`.Error) {
        let period = ASCII.Code.period.byte
        let first = bytes.prefix { $0 != period }
        let rest = bytes.dropFirst(first.count).dropFirst()
        let second = rest.prefix { $0 != period }
        let tail = rest.dropFirst(second.count)
        let third = tail.dropFirst()
        guard !tail.isEmpty, !third.contains(period) else {
            throw .periods(bytes.count { $0 == period })
        }
        let header = try Self.codes(first, .header)
        let payload = try Self.codes(second, .payload)
        let signature = try Self.codes(third, .signature)
        try self.init(
            header: IETF.RFC.`7515`.Header(Self.decoded(header, .header), understanding: understood),
            payload: Self.decoded(payload, .payload),
            signature: Self.decoded(signature, .signature),
            encodedHeader: header,
            encodedPayload: payload
        )
    }

    private static func codes(
        _ bytes: ArraySlice<Byte>,
        _ part: IETF.RFC.`7515`.Error.Part
    ) throws(IETF.RFC.`7515`.Error) -> [ASCII.Code] {
        guard !bytes.contains(ASCII.Code.equalsSign.byte) else { throw .base64URL(part) }
        do throws(ASCII.Code.Error) {
            return try bytes.map { (byte: Byte) throws(ASCII.Code.Error) in try ASCII.Code(byte) }
        } catch {
            throw .base64URL(part)
        }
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
