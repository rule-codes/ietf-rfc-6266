public import IETF_RFC_5646
public import IETF_RFC_8187
import IETF_RFC_9110

extension IETF.RFC.`6266` {

    public struct Filename: Hashable {

        public let name: String

        public let plain: String?

        public let extended: IETF.RFC.`8187`.ExtendedValue?

        private init(name: String, plain: String?, extended: IETF.RFC.`8187`.ExtendedValue?) {
            self.name = name
            self.plain = plain
            self.extended = extended
        }
    }
}

extension IETF.RFC.`6266`.Filename {

    public init(_ name: String, language: IETF.RFC.`5646`.Tag? = nil) {
        if language == nil, Self.isFaithful(plain: name) {
            self.init(name: name, plain: name, extended: nil)
        } else {
            self.init(
                name: name,
                plain: Self.substituted(name),
                extended: IETF.RFC.`8187`.ExtendedValue(text: name, language: language)
            )
        }
    }

    public init(extended: IETF.RFC.`8187`.ExtendedValue) {
        self.init(name: extended.text, plain: nil, extended: extended)
    }

    public init(plain: String, extended: IETF.RFC.`8187`.ExtendedValue? = nil) throws(Error) {
        guard !IETF.RFC.`8187`.ExtendedValue.isNeeded(for: plain) else { throw .notPlain(plain) }
        self.init(name: extended?.text ?? plain, plain: plain, extended: extended)
    }

    init?(received plain: String?, extended: IETF.RFC.`8187`.ExtendedValue?) {
        guard let plain else {
            guard let extended else { return nil }
            self.init(extended: extended)
            return
        }
        let isPlain = !IETF.RFC.`8187`.ExtendedValue.isNeeded(for: plain)
        self.init(
            name: extended?.text ?? plain,
            plain: isPlain ? plain : Self.substituted(plain),
            extended: isPlain ? extended : extended ?? IETF.RFC.`8187`.ExtendedValue(text: plain)
        )
    }
}

extension IETF.RFC.`6266`.Filename {

    var parameters: [IETF.RFC.`9110`.Parameter] {
        var parameters: [IETF.RFC.`9110`.Parameter] = []
        if let plain {
            parameters.append(IETF.RFC.`9110`.Parameter(name: .filename, value: plain))
        }
        if let extended {
            parameters.append(IETF.RFC.`9110`.Parameter(name: .extendedFilename, value: extended.description))
        }
        return parameters
    }

    private static func isFaithful(plain name: String) -> Bool {
        !IETF.RFC.`8187`.ExtendedValue.isNeeded(for: name) && !name.utf8.contains(where: isMisread)
    }

    private static func substituted(_ name: String) -> String {
        String(name.map { isFaithful(plain: String($0)) ? $0 : "_" })
    }

    private static func isMisread(_ byte: UInt8) -> Bool {
        byte == UInt8(ascii: "%") || byte == UInt8(ascii: "\\") || byte == UInt8(ascii: "\"")
    }
}
