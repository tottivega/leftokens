| Run | Step in the 1999 text | What it says happened | Codelet that ran at that step here | |
|---|---|---|---|---|
| run1 | 1187 | bottom rule "Increase length of rightmost group by one" gets built | rule-builder | match |
| run1 | 2688 | bridge built between the whole-string groups abc and mrrjjj | bridge-builder | match |
| run2 | 1550 | an Answer-justifier codelet runs | answer-justifier | match |
| run2 | 1747 | successful justification of mrrkkk | answer-justifier | match |
| run3 | 1495 | a Progress-watcher notices the lack of Workspace activity | progress-watcher | match |
| run4 | 1882 | a Progress-watcher notices the lack of Workspace activity | progress-watcher | match |
| run4 | 2354 | second rule-codelet clamp | progress-watcher | match |
| run4 | 2892 | third clamp | progress-watcher | match |
| run5 | 2637 | clamps the same pair of rules again | answer-justifier | match |
| run5 | 4493 | notices its repetitive behaviour and gives up | jootser | match |
| run6 | 2740 | bottom rule "Swap lengths of ..." gets built | bottom-up-description-scout | **differs** |
| run6 | 2874 | clamps patterns based on these rules | top-down-description-scout | **differs** |
| run6 | 6196 | finally gives up | (run had already ended) | **differs** |
| run7 | 904 | first snag | answer-finder | match |
| run7 | 1031 | second snag | answer-finder | match |
| run7 | 2170 | answer wyz | answer-finder | match |
| run8 | 1104 | first attempt at the rule: snag | rule-scout | **differs** |
| run8 | 4280 | a Jootser notices the repeated snags | top-down-bond-scout:category | **differs** |
| run8 | 5040 | another Jootser clamps both Object-Type themes | bottom-up-bond-scout | **differs** |
| run8 | 5933 | a Jootser ends the run | bridge-evaluator | **differs** |
| fig5.8 | 733 | successful justification of hjkk | answer-justifier | match |

14 of 21 match.
