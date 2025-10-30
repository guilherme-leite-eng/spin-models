// -------------------------------
// Traffic Light System - Elite Example
// Promela model for SPIN/iSpin
// States: RED -> GREEN -> YELLOW -> RED
// -------------------------------
// Define traffic light states
mtype = {RED, GREEN, YELLOW};
// Global variable storing current state
mtype state = RED;  
// Traffic Light Process
active proctype TrafficLight() {
    do
    :: state == RED -> 
        printf("Traffic Light: RED\n");
        state = GREEN
    :: state == GREEN -> 
        printf("Traffic Light: GREEN\n");
        state = YELLOW
    :: state == YELLOW ->
        printf("Traffic Light: YELLOW\n");
        state = RED
    od
}
// Safety Property: RED and GREEN cannot be active at the same time
never {
    /* This is a safety check: it should never trigger */
    do
    :: (state == RED && state == GREEN) -> assert(0)
    od
}
// Liveness Property: GREEN eventually follows RED
ltl eventually_green_after_red {
    [](state == RED -> <> (state == GREEN))
}
// Optional: Simulation helper process to monitor transitions
active proctype Monitor() {
    mtype old_state;
    do
        old_state = state;
        if
        :: old_state != state ->
            printf("State changed from %e to %e\n", old_state, state)
        :: else -> skip
        fi;
        /* Small delay for readability in simulation */
        atomic { skip }
    od
}
