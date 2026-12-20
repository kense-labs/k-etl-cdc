---- MODULE Contract ----
\* sync: 58a5d3ade7a1c3aaf529241ec14463a6ed4c6221
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@58a5d3a
\* anchor accepted: verification/model.k:5@58a5d3a
\* anchor post: verification/model.k:5@58a5d3a
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,3,4,6,7,8,10,11,12,14,15,16}
Observed == {2,3,4,6,7,8,10,11,12,14,15,16}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@58a5d3a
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
