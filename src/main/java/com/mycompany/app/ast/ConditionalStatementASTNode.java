package com.mycompany.app.ast;

import com.mycompany.app.ast.visitor.ASTNodeVisitor;

/**
 * Currently the ConditionalStatementASTNode is used for if statements.
 * All children of this node need to be connected via else branches!
 * They are not independent from each other, but every child is a sub branch
 * of a single, large if statement. The last statement is the else branch and
 * does not have to be of type IfStatementASTNode. It can be a general AST node.
 */
public class ConditionalStatementASTNode extends ASTNode {

    public boolean elseState;

    public void printRecursive(final StringBuilder stringBuilder, final int indent) {
        printRecursive(stringBuilder, indent, true);
    }

    public void printRecursive(StringBuilder stringBuilder, int indent, final boolean addLineBreak) {

        // indent and name
        for (int i = 0; i < indent; i++) {
            stringBuilder.append("  ");
        }
        stringBuilder.append(value).append("\n");

        // children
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
