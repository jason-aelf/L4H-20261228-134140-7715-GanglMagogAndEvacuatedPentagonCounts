# Source audit for Gangl Conjecture 6.8

The baseline is `37b2e1201120dbd186c149a71d6e02677dfd4da1` and the exact frozen Lean file has SHA-256 `dcbfdd34c16e4f9dd21c5a2222530697de48e3b3bbe993b55d7eb0d22b352733`. Gangl v2, Definition 2.6 and §4, count from the top right of the displayed Magog trapezoid. The entry at position i,j of the frozen centered Gelfand–Tsetlin triangle appears as a_{i,s}, where s=i+1−j is the displayed row and j is its position within the row. Thus the diagonal condition is n+s≤j+d. Figure 5 on p.18 numbers the original triangle columns explicitly. For n=10, l=1, r=12 it marks column 12, so the retained entries have column number at most 11. The literal transcription of the figure checked in the companion Lean file yields all four rows on p.19, with lengths 10, 9, 7 and 5. [Frozen Lean file](https://github.com/lean4human/L4H-20261228-134140-7715-GanglMagogAndEvacuatedPentagonCounts/blob/37b2e1201120dbd186c149a71d6e02677dfd4da1/lean/targets/proposition/Target.lean) · [Gangl v2, Figure 5](https://arxiv.org/pdf/2309.15043v2#page=18)

Biane and Cheballah, §2.3, give the frozen simultaneous row reflection including the convention for missing neighbors. The operators in their product act rightmost first, giving the descending outer schedule and ascending inner schedule used by the frozen file. Their Definition 5.1 defines a GOGAm triangle by its Schützenberger image being Magog. Since the operator is involutive, taking the images of all full Magog triangles gives precisely the full GOGAm triangles. Gangl v2, Definition 6.5 and p.24, retain the first k columns and remove the upper left corner of side l+1. In the centered Gelfand–Tsetlin indexing the upper rows have the larger i, so the removed corner consists of i−j≥n−l−1. [Biane–Cheballah, §§2–6](https://arxiv.org/pdf/1401.6516v1) · [Gangl v2, Definition 6.5 and Conjecture 6.8](https://arxiv.org/pdf/2309.15043v2#page=23)

Gangl v2 Tables 1–4 show ASP counts through order seven. By Theorem 2.8, summing over all statistic values gives the Magog count. I compared the 21 admitted table entries at orders four through seven against the finite replay and checked the printed factorizations. The paper tables do not include order eight. [Gangl v2, Tables 1–4](https://arxiv.org/pdf/2309.15043v2#page=25)

The Codex paper-audit agent compared the 21 source entries and formalized the coordinate and representative finite checks. The coordinating agent independently recompiled the companion file. The axioms report is empty for `figure5_matches_printed_example` and `first_width_two`. The separate evaluator prints `(429, 345, 345)` at `(n,l,r)=(5,1,6)`, with the full triangle count first.

```sh
elan run leanprover/lean4:v4.35.0 lean --trust=0 -DwarningAsError=true GanglFiniteReplay.lean
```

The order-eight enumeration remains a C++ computation. The six width-four through width-six pairs extend the finite coverage in the topic discussion. The three width-three pairs reproduce the previously reported values. [Earlier width-three replay](https://github.com/lean4human/L4H-20261228-134140-7715-GanglMagogAndEvacuatedPentagonCounts/issues/2#issuecomment-8205235173)

Original explanations are offered under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Code follows the repository license.
