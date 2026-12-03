package com.mycompany.app.ast;

import java.util.ArrayList;
import java.util.List;

public class GateInstantiationASTNode extends ASTNode {

    public GateType gateType;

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

        stringBuilder.append("\n    Output: ");
        outputPort.printRecursive(stringBuilder, indent+1, false);

        for (ExpressionStatementASTNode expr : inputPorts) {
            stringBuilder.append("    Input: ");
            expr.printRecursive(stringBuilder, indent+1, false);
        }
    }

}
