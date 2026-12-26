module muxSim;

    logic a, b, sel, n_sel, f1, f2, f;

    and #2 g1(f1, a, n_sel);
    and #2 g2(f2, b, sel);
    or #2 g3(f, f1, f2);
    not g4(n_sel, sel);

    initial begin
        $monitor($time, " a=%b,b=%b,sel=%b,n_sel=%b f1=%b f2=%b f=%b", a, b, sel, n_sel, f1, f2, f);
        a = 0;
        b = 0;
        sel = 0;
        #12 a = 1;
        #6 $finish;
    end

endmodule: muxSim

// 0 a=0,b=0,sel=0,n_sel=1 f1=x f2=x f=x
// 2 a=0,b=0,sel=0,n_sel=1 f1=0 f2=0 f=x
// 4 a=0,b=0,sel=0,n_sel=1 f1=0 f2=0 f=0
// 12 a=1,b=0,sel=0,n_sel=1 f1=0 f2=0 f=0
// 14 a=1,b=0,sel=0,n_sel=1 f1=1 f2=0 f=0
// 16 a=1,b=0,sel=0,n_sel=1 f1=1 f2=0 f=1

// Open: https://www.edaplayground.com/
// Log in so you can execute
// On the very left, select icarus verilog as a simulator
// paste the module above into the right window (not into the testbench window)
// click run

// Step 1
// Set t=0
// Set all input signals (a, b, sel, n_sel, f1, f2, f) to value x (= undefined)
// Schedule the initial block for executing at t=0
// Start the simulation
//
// Step 2
// Take the first item from the list.
// Take the initial block from the list and execute it
// The initial block executes the statement: $monitor($time, " a=%b,b=%b,sel=%b,n_sel=%b f1=%b f2=%b f=%b", a, b, sel, n_sel, f1, f2, f);
// $monitor() registers a handler. If any of the signals in the parameter list are modified, the handler executes a printf of the format string
// The initial block executes the statements: a = 0; b = 0; sel = 0;
//     - this will trigger $monitor() because at least one signal in the signal-list has changed their value
//     - go through the list of modified signals. For each signal check the list of connected gates downstream
//       The gates connected to the changed signal are evaluated.
//       If a gate changes its value then this gate will add it's own delay to the current time t
//       and insert a signal change for it's outpu signals into the list at t+delay.
//       NOTE: the not-gate has a delay of 0 and it will immediately insert itself at the top of the
//       list!
// The initial block re-schedules itself a t=current+12=0+12=0. The initial block will remember the
// statement from which it continues once it is executed next time.
// No more actions are required for step 2.
//
// Update time: To update the time, look at the first item in the list.
// The timestamp of that first item will become the new time.
// It is valid that time will keep it's old value. This happens if a gate has
// a delay of 0. Such a gate will insert itself at the top of the list and immediate
// change it's value during that time.
//
// Step 3
// Execute the not-gate. the n_sel signal changes it's value and triggers $monitor().
//