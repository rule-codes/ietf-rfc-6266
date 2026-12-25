import Byte
import IETF_RFC_8187
import IETF_RFC_9110
import Serializer

extension IETF.RFC.`9110`.Parameter {

    func extendedValue() throws(IETF.RFC.`6266`.ContentDisposition.Error) -> IETF.RFC.`8187`.ExtendedValue {
        do throws(IETF.RFC.`8187`.ExtendedValue.Error) {
            return try IETF.RFC.`8187`.ExtendedValue(value)
        } catch {
            throw .invalidExtendedValue(name, error)
        }
    }

    func validate() throws(IETF.RFC.`6266`.ContentDisposition.Error) {
        _ = try serialized()
        if name.isExtended { _ = try extendedValue() }
    }

    func serialized() throws(IETF.RFC.`6266`.ContentDisposition.Error) -> [Byte] {
        var bytes: [Byte] = []
        do throws(IETF.RFC.`9110`.Parameter.Error) {
            try Self.coder.serialize(self, into: &bytes)
        } catch {
            throw .invalidParameter(error)
        }
        return bytes
    }
}

extension IETF.RFC.`9110`.Token {

    static var filename: Self { Self(unchecked: "filename") }

    static var extendedFilename: Self { Self(unchecked: "filename*") }

    var folded: String { description.lowercased() }

    var isExtended: Bool { description.utf8.count > 1 && description.hasSuffix("*") }

    func matches(_ other: Self) -> Bool { folded == other.folded }
}
