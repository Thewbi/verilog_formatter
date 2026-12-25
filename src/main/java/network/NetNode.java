package network;

import java.util.ArrayList;
import java.util.List;

public class NetNode {

    public String name;

    public List<NetNode> downStreamNodes = new ArrayList<>();

    public String toString() {
        return name;
    }

}
