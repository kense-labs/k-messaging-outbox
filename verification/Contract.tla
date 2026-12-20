---- MODULE Contract ----
\* sync: 86bff7fe0cb6783ecc129ac4215028c7779bada5
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@86bff7f
\* anchor accepted: verification/model.k:5@86bff7f
\* anchor post: verification/model.k:5@86bff7f
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {7,8,10,11}
Observed == {7,8,10,11}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@86bff7f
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
