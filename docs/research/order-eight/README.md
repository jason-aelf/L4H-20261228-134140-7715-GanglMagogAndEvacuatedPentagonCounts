# Gangl 7715 的八阶核验和 Magog 延拓判据

对冻结命题，阶数八的全部十二组参数均通过去重枚举。包含此前已核验的三列参数，同时覆盖宽度四、五和六。

| l | r | 两侧各自的不同切片数 |
|---:|---:|---:|
| 1 | 7 | 1,001 |
| 1 | 8 | 101,010 |
| 1 | 9 | 1,349,803 |
| 1 | 10 | 5,098,548 |
| 1 | 11 | 8,892,520 |
| 1 | 12 | 10,413,520 |
| 2 | 8 | 48,771 |
| 2 | 9 | 944,034 |
| 2 | 10 | 4,066,309 |
| 2 | 11 | 7,468,188 |
| 3 | 9 | 282,571 |
| 3 | 10 | 1,888,068 |

程序从顶行向下枚举整数三角阵。对坐标 `(i,j)`，上一行的 `(i-1,j-1)` 给出下界，`(i-1,j)` 和列号 `j` 给出上界；边界上的缺失约束由 `1 ≤ x(i,j) ≤ j` 取代。枚举的完整八阶三角阵共有 10,850,216 个。对每个三角阵按冻结定义逐行执行反射，再分别投影。所有坐标用定长整数位段编码，用排序和比较整串键去重。冻结定义的零填充值在切片外恒定，因而只比较切片内的完整键即可精确计数。

Gangl v2 图 5 的显示行 (s) 对应 (i=s+j-1)。固定 (s) 后，冻结 Magog 切片的列范围是 (\max(1,n+s-d)\le j\le n+1-s)。例如论文第 19 页的 ((n,k,d)=(10,4,11)) 正好得到四行长度 (10,9,7,5)。

任意宽度的 Magog 一侧还有一个局部判据。只在保留坐标上检查取值区间，以及两个端点都保留的相邻交错不等式，就足以延拓到完整三角阵。保留集合沿两种不等式的上界方向闭合。把其余三角位置填成一以后，任何跨越边界的不等式均以一为下界。`MagogExtension.lean` 验证局部条件当且仅当存在与切片一致的有界 `Fin` 网格。该文件核验 Magog 延拓；八阶两侧的计数由 C++ 枚举。

```sh
clang++ -std=c++17 -O3 -Wall -Wextra -Werror verify_gangl.cpp -o verify_gangl
./verify_gangl 7
./verify_gangl 8
elan run leanprover/lean4:v4.35.0 lean --trust=0 -DwarningAsError=true MagogExtension.lean
```

原始结果见 [Gangl v2，Conjecture 6.8](https://arxiv.org/pdf/2309.15043v2#page=25)。三列的既有计算见[题仓讨论](https://github.com/lean4human/L4H-20261228-134140-7715-GanglMagogAndEvacuatedPentagonCounts/issues/2#issuecomment-8205235173)。原创说明按 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) 提供，代码遵循题仓软件许可。

[原文表格与图 5 核验](source-audit.md)另附 Lean 复现。
