from referee_sim import *
T = h({"x": 1})
def mv(r, actor, kind, seq=None, prev=None):
    return Move("s", seq or r.seq + 1, actor, kind, T, prev or r.head)
def test_use_while_active_allowed():
    r = PythonReferee("s", T); assert r.submit(mv(r, "controller", "UseData")).accepted
def test_use_after_withdraw_blocked():
    r = PythonReferee("s", T); assert r.submit(mv(r, "subject", "Withdraw")).accepted
    d = r.submit(mv(r, "controller", "UseData")); assert not d.accepted and d.rule == "R7"
def test_controller_cannot_withdraw():
    r = PythonReferee("s", T); d = r.submit(mv(r, "controller", "Withdraw")); assert not d.accepted and d.rule == "R4"
def test_withdraw_is_terminal():
    r = PythonReferee("s", T); r.submit(mv(r, "subject", "Withdraw"))
    d = r.submit(mv(r, "subject", "Withdraw")); assert not d.accepted and d.rule == "R7"
def test_replay_rejected():
    r = PythonReferee("s", T); m = mv(r, "controller", "UseData"); assert r.submit(m).accepted
    d = r.submit(m); assert not d.accepted and d.rule == "R2"
def test_log_baseline_never_blocks_but_audit_flags():
    l = OnePartyLog("s", T)
    l.submit(Move("s", 1, "subject", "Withdraw", T, "GENESIS")); l.submit(Move("s", 2, "controller", "UseData", T, "x"))
    assert l.audit() == [1]
if __name__ == "__main__":
    for k, f in list(globals().items()):
        if k.startswith("test_"): f(); print("ok", k)
