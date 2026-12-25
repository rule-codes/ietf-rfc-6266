public import IETF_RFC_8187
public import IETF_RFC_9110

extension IETF.RFC.`6266`.ContentDisposition {

    public enum Error: Swift::Error, Hashable {

        case invalidType(IETF.RFC.`9110`.Token.Error)

        case invalidParameter(IETF.RFC.`9110`.Parameter.Error)

        case invalidExtendedValue(IETF.RFC.`9110`.Token, IETF.RFC.`8187`.ExtendedValue.Error)

        case duplicateParameter(IETF.RFC.`9110`.Token)

        case reservedParameter(IETF.RFC.`9110`.Token)
    }
}
