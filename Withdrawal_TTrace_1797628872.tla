---- MODULE Withdrawal_TTrace_1797628872 ----
EXTENDS Sequences, TLCExt, Withdrawal, Toolbox, Naturals, TLC

_expression ==
    LET Withdrawal_TEExpression == INSTANCE Withdrawal_TEExpression
    IN Withdrawal_TEExpression!expression
----

_trace ==
    LET Withdrawal_TETrace == INSTANCE Withdrawal_TETrace
    IN Withdrawal_TETrace!trace
----

_inv ==
    ~(
        TLCGet("level") = Len(_TETrace)
        /\
        blockedAfter = (0)
        /\
        effectsAfter = (1)
        /\
        attempted = (1)
        /\
        effectsValid = (0)
        /\
        consent = ("Withdrawn")
        /\
        blockedValid = (0)
    )
----

_init ==
    /\ effectsAfter = _TETrace[1].effectsAfter
    /\ blockedAfter = _TETrace[1].blockedAfter
    /\ attempted = _TETrace[1].attempted
    /\ effectsValid = _TETrace[1].effectsValid
    /\ consent = _TETrace[1].consent
    /\ blockedValid = _TETrace[1].blockedValid
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ effectsAfter  = _TETrace[i].effectsAfter
        /\ effectsAfter' = _TETrace[j].effectsAfter
        /\ blockedAfter  = _TETrace[i].blockedAfter
        /\ blockedAfter' = _TETrace[j].blockedAfter
        /\ attempted  = _TETrace[i].attempted
        /\ attempted' = _TETrace[j].attempted
        /\ effectsValid  = _TETrace[i].effectsValid
        /\ effectsValid' = _TETrace[j].effectsValid
        /\ consent  = _TETrace[i].consent
        /\ consent' = _TETrace[j].consent
        /\ blockedValid  = _TETrace[i].blockedValid
        /\ blockedValid' = _TETrace[j].blockedValid

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("Withdrawal_TTrace_1797628872.json", _TETrace)

=============================================================================

 Note that you can extract this module `Withdrawal_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `Withdrawal_TEExpression.tla` file takes precedence 
  over the module `Withdrawal_TEExpression` below).

---- MODULE Withdrawal_TEExpression ----
EXTENDS Sequences, TLCExt, Withdrawal, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `Withdrawal` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        effectsAfter |-> effectsAfter
        ,blockedAfter |-> blockedAfter
        ,attempted |-> attempted
        ,effectsValid |-> effectsValid
        ,consent |-> consent
        ,blockedValid |-> blockedValid
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_effectsAfterUnchanged |-> effectsAfter = effectsAfter'
        
        \* Format the `effectsAfter` variable as Json value.
        \* ,_effectsAfterJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(effectsAfter)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_effectsAfterModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].effectsAfter # _TETrace[s-1].effectsAfter
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE Withdrawal_TETrace ----
\*EXTENDS IOUtils, Withdrawal, TLC
\*
\*trace == IODeserialize("Withdrawal_TTrace_1797628872.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE Withdrawal_TETrace ----
EXTENDS Withdrawal, TLC

trace == 
    <<
    ([blockedAfter |-> 0,effectsAfter |-> 0,attempted |-> 0,effectsValid |-> 0,consent |-> "Active",blockedValid |-> 0]),
    ([blockedAfter |-> 0,effectsAfter |-> 0,attempted |-> 0,effectsValid |-> 0,consent |-> "Withdrawn",blockedValid |-> 0]),
    ([blockedAfter |-> 0,effectsAfter |-> 1,attempted |-> 1,effectsValid |-> 0,consent |-> "Withdrawn",blockedValid |-> 0])
    >>
----


=============================================================================

---- CONFIG Withdrawal_TTrace_1797628872 ----
CONSTANTS
    MaxActions = 6
    RefereeOn = FALSE

INVARIANT
    _inv

CHECK_DEADLOCK
    \* CHECK_DEADLOCK off because of PROPERTY or INVARIANT above.
    FALSE

INIT
    _init

NEXT
    _next

CONSTANT
    _TETrace <- _trace

ALIAS
    _expression
=============================================================================
\* Generated on Fri Dec 18 21:21:13 UTC 2026