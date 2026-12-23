public import IETF_RFC

extension IETF.RFC.`7515`.Error {

    @frozen public enum Part: String, Hashable {
        case header
        case payload
        case signature
    }
}
