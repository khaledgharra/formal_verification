import elevator_pkg::*;

module properties #(parameter FLOORS = 5)
(
    input logic              clk,
    input logic              rst,
    input logic [FLOORS-1:0] requestFloor,
    input logic [FLOORS-1:0] currentFloor,
    input logic [FLOORS-1:0] floorLight,
    input                    Direction direction,
    input                    DoorsOp doorsOp,
    input                    EngineOp engineOp
);

// ASSUME 1: Assume elevator moves up if engineOp is UP.
property prop_1;
    @(posedge clk) (engineOp == GO) && (direction == UP) |=> (currentFloor == $past(currentFloor << 1));
endproperty
assume_1: assume property (prop_1);

// ASSUME 2: Assume elevator moves down if engineOp is DOWN.
property prop_2;
    @(posedge clk) (engineOp == GO) && (direction == DOWN) |=> (currentFloor == $past(currentFloor >> 1));
endproperty
assume_2: assume property (prop_2);

// QUESTION 1(a): Assume elevator doesn't move if engineOp is STOP.
property prop_Q1a;
    @(posedge clk) (engineOp == STOP) |=> (currentFloor == $past(currentFloor));
endproperty
assume_Q1a: assume property (prop_Q1a);

// QUESTION 1(b): Assume we start from some (specific, single) floor.


property prop_Q1b;
    @(posedge clk) $onehot(currentFloor);
endproperty
assume_Q1b: assume property (prop_Q1b);

// QUESTION 2: Check we don't hit the basement.
property prop_Q2;
    @(posedge clk) currentFloor[0] |-> !(direction == DOWN && engineOp == GO);
endproperty
assert_Q2: assert property (prop_Q2);

// QUESTION 3: Check we don't hit the roof.
property prop_Q3;
    @(posedge clk) currentFloor[FLOORS-1] |-> !(direction == UP && engineOp == GO);
endproperty
assert_Q3: assert property (prop_Q3);

// QUESTION 4: Check door safety.
property prop_Q4;
    @(posedge clk) (doorsOp == OPEN) |-> (engineOp == STOP);
endproperty
assert_Q4: assert property (prop_Q4);

// QUESTION 5: Liveness check
property prop_Q5;
    @(posedge clk) (requestFloor[0]) |=> (##[0:$] (currentFloor[0] && engineOp == STOP && doorsOp == OPEN));
endproperty
assert_Q5: assert property (prop_Q5);

// QUESTION 6: Coverage
property prop_Q6;
    @(posedge clk) floorLight[0] [*40];
endproperty
cover_Q6: cover property (prop_Q6);


// SEQUENCES FOR Q7, Q8, Q9

sequence hop_up;
    (direction == UP && engineOp == GO) [->1] 
    ##[1:$] (engineOp == STOP && doorsOp == OPEN);
endsequence

sequence hop_down;
    (direction == DOWN && engineOp == GO) [->1] 
    ##[1:$] (engineOp == STOP && doorsOp == OPEN);
endsequence

sequence full_up_run;
    ( (currentFloor[0] && doorsOp == OPEN) 
      ##1 hop_up [* FLOORS-1] 
    ) intersect (direction != DOWN [*1:$]);
endsequence

sequence full_down_run;
    ( (currentFloor[FLOORS-1] && doorsOp == OPEN) 
      ##1 hop_down [* FLOORS-1] 
    ) intersect (direction != UP [*1:$]);
endsequence


// QUESTION 7: Cover UP run
property prop_Q7;
    @(posedge clk) full_up_run;
endproperty
cover_Q7: cover property (prop_Q7);

// QUESTION 8: Cover DOWN run
property prop_Q8;
    @(posedge clk) full_down_run;
endproperty
cover_Q8: cover property (prop_Q8);

// QUESTION 9: 10 Consecutive Patrols
property prop_Q9;
    @(posedge clk) (full_up_run ##1 full_down_run) [*10];
endproperty
cover_Q9: cover property (prop_Q9);

endmodule

bind elevator properties #(.FLOORS(FLOORS)) properties_i(.*);