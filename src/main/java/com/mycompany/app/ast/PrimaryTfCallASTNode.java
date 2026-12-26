package com.mycompany.app.ast;

import java.util.Map;
import java.util.Map.Entry;

import com.mycompany.app.PrimaryType;
import com.mycompany.app.ast.visitor.ASTNodeVisitor;

import network.MonitorNetNode;
import network.NetNode;

public class PrimaryTfCallASTNode extends ASTNode {

    public PrimaryType primaryType;

    private static void debugPrintNet(Map<String, NetNode> net) {
        System.out.println("net: " + net);
        for (Entry<String, NetNode> entry : net.entrySet()) {
            System.out.println("net.entry: key: " + entry.getKey() + ", value: " + entry.getValue().toString());
        }
    }

    public boolean execute(ModuleDeclaractionASTNode module) {

        switch (primaryType) {

            case DISPLAY:
                for (ASTNode child : children.get(0).children) {
                    System.out.println(child.value);
                }
                break;

            case FINISH:
                //throw new RuntimeException("Finish");
                return false;

            case MONITOR:
                // System.out.println("[PrimaryTfCallASTNode] Registering Monitor ...");

                Map<String, NetNode> net = module.net;

                MonitorNetNode monitorNetNode = new MonitorNetNode();
                monitorNetNode.name = "monitor_" + monitorNetNode.id;
                monitorNetNode.net = net;

                net.put(monitorNetNode.name, monitorNetNode);

                ASTNode child_0 = children.get(0);

                // int count = 0;
                for (ASTNode expr : child_0.children) {



                    //if (count == 1) {
                    //    String formatString = expr.value.trim();
                    //    if (formatString.startsWith("\"")) {
                    //        formatString = formatString.substring(1, formatString.length()-1);
                    //    }
                    //    monitorNetNode.formatString = formatString;
                    //}
//
                    //if (count < 2) {
                    //    count++;
                    //    continue;
                    //}

                    // System.out.println("expr: " + expr);

                    if (expr instanceof PrimaryTfCallASTNode) {

                        PrimaryTfCallASTNode primaryTfCallASTNode = (PrimaryTfCallASTNode) expr;
                        switch (primaryTfCallASTNode.primaryType) {

                            case DISPLAY:
                                throw new RuntimeException();
                                // break;

                            case FINISH:
                                throw new RuntimeException();
                                // break;

                            case MONITOR:
                                throw new RuntimeException();
                                // break;

                            case TIME:
                                monitorNetNode.parameterList.add("$time");
                                // System.out.println("Param: primitive: $time");
                                break;
                        }

                    } else {

                        monitorNetNode.parameterList.add(expr.value.trim());

                        String signalName = expr.value.trim();

                        // System.out.println("Param: signalName: " + signalName);

                        //monitorNetNode.signalList.add(signalName);

                        // let all signals which appear in the $monitor connect
                        // to the monitor so it is triggered by changes in any of this signals
                        if (net.containsKey(signalName)) {
                            NetNode signalNetNode = net.get(signalName);
                            signalNetNode.downStreamNodes.add(monitorNetNode);
                        }

                    }

                    // count++;
                }

                // DEBUG - output the net
                // debugPrintNet(net);

                // System.out.println("[PrimaryTfCallASTNode] Registering Monitor done.");
                break;

            case TIME:
                throw new RuntimeException("time");

            default:
                throw new RuntimeException("Unknown primitive " + primaryType);
        }

        return true;
    }

    public void visit(ASTNodeVisitor astNodeVisitor) {
        // System.out.println("visit " + this.getClass());
        astNodeVisitor.visit(this);
        for (ASTNode child : children) {
            child.visit(astNodeVisitor);
        }
    }
}
