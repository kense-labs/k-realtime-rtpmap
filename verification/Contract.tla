---- MODULE Contract ----
\* sync: 8336a2ee52e34a725d7127c14cfed75e3a5f7f20
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@8336a2e
\* anchor accepted: verification/model.k:5@8336a2e
\* anchor post: verification/model.k:5@8336a2e
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3,4}
Observed == {1,2,3,4}
PostOK == {1,2,3,4,5,6,7,8}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@8336a2e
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
