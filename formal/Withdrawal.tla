---------------------------- MODULE Withdrawal ----------------------------
\* Consent withdrawal between two agents over ONE request.
\* Agent A (Data Controller) tries actions; Agent B's side may withdraw consent.
\* RefereeOn = TRUE : the referee rejects an action unless consent is Active (R3, R7).
\* RefereeOn = FALSE: no pre-action check (control model used to show the invariant can fail).
EXTENDS Naturals

CONSTANTS MaxActions, RefereeOn

VARIABLES consent,        \* "Active" or "Withdrawn"
          attempted,      \* number of action attempts so far
          effectsValid,   \* actions that took effect while consent was Active
          effectsAfter,   \* actions that took effect after withdrawal (must stay 0)
          blockedValid,   \* valid-time actions wrongly rejected (false blocks)
          blockedAfter    \* post-withdrawal actions rejected

vars == <<consent, attempted, effectsValid, effectsAfter, blockedValid, blockedAfter>>

Init == /\ consent = "Active"
        /\ attempted = 0
        /\ effectsValid = 0
        /\ effectsAfter = 0
        /\ blockedValid = 0
        /\ blockedAfter = 0

\* Only the Data Subject side may withdraw (R4); Withdrawn is terminal (R7).
Withdraw == /\ consent = "Active"
            /\ consent' = "Withdrawn"
            /\ UNCHANGED <<attempted, effectsValid, effectsAfter, blockedValid, blockedAfter>>

\* The controller agent attempts the same action at any time.
Attempt == /\ attempted < MaxActions
           /\ attempted' = attempted + 1
           /\ UNCHANGED consent
           /\ IF consent = "Active"
                THEN /\ effectsValid' = effectsValid + 1
                     /\ UNCHANGED <<effectsAfter, blockedValid, blockedAfter>>
                ELSE IF RefereeOn
                       THEN /\ blockedAfter' = blockedAfter + 1
                            /\ UNCHANGED <<effectsValid, effectsAfter, blockedValid>>
                       ELSE /\ effectsAfter' = effectsAfter + 1
                            /\ UNCHANGED <<effectsValid, blockedValid, blockedAfter>>

Next == Withdraw \/ Attempt
Spec == Init /\ [][Next]_vars

TypeOK == /\ consent \in {"Active", "Withdrawn"}
          /\ attempted \in 0..MaxActions

\* Safety: no action ever takes effect after withdrawal.
Inv_NoEffectAfterWithdrawal == effectsAfter = 0

\* No false blocks: a valid-time action is never rejected.
Inv_NoFalseBlock == blockedValid = 0

\* Accounting: every attempt is either an effect or a block.
Inv_Accounting == attempted = effectsValid + effectsAfter + blockedValid + blockedAfter

\* Reachability witnesses (expected to be VIOLATED, which proves the state is reachable):
Witness_ValidActionHappens == effectsValid = 0
Witness_BlockHappens       == blockedAfter = 0
=============================================================================
