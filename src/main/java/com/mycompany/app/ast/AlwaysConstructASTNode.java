package com.mycompany.app.ast;

import com.mycompany.app.ast.visitor.ASTNodeVisitor;

public class AlwaysConstructASTNode extends ASTNode {

    public void visit(ASTNodeVisitor astNodeVisitor) {
        // System.out.println("[AlwaysConstructASTNode] visit " + this.getClass());
        astNodeVisitor.visit(this);
        for (ASTNode child : children) {
            child.visit(astNodeVisitor);
        }
    }

}
