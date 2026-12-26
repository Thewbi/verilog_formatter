package simulation;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class Region {

    //public Set<Event> eventSet = new HashSet<>();

    public List<Event> eventList = new ArrayList<Event>() {
        public boolean add(Event event) {
            super.add(event);
            Collections.sort(eventList, new EventByTimeComparator());

            // DEBUG - output event list
            //System.out.println("-------------------------------------");
            //for (Event evt : eventList) {
            //    System.out.println("evt: " + evt);
            //}
            //System.out.println("-------------------------------------");

            return true;
        }
    };

}
