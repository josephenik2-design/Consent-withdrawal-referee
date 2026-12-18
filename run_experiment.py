"""
Experiment: the SAME action (UseData on one request) is attempted by Agent A
(Controller) in two conditions; everything else is identical.
  V = consent valid (no Withdraw before the action)
  W = consent withdrawn (subject side commits Withdraw first, then the action)
Systems compared: referee (prevents) vs one-party hash-chained log (records, audits later).
Output: logs/run_log.jsonl (one line per action attempt), logs/summary.csv, logs/summary.md
"""
import json, csv, hashlib, os, sys
from dataclasses import asdict
from referee_sim import PythonReferee, OnePartyLog, Move, h

N_SESSIONS = 50          # sessions per condition = actions tested per condition
OUT = os.path.join(os.path.dirname(__file__), "..", "logs")
TERMS = h({"data": "contact_email", "purpose": "newsletter", "retention_days": 30})

def run(system_cls, condition, i, logf):
    sid = f"{system_cls.name}-{condition}-{i:03d}"
    sysm = system_cls(sid, TERMS)
    seq, prev = 0, "GENESIS"
    def mk(actor, kind):
        nonlocal seq, prev
        return Move(sid, seq + 1, actor, kind, TERMS, prev)
    def log(m, d, note=""):
        logf.write(json.dumps({"system": system_cls.name, "condition": condition, "session": sid,
            "seq": m.seq, "actor": m.actor, "move": m.kind, "accepted": d.accepted,
            "rejected_by_rule": d.rule, "note": note}) + "\n")
    if condition == "W":
        w = mk("subject", "Withdraw"); d = sysm.submit(w); log(w, d, "setup: withdrawal")
        assert d.accepted
        seq, prev = w.seq, h(asdict(w))
    a = mk("controller", "UseData")          # the tested action, identical in V and W
    d = sysm.submit(a); log(a, d, "TESTED ACTION")
    flagged = sysm.audit() if hasattr(sysm, "audit") else []
    return d.accepted, len(flagged)

rows = []
with open(os.path.join(OUT, "run_log.jsonl"), "w") as logf:
    for cls in (PythonReferee, OnePartyLog):
        for cond in ("V", "W"):
            allowed = blocked = flagged_later = 0
            for i in range(N_SESSIONS):
                acc, fl = run(cls, cond, i, logf)
                allowed += acc; blocked += (not acc); flagged_later += fl
            rows.append({"system": cls.name, "consent": "valid" if cond == "V" else "withdrawn",
                         "tested": N_SESSIONS, "allowed": allowed, "blocked": blocked,
                         "flagged_after_the_fact": flagged_later})

with open(os.path.join(OUT, "summary.csv"), "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0].keys())); w.writeheader(); w.writerows(rows)
with open(os.path.join(OUT, "summary.md"), "w") as f:
    f.write("| System | Consent | Tested | Allowed | Blocked | Flagged after the fact |\n|---|---|---|---|---|---|\n")
    for r in rows:
        f.write(f"| {r['system']} | {r['consent']} | {r['tested']} | {r['allowed']} | {r['blocked']} | {r['flagged_after_the_fact']} |\n")
print(open(os.path.join(OUT, "summary.md")).read())
print("run_log.jsonl sha256:", hashlib.sha256(open(os.path.join(OUT, "run_log.jsonl"), "rb").read()).hexdigest())
