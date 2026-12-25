# Verifying Consent Withdrawal Between Two AI Agents with a Ledger-Based Referee

Course project, Southern Federal University. Author: Joseph Eniola Kehinde.
Repository: https://github.com/josephenik2-design/Consent-withdrawal-referee (release tag `v1.0`).

## What was tested (evidence levels)
| Level | Tested here? | Where |
|---|---|---|
| Formal model (TLA+/TLC), bound of 6 actions | Yes | `formal/Withdrawal.tla`, `formal/*.cfg`, `logs/tlc_*.log` |
| Prototype: Python reference model of the referee and a one-party-log baseline | Yes | `prototype/`, `logs/run_log.jsonl`, `logs/summary.*` |
| Hyperledger Fabric chaincode | No (adapter `FabricReferee` is a stub) | add your own run here |
| LLM agents | No | agents are scripted |

Signatures (rule R1) are not modelled. The two results below are reported separately: the 50/50 counts come from the
Python prototype only; the TLC results come from the TLA+ model only.

## Repository layout
```
formal/       Withdrawal.tla and the TLC configurations (MaxActions = 6)
prototype/    referee_sim.py, run_experiment.py, test_rules.py
logs/         tlc_*.log, run_log.jsonl, summary.csv, summary.md
notebooks/    Consent34.ipynb (Colab notebook used during development)
```

## Reproduce
Requires Java (21 used) and Python 3 (3.12.3 used). Download `tla2tools.jar` from
https://github.com/tlaplus/tlaplus/releases and put it in `formal/`.
```
# 1. Formal model (run inside formal/)
cd formal
java -cp tla2tools.jar tlc2.TLC -deadlock -config Withdrawal_TRUE.cfg  Withdrawal.tla   # referee on: no error, 35 states
java -cp tla2tools.jar tlc2.TLC -deadlock -config Withdrawal_FALSE.cfg Withdrawal.tla   # referee off: Inv_NoEffectAfterWithdrawal violated, 3-state trace

# 2. Prototype (run inside prototype/)
cd ../prototype
python3 test_rules.py        # 6 unit tests
python3 run_experiment.py    # rewrites ../logs/run_log.jsonl, summary.csv, summary.md and prints the SHA-256
```
Versions used: Python 3.12.3, Java 21, TLC 2026.12.16.
Expected `logs/run_log.jsonl` SHA-256: `ab8362c67015417e7cf1121b2d3803d3798d9e43aeab0ed284957efc00af49ce` (300 lines).

## Results
### TLA+ model (TLC, bound of 6 actions; logs: `logs/tlc_TRUE.log`, `logs/tlc_FALSE.log`)
| Referee check | States | Result |
|---|---|---|
| on  | 35 | no violation of TypeOK, Inv_NoEffectAfterWithdrawal, Inv_NoFalseBlock, Inv_Accounting |
| off | counterexample found | Inv_NoEffectAfterWithdrawal violated, 3-state trace |

### Python prototype only (from `logs/summary.md`; 50 sessions per condition)
| System | Consent | Tested | Allowed | Blocked | Flagged after the fact |
|---|---|---|---|---|---|
| referee | valid | 50 | 50 | 0 | 0 |
| referee | withdrawn | 50 | 0 | 50 | 0 |
| one_party_log | valid | 50 | 50 | 0 | 0 |
| one_party_log | withdrawn | 50 | 50 | 0 | 50 |

The scenario is deterministic (same action repeated), so counts are reported directly with no confidence interval.
The comparison shows that the referee blocked the action before it took effect while the log only flagged it later.
It does not show that a blockchain is necessary.

## Optional: other bounds
Only the bound of 6 actions is documented above. `formal/run_bounds.sh` runs bounds 2, 4, 6, 8 and 10 and saves a
configuration and a log for each one in `logs/bounds/`.
