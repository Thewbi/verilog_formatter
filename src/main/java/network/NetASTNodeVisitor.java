package network;

import java.util.Map;

import com.mycompany.app.ast.ASTNode;
import com.mycompany.app.ast.DataDeclarationASTNode;
import com.mycompany.app.ast.DataTypeASTNode;
import com.mycompany.app.ast.ExpressionStatementASTNode;
import com.mycompany.app.ast.GateInstantiationASTNode;
import com.mycompany.app.ast.visitor.BaseASTNodeVisitor;

public class NetASTNodeVisitor extends BaseASTNodeVisitor {

    public Map<String, NetNode> nodes;

    public void visit(DataDeclarationASTNode dataDeclarationASTNode) {
        // System.out.println("DataDeclarationASTNode");
        // System.out.println("dataDeclarationASTNode: " + dataDeclarationASTNode);

        String signalDataType = ((DataTypeASTNode) dataDeclarationASTNode.dataType).value;

        ASTNode child_0 = dataDeclarationASTNode.children.get(0);
        for (ASTNode child : child_0.children) {

            // System.out.println("signal: " + child.value);

            String signalName = child.value;

            SignalNetNode signalNetNode = new SignalNetNode();
            signalNetNode.dataType = signalDataType;
            signalNetNode.name = signalName;

            nodes.put(signalNetNode.name, signalNetNode);
        }
    }

    public void visit(GateInstantiationASTNode gateInstantiationASTNode) {

        //System.out.println("GateInstantiationASTNode");
        //System.out.println("gateInstantiationASTNode: " + gateInstantiationASTNode);

        GateNetNode gateNetNode = new GateNetNode();
        gateNetNode.name = gateInstantiationASTNode.name;
        gateNetNode.gateType = gateInstantiationASTNode.gateType;
        gateNetNode.delay = gateInstantiationASTNode.delay;

        nodes.put(gateNetNode.name, gateNetNode);

        for (ExpressionStatementASTNode inputPort : gateInstantiationASTNode.inputPorts) {
            String signalName = inputPort.value;

            NetNode inputNetNode = nodes.get(signalName);
            inputNetNode.connectTo(gateNetNode);
        }

        ExpressionStatementASTNode outputPort = gateInstantiationASTNode.outputPort;

        NetNode downstreamNetNode = nodes.get(outputPort.value);
        gateNetNode.connectTo(downstreamNetNode);
    }

}
