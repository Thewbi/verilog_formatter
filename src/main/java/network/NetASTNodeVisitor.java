package network;

import java.util.Map;

import com.mycompany.app.ast.ASTNode;
import com.mycompany.app.ast.DataDeclarationASTNode;
import com.mycompany.app.ast.DataTypeASTNode;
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

            nodes.put(signalName, signalNetNode);
        }
    }

    public void visit(GateInstantiationASTNode gateInstantiationASTNode) {
        System.out.println("GateInstantiationASTNode");

        System.out.println("gateInstantiationASTNode: " + gateInstantiationASTNode);
    }

}
