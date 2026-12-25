package com.mycompany.app.ast;

import java.util.ArrayList;
import java.util.List;

import com.mycompany.app.ast.visitor.ASTNodeVisitor;

public class GateInstantiationASTNode extends ASTNode {

    public GateType gateType;

    /** delay in time units */
    public int delay;

    public String name;

    public int inputCount;

    public ExpressionStatementASTNode outputPort;

    public List<ExpressionStatementASTNode> inputPorts = new ArrayList<>();

    public void printRecursive(StringBuilder stringBuilder, int indent) {
        printRecursive(stringBuilder, indent, true);
    }

    public void printRecursive(StringBuilder stringBuilder, int indent, boolean addInLinebreak) {
        stringBuilder.append("  ");
        stringBuilder.append("  GateInstantiation Type: ");
        stringBuilder.append(GateType.toString(gateType));
        stringBuilder.append("\n      Delay in Timeunits: ");
        stringBuilder.append(delay);
        stringBuilder.append("\n      Name: ");
        stringBuilder.append(name);

        stringBuilder.append("\n      Output: ");
        outputPort.printRecursive(stringBuilder, 0, false);

        for (ExpressionStatementASTNode expr : inputPorts) {
            stringBuilder.append("      Input: ");
            expr.printRecursive(stringBuilder, 0, false);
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
