package simulation;

import com.mycompany.app.ast.ProceduralTimingControlStatementASTNode;

/**
 * Will execute a process.
 */
public class EvaluationEvent extends Event {

    public ProceduralTimingControlStatementASTNode process;

    public String toString() {
        return "EvaluationEvent> Time: " + time + ", Process " + process;
    }

}
