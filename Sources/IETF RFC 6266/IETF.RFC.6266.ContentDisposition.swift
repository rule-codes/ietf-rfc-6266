public import IETF_RFC_2183
public import IETF_RFC_9110

extension IETF.RFC.`6266` {

    public struct ContentDisposition: Hashable {

        public let type: IETF.RFC.`2183`.DispositionType

        public let filename: Filename?

        public let extensions: [IETF.RFC.`9110`.Parameter]

        private init(
            validated type: IETF.RFC.`2183`.DispositionType,
            filename: Filename?,
            extensions: [IETF.RFC.`9110`.Parameter] = []
        ) {
            self.type = type
            self.filename = filename
            self.extensions = extensions
        }
    }
}

extension IETF.RFC.`6266`.ContentDisposition {

    public init(
        type: IETF.RFC.`2183`.DispositionType,
        filename: IETF.RFC.`6266`.Filename? = nil,
        extensions: [IETF.RFC.`9110`.Parameter] = []
    ) throws(Error) {
        do throws(IETF.RFC.`9110`.Token.Error) {
            _ = try IETF.RFC.`9110`.Token(type.description)
        } catch {
            throw .invalidType(error)
        }
        var names: Set<String> = []
        for parameter in extensions {
            guard !parameter.name.matches(.filename), !parameter.name.matches(.extendedFilename) else {
                throw .reservedParameter(parameter.name)
            }
            guard names.insert(parameter.name.folded).inserted else { throw .duplicateParameter(parameter.name) }
            try parameter.validate()
        }
        self.init(validated: type, filename: filename, extensions: extensions)
    }

    public static func attachment(filename: IETF.RFC.`6266`.Filename? = nil) -> Self {
        Self(validated: .attachment, filename: filename)
    }

    public static func inline(filename: IETF.RFC.`6266`.Filename? = nil) -> Self {
        Self(validated: .inline, filename: filename)
    }
}

extension IETF.RFC.`6266`.ContentDisposition {

    public var isAttachment: Bool { type != .inline }
}
