package network;

/**
 * SignalNetNode
 *
 * e.g. logic a, b, sel, n_sel, f1, f2, f;
 */
public class SignalNetNode extends NetNode {

    public String dataType;

    @Override
    public String toString() {
        StringBuilder stringBuilder = new StringBuilder();
        stringBuilder.append(dataType).append(":").append(name);
        return stringBuilder.toString();
    }

}
