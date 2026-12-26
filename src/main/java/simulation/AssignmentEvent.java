package simulation;

import com.mycompany.app.ast.ASTNode;

public class AssignmentEvent extends Event {

    public String signalName;

    public ASTNode expression;

    public String toString() {

        StringBuilder stringBuilder = new StringBuilder();
        expression.printRecursive(stringBuilder, 0);

        return "AssignmentEvent> Time: " + time + ", Signal " + signalName + " = " + stringBuilder.toString();
    }

}
