public import Byte
import IETF_RFC_2183
import IETF_RFC_8187
public import IETF_RFC_9110

extension IETF.RFC.`6266`.ContentDisposition {

    public init(_ value: IETF.RFC.`9110`.Field.Value) throws(Error) {
        try self.init(bytes: value.bytes)
    }

    public init(_ text: some StringProtocol) throws(Error) {
        try self.init(bytes: text.utf8.map(Byte.init(bitPattern:)))
    }

    public init(bytes: some Swift::Collection<Byte>) throws(Error) {
        var input = Array(bytes)[...]
        Self.skipWhitespace(&input)
        let type = try Self.type(&input)
        var filename: String?
        var extendedFilename: IETF.RFC.`8187`.ExtendedValue?
        var extensions: [IETF.RFC.`9110`.Parameter] = []
        while let parameter = try Self.parameter(&input) {
            if parameter.name.matches(.filename) {
                guard filename == nil else { throw .duplicateParameter(parameter.name) }
                filename = parameter.value
            } else if parameter.name.matches(.extendedFilename) {
                guard extendedFilename == nil else { throw .duplicateParameter(parameter.name) }
                extendedFilename = try parameter.extendedValue()
            } else {
                extensions.append(parameter)
            }
        }
        try self.init(
            type: type,
            filename: IETF.RFC.`6266`.Filename(received: filename, extended: extendedFilename),
            extensions: extensions
        )
    }

    private static func type(_ input: inout ArraySlice<Byte>) throws(Error) -> IETF.RFC.`2183`.DispositionType {
        let token: IETF.RFC.`9110`.Token
        do throws(IETF.RFC.`9110`.Token.Error) {
            token = try IETF.RFC.`9110`.Token.coder.parse(&input)
        } catch {
            throw .invalidType(error)
        }
        do throws(IETF.RFC.`2183`.DispositionType.Error) {
            return try IETF.RFC.`2183`.DispositionType(token.description)
        } catch {
            preconditionFailure("every token of HTTP is a disposition type of RFC 2183: \(error)")
        }
    }

    private static func parameter(_ input: inout ArraySlice<Byte>) throws(Error) -> IETF.RFC.`9110`.Parameter? {
        skipWhitespace(&input)
        guard !input.isEmpty else { return nil }
        guard skip(UInt8(ascii: ";"), in: &input) else { throw .invalidParameter(.expectedPrefix) }
        repeat { skipWhitespace(&input) } while skip(UInt8(ascii: ";"), in: &input)
        guard !input.isEmpty else { return nil }
        let name = try name(&input)
        skipWhitespace(&input)
        guard skip(UInt8(ascii: "="), in: &input) else { throw .invalidParameter(.expectedEquals) }
        skipWhitespace(&input)
        return IETF.RFC.`9110`.Parameter(name: name, value: try value(&input, of: name))
    }

    private static func name(_ input: inout ArraySlice<Byte>) throws(Error) -> IETF.RFC.`9110`.Token {
        do throws(IETF.RFC.`9110`.Token.Error) {
            return try IETF.RFC.`9110`.Token.coder.parse(&input)
        } catch {
            throw .invalidParameter(.expectedName(error))
        }
    }

    private static func value(
        _ input: inout ArraySlice<Byte>,
        of name: IETF.RFC.`9110`.Token
    ) throws(Error) -> String {
        if name.isExtended {
            do throws(IETF.RFC.`9110`.Token.Error) {
                return try IETF.RFC.`9110`.Token.coder.parse(&input).description
            } catch {
                throw .invalidParameter(.invalidTokenValue(error))
            }
        }
        do throws(IETF.RFC.`9110`.Parameter.Error) {
            return try IETF.RFC.`9110`.Parameter.Value<ArraySlice<Byte>, [Byte]>().parse(&input)
        } catch {
            throw .invalidParameter(error)
        }
    }

    private static func skipWhitespace(_ input: inout ArraySlice<Byte>) {
        IETF.RFC.`9110`.OWS.Coder<ArraySlice<Byte>, [Byte]>().parse(&input)
    }

    private static func skip(_ delimiter: UInt8, in input: inout ArraySlice<Byte>) -> Bool {
        guard input.first?.bitPattern == delimiter else { return false }
        input.removeFirst()
        return true
    }
}
