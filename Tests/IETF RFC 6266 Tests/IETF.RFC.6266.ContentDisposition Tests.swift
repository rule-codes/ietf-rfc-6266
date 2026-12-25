import Byte
import IETF_RFC_2183
import IETF_RFC_6266
import IETF_RFC_8187
import IETF_RFC_9110
import Testing

typealias ContentDisposition = IETF.RFC.`6266`.ContentDisposition
typealias Filename = IETF.RFC.`6266`.Filename

@Suite
struct `IETF.RFC.6266.ContentDisposition Tests` {

    @Test
    func `the first example of section 5, a token`() throws {
        let field = try ContentDisposition("Attachment; filename=example.html")
        #expect(field.type == .attachment)
        #expect(field.isAttachment)
        #expect(field.filename?.name == "example.html")
        #expect(field.description == "Attachment; filename=example.html")
    }

    @Test
    func `the second example of section 5, a quoted string after a space`() throws {
        let field = try ContentDisposition("INLINE; FILENAME= \"an example.html\"")
        #expect(field.type == .inline)
        #expect(!field.isAttachment)
        #expect(field.filename?.name == "an example.html")
        #expect(field.description == "INLINE; filename=\"an example.html\"")
    }

    @Test
    func `the third example of section 5, an extended value`() throws {
        let field = try ContentDisposition("attachment; filename*= UTF-8''%e2%82%ac%20rates")
        #expect(field.filename?.name == "€ rates")
        #expect(field.filename?.plain == nil)
        #expect(field.description == "attachment; filename*=UTF-8''%E2%82%AC%20rates")
    }

    @Test(arguments: [
        "attachment; filename=\"EURO rates\"; filename*=utf-8''%e2%82%ac%20rates",
        "attachment; filename*=utf-8''%e2%82%ac%20rates; filename=\"EURO rates\"",
    ])
    func `the fourth example of section 5 prefers the extended name in either order`(text: String) throws {
        let field = try ContentDisposition(text)
        #expect(field.filename?.name == "€ rates")
        #expect(field.filename?.plain == "EURO rates")
        #expect(field.description == "attachment; filename=\"EURO rates\"; filename*=UTF-8''%E2%82%AC%20rates")
        #expect(try ContentDisposition(field.description) == field)
    }

    @Test
    func `an unknown type is treated as attachment and kept`() throws {
        let field = try ContentDisposition("x-custom")
        #expect(field.isAttachment)
        #expect(field.type != .attachment)
        #expect(field.filename == nil)
        #expect(field.description == "x-custom")
    }

    @Test
    func `every token of HTTP is read as a type`() throws {
        let token = String(decoding: (UInt8.min...UInt8.max).filter(IETF.RFC.`9110`.Token.isTchar), as: UTF8.self)
        #expect(token.utf8.count == 77)
        #expect(try ContentDisposition(token).type.description == token)
    }

    @Test
    func `other parameters are kept`() throws {
        let field = try ContentDisposition("attachment ; size=12;title*=UTF-8''%C2%A3 ; note=\"a;\\\"b\" ;")
        #expect(field.extensions.map(\.name.rawValue) == ["size", "title*", "note"])
        #expect(field.extensions.map(\.value) == ["12", "UTF-8''%C2%A3", "a;\"b"])
        #expect(field.description == "attachment; size=12; title*=UTF-8''%C2%A3; note=\"a;\\\"b\"")
        #expect(try ContentDisposition(field.description) == field)
    }

    @Test
    func `reads from and writes to a field value`() throws {
        let field = ContentDisposition.attachment(filename: Filename("naïve plan.pdf"))
        let value = IETF.RFC.`9110`.Field.Value(contentDisposition: field)
        #expect(value.text == "attachment; filename=\"na_ve plan.pdf\"; filename*=UTF-8''na%C3%AFve%20plan.pdf")
        #expect(try ContentDisposition(value) == field)
        #expect(IETF.RFC.`9110`.Field.Name.contentDisposition.rawValue == "Content-Disposition")
        #expect(ContentDisposition.inline().description == "inline")
    }

