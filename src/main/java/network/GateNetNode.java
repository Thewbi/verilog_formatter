package network;

import java.util.ArrayList;
import java.util.List;

import com.mycompany.app.ast.ExpressionStatementASTNode;
import com.mycompany.app.ast.GateType;

import simulation.AssignmentEvent;
import simulation.Event;

/**
 * GateNetNode
 *
 * e.g. and, or, not
 */
public class GateNetNode extends NetNode {

    public GateType gateType;

    public int delay;

    public List<Event> upStreamChanged(int currentTime,
        String upstreamSignalName, String upstreamSignalValue) {

        // add current time and delay to determine the time when this gate will change it's value
        // t' = current_t + delay
        // determine the new value
        // schedule an event at time t` with the new value

        // DEBUG
        //System.out.println("NodeName: " + name);
        //
        //System.out.println("upstream");
        //for (NetNode upStreamNetNode : upStreamNodes) {
        //    System.out.println(upStreamNetNode);
        //}
        //
        //System.out.println("downstream");
        //for (NetNode downStreamNetNode : downStreamNodes) {
        //    System.out.println(downStreamNetNode);
        //}

        String result = null;

        switch (gateType) {

            case AND:

                for (NetNode upStreamNetNode : upStreamNodes) {
                    // System.out.println(upStreamNetNode);
                    if (result == null) {
                        result = upStreamNetNode.getValue();
                    } else if (result.equalsIgnoreCase("x") && upStreamNetNode.getValue().equalsIgnoreCase("x")) {
                        result = "x";
                    } else if (result.equalsIgnoreCase("0") && upStreamNetNode.getValue().equalsIgnoreCase("x")) {
                        result = "0";
                    } else if (result.equalsIgnoreCase("0") && upStreamNetNode.getValue().equalsIgnoreCase("0")) {
                        result = "0";
                    } else if (result.equalsIgnoreCase("1") && upStreamNetNode.getValue().equalsIgnoreCase("0")) {
                        result = "0";
                    } else if (result.equalsIgnoreCase("0") && upStreamNetNode.getValue().equalsIgnoreCase("1")) {
                        result = "0";
                    } else if (result.equalsIgnoreCase("1") && upStreamNetNode.getValue().equalsIgnoreCase("1")) {
                        result = "1";
                    } else {
                        System.out.println("result: " + result);
                        System.out.println("upStreamNetNode.getValue(): " + upStreamNetNode.getValue());
                        throw new RuntimeException();
                    }
                }
                break;

            case NOR:
            case XOR:
            case XNOR:
            case NAND:
            case UNKNOWN:
                throw new RuntimeException();

            case OR:
                for (NetNode upStreamNetNode : upStreamNodes) {
                    // System.out.println(upStreamNetNode);
                    if (result == null) {
                        result = upStreamNetNode.getValue();
                    } else if (result.equalsIgnoreCase("x") && upStreamNetNode.getValue().equalsIgnoreCase("x")) {
                        result = "x";
                    } else if (result.equalsIgnoreCase("x") && upStreamNetNode.getValue().equalsIgnoreCase("0")) {
                        result = "x";
                    } else if (result.equalsIgnoreCase("0") && upStreamNetNode.getValue().equalsIgnoreCase("x")) {
                        result = "0";
                    } else if (result.equalsIgnoreCase("0") && upStreamNetNode.getValue().equalsIgnoreCase("0")) {
                        result = "0";
                    } else if (result.equalsIgnoreCase("1") && upStreamNetNode.getValue().equalsIgnoreCase("0")) {
                        result = "1";
                    } else if (result.equalsIgnoreCase("0") && upStreamNetNode.getValue().equalsIgnoreCase("1")) {
                        result = "1";
                    } else if (result.equalsIgnoreCase("1") && upStreamNetNode.getValue().equalsIgnoreCase("1")) {
                        result = "1";
                    } else {
                        System.out.println("result: " + result);
                        System.out.println("upStreamNetNode.getValue(): " + upStreamNetNode.getValue());
                        throw new RuntimeException();
                    }
                }
                break;

            case NOT:
                for (NetNode upStreamNetNode : upStreamNodes) {
                    // System.out.println(upStreamNetNode);
                    //if (result == null) {
                    //    result = upStreamNetNode.getValue();
                    //}
                    if (upStreamNetNode.getValue().equalsIgnoreCase("x")) {
                        result = "x";
                    } else if (upStreamNetNode.getValue().equalsIgnoreCase("0")) {
                        result = "1";
                    } else if (upStreamNetNode.getValue().equalsIgnoreCase("1")) {
                        result = "0";
                    } else {
                        System.out.println("result: " + result);
                        System.out.println("upStreamNetNode.getValue(): " + upStreamNetNode.getValue());
                        throw new RuntimeException();
                    }
                }
                break;
        }

        int eventTime = currentTime + delay;

        List<Event> resultList = new ArrayList<>();

        for (NetNode downStreamNetNode : downStreamNodes) {
            // System.out.println(downStreamNetNode);

            AssignmentEvent event = new AssignmentEvent();
            event.time = eventTime;
            event.signalName = downStreamNetNode.name;
            event.expression = new ExpressionStatementASTNode();
            event.expression.value = result;

            resultList.add(event);
        }

        return resultList;
    }

    @Override
    public String toString() {

        StringBuilder stringBuilder = new StringBuilder();
        stringBuilder.append(gateType).append(":").append(name);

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
