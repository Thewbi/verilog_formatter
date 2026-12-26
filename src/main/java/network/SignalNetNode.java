package network;

import java.util.ArrayList;
import java.util.List;

import simulation.Event;

/**
 * SignalNetNode
 *
 * e.g. logic a, b, sel, n_sel, f1, f2, f;
 */
public class SignalNetNode extends NetNode {

    public String dataType;

    public String value = "x";

    public List<Event> setValue(int currentTime, String newValue) {

        boolean hasChanged = false;
        if (value != newValue) {
            hasChanged = true;

            // TODO: trigger any existing $monitor statements. They have to evaluate and print if values in their sensitivity list changed

            value = newValue;
        }

        List<Event> resultList = new ArrayList<>();
        if (hasChanged) {
            for (NetNode netNode : downStreamNodes) {

                List<Event> result = netNode.upStreamChanged(currentTime, this.name, this.value);
                resultList.addAll(result);
            }
        }

        return resultList;
    }

    public String getValue() {
        return value;
    }

    @Override
    public String toString() {

        StringBuilder stringBuilder = new StringBuilder();
        stringBuilder.append(dataType).append(":").append(name);

        // downstream
        stringBuilder.append(" downstream: ");
        int count = 0;
        for (NetNode netnode : downStreamNodes) {
            if (count > 0) {
                stringBuilder.append(",");
            }
            stringBuilder.append(netnode.name);
            count++;
        }

        return stringBuilder.toString();
    }

}
