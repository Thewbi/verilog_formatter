package network;

import java.util.ArrayList;
import java.util.List;

import simulation.Event;

public abstract class NetNode {

    public String name;

    public List<NetNode> downStreamNodes = new ArrayList<>();

    public List<NetNode> upStreamNodes = new ArrayList<>();

    public String getValue() {
        throw new RuntimeException();
    }

    public List<Event> setValue(int currentTime, String newValue) {
        throw new RuntimeException();
    }

    public void connectTo(NetNode netNode) {
        downStreamNodes.add(netNode);
        netNode.upStreamNodes.add(this);
    }

    public String toString() {
        return name;
    }

    public List<Event> upStreamChanged(int currentTime, String upstreamSignalName, String upstreamSignalValue) {
        // TODO Auto-generated method stub
        throw new UnsupportedOperationException("Unimplemented method 'upStreamChanged'");
    }

}
