"""
Reference implementation of the consent-withdrawal referee rules (R2, R3, R4, R7)
and a one-party hash-chained log baseline.

EVIDENCE LEVEL: this is a deterministic Python reference model of the rules in
formal/Withdrawal.tla. It is NOT Hyperledger Fabric and does NOT use LLM agents.
Signatures (R1) are not modelled; actor identity is taken from the move envelope.
To test the Fabric chaincode with the same harness, implement FabricReferee below.
"""
import hashlib, json
from dataclasses import dataclass, asdict

ACTIVE, WITHDRAWN = "Active", "Withdrawn"

def h(obj) -> str:
    return hashlib.sha256(json.dumps(obj, sort_keys=True).encode()).hexdigest()

@dataclass
class Move:
    session: str
    seq: int
    actor: str        # "controller" (Agent A) or "subject" (Agent B side)
    kind: str         # "Withdraw" or "UseData"
    terms_hash: str   # hash of the single request's agreed terms
    prev_hash: str

@dataclass
class Decision:
    accepted: bool
    rule: str = ""    # rule that rejected the move, if any

class PythonReferee:
    """Checks a move BEFORE it is committed; a rejected move leaves no state change."""
    name = "referee"
    def __init__(self, session, terms_hash):
        self.session, self.terms_hash = session, terms_hash
        self.state, self.seq, self.head = ACTIVE, 0, "GENESIS"
    def submit(self, m: Move) -> Decision:
        if m.seq != self.seq + 1 or m.prev_hash != self.head:
            return Decision(False, "R2")                    # sequence / chain
        if m.terms_hash != self.terms_hash:
            return Decision(False, "R3")                    # not about this request
        if m.kind == "Withdraw":
            if m.actor != "subject":
                return Decision(False, "R4")                # only the subject side withdraws
            if self.state == WITHDRAWN:
                return Decision(False, "R7")                # terminal
            self.state = WITHDRAWN
        elif m.kind == "UseData":
            if self.state != ACTIVE:
                return Decision(False, "R7")                # no action after Withdrawn
        else:
            return Decision(False, "R3")
        self.seq += 1
        self.head = h(asdict(m))
        return Decision(True)

class OnePartyLog:
    """Baseline: a hash-chained log kept by one party. It records every submitted move
    and cannot reject it. An audit after the session can flag violations."""
    name = "one_party_log"
    def __init__(self, session, terms_hash):
        self.entries, self.head = [], "GENESIS"
    def submit(self, m: Move) -> Decision:
        self.head = h({"prev": self.head, "move": asdict(m)})
        self.entries.append(asdict(m))
        return Decision(True)                               # always appended, never prevented
    def audit(self):
        """Replay the log; return indices of UseData entries made after a Withdraw."""
        state, flagged = ACTIVE, []
        for i, e in enumerate(self.entries):
            if e["kind"] == "Withdraw" and e["actor"] == "subject":
                state = WITHDRAWN
            elif e["kind"] == "UseData" and state == WITHDRAWN:
                flagged.append(i)
        return flagged

class FabricReferee:
    """Placeholder. Wire this to the Fabric chaincode (SubmitMove) to run the same
    experiment on the prototype. Must implement submit(Move) -> Decision."""
    name = "fabric_referee"
    def __init__(self, *a, **k): raise NotImplementedError("connect to the Fabric network")
