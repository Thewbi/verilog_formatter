package com.mycompany.app.ast;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import com.mycompany.app.ast.visitor.ASTNodeVisitor;

import network.NetNode;

public class ModuleDeclaractionASTNode extends ModuleBaseASTNode {

    public String name;

    public Map<String, NetNode> net;

    public List<PortASTNode> ports = new ArrayList<>();

    public List<ModuleParameterASTNode> parameters = new ArrayList<>();

    public List<ParameterAssignmentASTNode> parameterAssignments = new ArrayList<>();

    public void printRecursive(StringBuilder stringBuilder, int indent) {

        // indent and name
        for (int i = 0; i < indent; i++) {
            stringBuilder.append("  ");
        }
        stringBuilder.append("ModuleDeclaration: ").append(name).append("\n");

        // indent and ports
        if (ports.size() > 0) {
            for (int i = 0; i < indent; i++) {
                stringBuilder.append("  ");
            }
            stringBuilder.append("Ports: ").append("\n");
            for (ASTNode port : ports) {
                port.printRecursive(stringBuilder, indent + 1);
                stringBuilder.append("\n");
            }
        }

        // parameters
        if (parameters.size() > 0) {
            for (int i = 0; i < indent; i++) {
                stringBuilder.append("  ");
            }
            stringBuilder.append("Parameters: ").append("\n");
            for (ASTNode parameter : parameters) {
                parameter.printRecursive(stringBuilder, indent + 1);
                stringBuilder.append("\n");
            }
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
