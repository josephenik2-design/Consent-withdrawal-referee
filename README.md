# Verifying Consent Withdrawal Between Two AI Agents with a Ledger-Based Referee

Course project, Southern Federal University. Author: Joseph Eniola Kehinde.

## What was tested (evidence levels)
| Level | Tested here? | Where |
|---|---|---|
| Formal model (TLA+/TLC) | Yes | `formal/Withdrawal.tla`, `logs/tlc_*.log` |
| Prototype: Python reference model of the referee and a one-party-log baseline | Yes | `prototype/`, `logs/run_log.jsonl`, `logs/summary.*` |
| Hyperledger Fabric chaincode | No (adapter `FabricReferee` is a stub) | add your own run here |
| LLM agents | No | agents are scripted |

Signatures (rule R1) are not modelled. The experiment is deterministic: the same action is attempted in 50 sessions
with consent valid (V) and 50 sessions after withdrawal (W); only the withdrawal differs.

## Reproduce
```
# formal model (needs Java; download tla2tools.jar from https://github.com/tlaplus/tlaplus/releases)
cd formal
java -cp tla2tools.jar tlc2.TLC -deadlock -config Withdrawal_TRUE.cfg  Withdrawal.tla   # referee on: no error
java -cp tla2tools.jar tlc2.TLC -deadlock -config Withdrawal_FALSE.cfg Withdrawal.tla   # referee off: counterexample
# prototype
cd ../prototype
python3 test_rules.py        # 6 unit tests
python3 run_experiment.py    # writes ../logs/run_log.jsonl, summary.csv, summary.md
```
Versions used: Python 3.12.3, Java 21, TLC 2026.12.16. `run_log.jsonl` SHA-256:
`ab8362c67015417e7cf1121b2d3803d3798d9e43aeab0ed284957efc00af49ce`.

## Results (from logs/summary.md)
| System | Consent | Tested | Allowed | Blocked | Flagged after the fact |
|---|---|---|---|---|---|
| referee | valid | 50 | 50 | 0 | 0 |
| referee | withdrawn | 50 | 0 | 50 | 0 |
| one_party_log | valid | 50 | 50 | 0 | 0 |
| one_party_log | withdrawn | 50 | 50 | 0 | 50 |
