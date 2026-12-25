import IETF_RFC_5646
import IETF_RFC_6266
import IETF_RFC_8187
import Testing

@Suite
struct `IETF.RFC.6266.Filename Tests` {

    @Test(arguments: [
        ("example.html", "attachment; filename=example.html"),
        ("an example.html", "attachment; filename=\"an example.html\""),
        ("", "attachment; filename=\"\""),
        ("€ rates", "attachment; filename=\"_ rates\"; filename*=UTF-8''%E2%82%AC%20rates"),
        ("100%A9.txt", "attachment; filename=100_A9.txt; filename*=UTF-8''100%25A9.txt"),
        ("a\"b\\c", "attachment; filename=a_b_c; filename*=UTF-8''a%22b%5Cc"),
        ("a\r\nb", "attachment; filename=a_b; filename*=UTF-8''a%0D%0Ab"),
    ])
    func `writes both forms where the plain one cannot carry the name`(name: String, text: String) throws {
        let field = ContentDisposition.attachment(filename: Filename(name))
        #expect(field.description == text)
        #expect(try ContentDisposition(text) == field)
        #expect(try ContentDisposition(text).filename?.name == name)
    }

    @Test
    func `a caller gives its own fallback and a language`() throws {
        let english = try IETF.RFC.`5646`.Tag("en")
        let extended = IETF.RFC.`8187`.ExtendedValue(text: "€ rates", language: english)
        let filename = try Filename(plain: "EURO rates", extended: extended)
        #expect(filename.name == "€ rates")
        #expect(
            ContentDisposition.attachment(filename: filename).description
                == "attachment; filename=\"EURO rates\"; filename*=UTF-8'en'%E2%82%AC%20rates"
        )
        #expect(Filename("rates", language: english).extended?.language == english)
    }

    @Test
    func `refuses a fallback that is not plain`() {
        do throws(Filename.Error) {
            _ = try Filename(plain: "€ rates")
            Issue.record("accepted")
        } catch {
            #expect(error == .notPlain("€ rates"))
        }
    }

    @Test(
        arguments: [
            ("example.html", false, "example.html"),
            ("/etc/passwd", true, "passwd"),
            ("..\\..\\boot.ini", true, "boot.ini"),
            ("a/b\\c.txt", true, "c.txt"),
            ("a/\u{0338}b", true, "\u{0338}b"),
            (" \u{202E}a\u{0007} b.txt ", false, "a b.txt"),
            ("folder/", true, nil),
            ("a/..", true, nil),
            ("a/ .. ", true, nil),
            (".", false, nil),
            ("~", false, nil),
            ("|", false, nil),
            ("", false, nil),
        ] as [(String, Bool, String?)]
    )
    func `gives the last path segment of a name, by section 4.3`(name: String, separated: Bool, segment: String?) {
        let filename = Filename(name)
        #expect(filename.hasPathSeparator == separated)
        #expect(filename.lastPathSegment == segment)
        #expect(filename.name == name)
    }
}
