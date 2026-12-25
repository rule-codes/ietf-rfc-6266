import Byte
import IETF_RFC_2183
public import IETF_RFC_9110

extension IETF.RFC.`6266`.ContentDisposition: CustomStringConvertible {

    public var description: String {
        let parameters = (filename?.parameters ?? []) + extensions
        return parameters.reduce(into: type.description) { text, parameter in
            do throws(Error) {
                text += "; " + String(decoding: try parameter.serialized().map(\.bitPattern), as: UTF8.self)
            } catch {
                preconditionFailure("every initializer refuses a parameter that cannot be written: \(error)")
            }
        }
    }
}

extension IETF.RFC.`9110`.Field.Value {

    public init(contentDisposition: IETF.RFC.`6266`.ContentDisposition) {
        self.init(unchecked: contentDisposition.description)
    }
}

extension IETF.RFC.`9110`.Field.Name {

    public static var contentDisposition: Self { Self(unchecked: "Content-Disposition") }
}
