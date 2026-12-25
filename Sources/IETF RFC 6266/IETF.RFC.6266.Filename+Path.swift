extension IETF.RFC.`6266`.Filename {

    public var hasPathSeparator: Bool {
        name.utf8.contains(where: Self.isPathSeparator)
    }

    public var lastPathSegment: String? {
        let start = name.utf8.lastIndex(where: Self.isPathSeparator).map(name.utf8.index(after:))
        let visible = name[(start ?? name.startIndex)...].unicodeScalars.filter {
            $0.properties.generalCategory != .control && !$0.properties.isBidiControl
        }
        guard
            let first = visible.firstIndex(where: { !$0.properties.isWhitespace }),
            let last = visible.lastIndex(where: { !$0.properties.isWhitespace })
        else { return nil }
        var scalars = String.UnicodeScalarView()
        scalars.append(contentsOf: visible[first...last])
        let name = String(scalars)
        return Self.special.contains(name) ? nil : name
    }

    private static var special: [String] { [".", "..", "~", "|"] }

    private static func isPathSeparator(_ byte: UInt8) -> Bool {
        byte == UInt8(ascii: "/") || byte == UInt8(ascii: "\\")
    }
}
