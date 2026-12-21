---- MODULE Contract ----
\* sync: 43dbe80064f996b73172e34f74ea82f57f4aa9a1
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@43dbe80
\* anchor accepted: verification/model.k:5@43dbe80
\* anchor post: verification/model.k:5@43dbe80
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {7,8,10,11}
Observed == {7,8,10,11}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@43dbe80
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
