package simulation;

import com.mycompany.app.ast.ProceduralTimingControlStatementASTNode;

public class ResumeEvent extends Event {

    public ProceduralTimingControlStatementASTNode process;

    public String toString() {
        return "ResumeEvent> Time: " + time + ", Process " + process;
    }

}
