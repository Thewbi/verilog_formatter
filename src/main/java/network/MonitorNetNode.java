package network;

import java.text.MessageFormat;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.concurrent.atomic.AtomicLong;

import simulation.Event;

/**
 * <pre>
 * Standard Format Specifiers
 *
 * Specifier	Description
 * ----------------------------------------------------------------------------------------
 * %b / %B	    Binary format
 * %d / %D	    Decimal format (signed if the variable is signed)
 * %h / %H	    Hexadecimal format
 * %o / %O	    Octal format
 * %c / %C	    Single ASCII character (uses the lowest 8 bits)
 * %s / %S	    String (prints 8 bits per ASCII character)
 * %t / %T	    Simulation time format (formatted according to $timeformat)
 * %m / %M	    Hierarchical name of the current scope (requires no corresponding argument)
 * %v / %V	    Net signal strength (e.g., St0, Pu1, HiZ)
 * %e / %E	    Real number in exponential (scientific) notation
 * %f / %F	    Real number in decimal format
 * %g / %G	    Real number in either decimal or exponential format (whichever is shorter)
 * %%	        Literal percent sign (%) (requires no corresponding argument)
 * </pre>
 *
 * MonitorNetNode
 */
public class MonitorNetNode extends NetNode {

    // https://stackoverflow.com/questions/28208592/is-this-code-thread-safe-for-unique-id-in-java
    private static AtomicLong counter = new AtomicLong(0);

    public long id;

    // public String formatString;

    public Map<String, NetNode> net;

    // public List<String> signalList = new ArrayList<>();

    public List<String> parameterList = new ArrayList<>();

    /**
     * ctor
     */
    public MonitorNetNode() {
        id = counter.incrementAndGet();
    }

    public List<Event> upStreamChanged(int currentTime,
        String upstreamSignalName, String upstreamSignalValue) {

        StringBuilder stringBuilder = new StringBuilder();

        // String formatString = "";
        StringBuilder formatString = null;

        // char[] formatChars = { 'b', 'd', 'h', 'o', 'c', 's', 't', 'm', 'v', 'e', 'f', 'g',
        //     'B', 'D', 'H', 'O', 'C', 'S', 'T', 'M', 'V', 'E', 'F', 'G'
        // };

        String formatChars = "bdhocstmvefgBDHOCSTMVEFG";

        int parameterIndex = 0;
        for (String currentParameter : parameterList) {

            if (currentParameter.equalsIgnoreCase("$time")) {

                stringBuilder.append(currentTime);
                parameterIndex++;

            } else if (currentParameter.startsWith("\"")) {

                if (
                    currentParameter.contains("%b") || currentParameter.contains("%B") ||
                    currentParameter.contains("%d") || currentParameter.contains("%D") ||
                    currentParameter.contains("%h") || currentParameter.contains("%H") ||
                    currentParameter.contains("%o") || currentParameter.contains("%O") ||
                    currentParameter.contains("%c") || currentParameter.contains("%C") ||
                    currentParameter.contains("%s") || currentParameter.contains("%S") ||
                    currentParameter.contains("%t") || currentParameter.contains("%T") ||
                    currentParameter.contains("%m") || currentParameter.contains("%M") ||
                    currentParameter.contains("%v") || currentParameter.contains("%V") ||
                    currentParameter.contains("%e") || currentParameter.contains("%E") ||
                    currentParameter.contains("%f") || currentParameter.contains("%F") ||
                    currentParameter.contains("%g") || currentParameter.contains("%G")
                )
                {
                    formatString = new StringBuilder(currentParameter.substring(1, currentParameter.length()-1));
                    parameterIndex++;
                }
                else {
                    stringBuilder.append(currentTime);
                    parameterIndex++;
                }

            } else {

                // check if a format string has been detected as an earlier parameter.
                if (formatString != null) {

                    int idx = 0;
                    char formatChar = ' ';

                    // try to insert the current parameter into the format string
                    boolean firstIndexFound = false;
                    while (!firstIndexFound) {

                        idx = formatString.indexOf("%");
                        formatChar = formatString.charAt(idx + 1);

                        firstIndexFound = formatChars.indexOf(formatChar) != -1;
                    }

                    if (!firstIndexFound) {

                        stringBuilder.append(formatString.toString());
                        formatString = null;

                        stringBuilder.append(currentParameter);
                        parameterIndex++;

                    } else {

                        String valueToInsert = net.get(currentParameter).getValue();

                        if (formatChar == 'b' || formatChar == 'B') {
                            formatString.replace(idx, idx+2, valueToInsert);
                        } else {
                            throw new RuntimeException();
                        }

                        parameterIndex++;

                    }

                } else {
                    stringBuilder.append(currentParameter);
                }

                parameterIndex++;
            }
        }

        if (formatString != null) {
            stringBuilder.append(formatString.toString());
            formatString = null;
        }

        System.out.println(stringBuilder.toString());

        //System.out.println(formatString);

        //String.format(formatString, name, invoiceNumber, dueDate);
        //String.format(formatString, signalList);

        //String[] values = {
        //    "John Doe", "invoice #123", "2009-06-30"
        //    };

        //String[] values = signalList.toArray(new String[0]);

        //List<String> values = List.of("true", "false", "true", "false", "true", "false", "true");
        //// Object[] booleans = values.stream()
        //    // .map(Boolean::parseBoolean) // Converts "false" -> false, "true" -> true
        //    // .toArray();
//
        //Object[] booleans = { 0, 0, 0, 0, 1, 1, 1 };
//
        //String formattedString = String.format(formatString, booleans);
//
        ////String formattedString = MessageFormat.format(formatString, values);
//
        ////System.out.println("MONITOR> time: " + currentTime + ", SignalName: " + upstreamSignalName + ", SignalValue: " + upstreamSignalValue);
//
        //System.out.println("formattedString: " + formattedString);

        return new ArrayList<Event>();
    }

}

//  0 a=0,b=0,sel=0,n_sel=1 f1=x f2=x f=x
//  2 a=0,b=0,sel=0,n_sel=1 f1=0 f2=0 f=x
//  4 a=0,b=0,sel=0,n_sel=1 f1=0 f2=0 f=0
// 12 a=1,b=0,sel=0,n_sel=1 f1=0 f2=0 f=0
// 14 a=1,b=0,sel=0,n_sel=1 f1=1 f2=0 f=0
// 16 a=1,b=0,sel=0,n_sel=1 f1=1 f2=0 f=1
