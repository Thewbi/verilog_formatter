package com.mycompany.app.ast;

/**
 * GateType
 * <pre>
 * // basic gate instantiations.
 * and a1(OUT, IN1, IN2);
 * nand na1(OUT, IN1, IN2);
 * or or1(OUT, IN1, IN2);
 * nor nor1(OUT, IN1, IN2);
 * xor x1(OUT, IN1, IN2);
 * xnor nx1(OUT, IN1, IN2);
 *
 * // More than two inputs; The user can specify arbitrary amounts of inputs
 * nand na1_3inp(OUT, IN1, IN2, IN3);
 *
 * // gate instantiation without instance name
 * and (OUT, IN1, IN2); // legal gate instantiation
 * </pre>
 */
public enum GateType {

    AND,

    NAND,

    OR,

    NOR,

    XOR,

    XNOR,

    UNKNOWN;

    public static GateType fromString(final String data) {

        String gateTypeAsString = data.trim().toLowerCase();
        if (gateTypeAsString.equalsIgnoreCase("and")) {
            return AND;
        } else if (gateTypeAsString.equalsIgnoreCase("nand")) {
            return NAND;
        } else if (gateTypeAsString.equalsIgnoreCase("or")) {
            return OR;
        } else if (gateTypeAsString.equalsIgnoreCase("nor")) {
            return NOR;
        } else if (gateTypeAsString.equalsIgnoreCase("xor")) {
            return XOR;
        } else if (gateTypeAsString.equalsIgnoreCase("xnor")) {
            return XNOR;
        }
        // else if (gateTypeAsString.equalsIgnoreCase("nand_3")) {
        //     return NAND_3;
        // }

        return UNKNOWN;
    }

    public static String toString(final GateType data) {

        switch (data) {

            case AND:
                return "and";

            case NAND:
                return "nand";

            case OR:
                return "or";

            case NOR:
                return "nor";

            case XOR:
                return "xor";

            case XNOR:
                return "xnor";

            // case NAND_3:
            //     return "nand_3";

            default:
                return "UNKNOWN";
        }
    }
}
