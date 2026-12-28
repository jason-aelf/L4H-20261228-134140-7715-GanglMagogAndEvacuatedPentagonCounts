# Gangl’s conjecture on the counts of Magog and GOGAm pentagons

## Original statement

For integers $n,l,r$ with $1\le l\le n-2<r\le 2n-3$, $l+r<2n-2$ and $r-l>n-3$, put $k=r+2-n$ and $d=r-l$. Do the distinct Magog pentagons with parameters $(n,k,d)$ and the distinct GOGAm pentagons with parameters $(0,n,k,l+1)$ in Gangl’s notation always have equal counts?

## Source or original work

Moritz Gangl posed this comparison in Section six. The first arXiv edition numbers it Conjecture 6.6. In the revised edition it is Conjecture 6.8. The earlier question about Gog and Magog carries number 6.6 in the revised edition.

## Definitions and assumptions

Start with all triangles of positive integers $X_{ij}$ for $1\le j\le i\le n$ with $X_{ij}\le j$ and $X_{i+1,j}\le X_{ij}\le X_{i+1,j+1}$ when $i<n$. The row of length $n$ is at the top. Count each distinct restriction once, regardless of how many full triangles produce it.

For Magog keep cells with $i-j+1\le k$ and $n+i+1-2j\le d$. These are the first $k$ rows and first $d$ northwest to southeast diagonals in Gangl’s Magog array, where the cell has row $i-j+1$ and column $j$.

For GOGAm first apply Schützenberger evacuation to the full triangle. For $t=n-1,n-2,\ldots,1$ in this order, update the rows of lengths $s=1,\ldots,t$ in increasing order. In each such row replace all entries simultaneously by
$$\max(X_{s+1,j},X_{s-1,j-1})+\min(X_{s+1,j+1},X_{s-1,j})-X_{s,j}.$$
Omit missing neighbors. Keep only cells with $j\le k$ and $i-j<n-l-1$ in the resulting triangle. The left corner removed has side $l+1$.

[Portal preparation and Lean input](lean/preparation/portal-publication/README.md)

## Original paper

Section six, Conjecture 6.8 on Magog and GOGAm pentagons

https://arxiv.org/pdf/2309.15043v2

Paper 6b3257db05bc58848664f625 / 3 / comparison

SHA-256: a9fb2f48bae6146c34826e1121b5ccbe0121777b330d0a65aff8973f38b084a6

Section 6, page 25, Conjecture 6.8 on Magog and GOGAm pentagons

Let $n\in\mathbb{N}$ and $1\le l\le n-2<r\le 2n-3$ such that $l+r<2n-2$ and $r-l>n-3$. The number of $(n,r+2-n,r-l)$-Magog pentagons is the same as the number of $(0,n,r+2-n,l+1)$-GOGAm pentagons.
