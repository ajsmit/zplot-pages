## How sensitive is a section to its position?

In A and C we use an ensemble of five sampling positions in a single [GLORYS12V1](https://doi.org/10.48670/moi-00021) field on 8 July. Each location contributes its temperature and the values one grid interval north, south, east and west. A high sample standard deviation indicates sensitivity to the sampling position. The offsets are prescribed for the experiment.

In B and D each location stays fixed. The temperature varies across 16 dates. The standard deviation now describes temporal variability. Neither calculation estimates instrument precision.

The two sections have different colour limits. We require all five positions or all 16 dates at each location. The edge of the complete region consequently varies between sections. To use the same procedure for model disagreement, pass `zspread()` a function returning one model member on the shared grid. Inspect `coverage` alongside `sd` when members have different masks.
