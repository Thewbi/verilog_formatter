package com.mycompany.app.ast;

import com.mycompany.app.ast.visitor.ASTNodeVisitor;

/**
 *  ProceduralTimingControlStatementASTNode
 */
public class ProceduralTimingControlStatementASTNode extends ASTNode {

    public ExpressionStatementASTNode expression;

    /** This node is a initial block in a module! */
    public boolean initial;

    /** This is for execution only. This field is not parsed from the system verilog code. */
    public int instructionIndex;

    public void printRecursive(StringBuilder stringBuilder, int indent) {

        // indent and name
        for (int i = 0; i < indent; i++) {
            stringBuilder.append("  ");
        }
        stringBuilder.append(value).append("\n");

        if (expression != null) {
            // indent and expression
            for (int i = 0; i < indent + 1; i++) {
                stringBuilder.append("  ");
            }
            stringBuilder.append("expression:").append("\n");
            expression.printRecursive(stringBuilder, indent + 2);
        }

        // all children
        for (ASTNode child : children) {
            child.printRecursive(stringBuilder, indent + 1);
        }
    }

    public void visit(ASTNodeVisitor astNodeVisitor) {
        // System.out.println("visit " + this.getClass());
        astNodeVisitor.visit(this);
        for (ASTNode child : children) {
            child.visit(astNodeVisitor);
        }
    }
}
