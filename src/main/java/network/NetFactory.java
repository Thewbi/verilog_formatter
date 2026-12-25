package network;

import java.util.HashMap;
import java.util.Map;

import com.mycompany.app.ast.ASTNode;
import com.mycompany.app.common.Factory;

public class NetFactory implements Factory<ASTNode, Map<String, NetNode>> {

    public Map<String, NetNode> nodes = new HashMap<>();

    @Override
    public Map<String, NetNode> produce(ASTNode rootASTNode) {

        NetASTNodeVisitor netASTNodeVisitor = new NetASTNodeVisitor();
        netASTNodeVisitor.nodes = nodes;
        netASTNodeVisitor.start(rootASTNode);

        return nodes;
    }

}