    @Test
    func `reads a plain name sent as raw UTF-8`() throws {
        let field = try ContentDisposition("attachment; filename=\"é.txt\"")
        #expect(field.filename == Filename("é.txt"))
        let both = try ContentDisposition("attachment; filename=\"é.txt\"; filename*=UTF-8''%C3%A8.txt")
        #expect(both.filename?.name == "è.txt")
        #expect(both.filename?.plain == "_.txt")
    }

    @Test(arguments: [
        ("", ContentDisposition.Error.invalidType(.empty)),
        ("; filename=a", .invalidType(.empty)),
        ("attachment filename=a", .invalidParameter(.expectedPrefix)),
        ("attachment; filename=a b", .invalidParameter(.expectedPrefix)),
        ("attachment; =a", .invalidParameter(.expectedName(.empty))),
        ("attachment; filename", .invalidParameter(.expectedEquals)),
        ("attachment; filename=", .invalidParameter(.invalidValue(.expectedOpenQuote))),
        ("attachment; filename=\"a", .invalidParameter(.invalidValue(.unexpectedEndOfInput))),
        ("attachment; filename*=\"UTF-8''a\"", .invalidParameter(.invalidTokenValue(.empty))),
        ("attachment; filename=a; FileName=b", .duplicateParameter(IETF.RFC.`9110`.Token(unchecked: "FileName"))),
        (
            "attachment; filename*=UTF-8''a; filename*=UTF-8''b",
            .duplicateParameter(IETF.RFC.`9110`.Token(unchecked: "filename*"))
        ),
        ("attachment; size=1; Size=2", .duplicateParameter(IETF.RFC.`9110`.Token(unchecked: "Size"))),
        (
            "attachment; filename=a; filename*=UTF-8''%A3",
            .invalidExtendedValue(IETF.RFC.`9110`.Token(unchecked: "filename*"), .invalidUTF8)
        ),
        (
            "attachment; title*=a",
            .invalidExtendedValue(IETF.RFC.`9110`.Token(unchecked: "title*"), .missingDelimiter)
        ),
    ])
    func `refuses an invalid field`(text: String, error: ContentDisposition.Error) {
        #expect(failure { () throws(ContentDisposition.Error) in try ContentDisposition(text) } == error)
    }

    @Test
    func `refuses a type that is no token of HTTP`() throws {
        let braces = try IETF.RFC.`2183`.DispositionType("a{b")
        let error = failure { () throws(ContentDisposition.Error) in try ContentDisposition(type: braces) }
        #expect(error == .invalidType(.invalidCharacter(UInt8(ascii: "{"))))
    }

    @Test(arguments: [
        ("Filename", "a", ContentDisposition.Error.reservedParameter(IETF.RFC.`9110`.Token(unchecked: "Filename"))),
        (
            "a", "b\r\nSet-Cookie: c",
            .invalidParameter(.invalidValue(.invalidCharacter(Byte(bitPattern: 0x0D))))
        ),
        ("a*", "b", .invalidExtendedValue(IETF.RFC.`9110`.Token(unchecked: "a*"), .missingDelimiter)),
    ])
    func `refuses a parameter that cannot be written`(name: String, value: String, error: ContentDisposition.Error) {
        let parameter = IETF.RFC.`9110`.Parameter(name: IETF.RFC.`9110`.Token(unchecked: name), value: value)
        let found = failure { () throws(ContentDisposition.Error) in
            try ContentDisposition(type: .attachment, extensions: [parameter])
        }
        #expect(found == error)
    }

    private func failure(
        of body: () throws(ContentDisposition.Error) -> ContentDisposition
    ) -> ContentDisposition.Error? {
        do throws(ContentDisposition.Error) {
            _ = try body()
            return nil
        } catch {
            return error
        }
    }
}
