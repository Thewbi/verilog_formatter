package simulation;

import java.util.Comparator;

/**
 * EventByTimeComparator
 */
public class EventByTimeComparator implements Comparator<Event> {

    @Override
    public int compare(Event lhs, Event rhs) {
        // return rhs.time - lhs.time;
        return lhs.time - rhs.time;
    }

}
