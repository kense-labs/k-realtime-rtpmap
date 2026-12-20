---- MODULE Contract ----
\* sync: 4ef0f3049366dbf978797c0fb4d9997e06eb90dc
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@4ef0f30
\* anchor accepted: verification/model.k:5@4ef0f30
\* anchor post: verification/model.k:5@4ef0f30
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3,4}
Observed == {1,2,3,4}
PostOK == {1,2,3,4,5,6,7,8}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@4ef0f30
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
