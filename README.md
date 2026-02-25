# Alanine dipeptide in water (ff19SB) with SITS (SPONGE)

This folder demonstrates a full simulation-and-analysis workflow for alanine dipeptide in water using the ff19SB force field and the SITS in SPONGE. It includes inputs, a Slurm run script, outputs, and notebooks for analysis.

## Folder layout

- `ALA_*.txt`: topology, coordinates, and force-field parameter files.
- `mdin_SITS_min.txt`, `mdin_SITS_ob.txt`, `mdin_SITS_it.txt`, `mdin_SITS_prod.txt`: input files for the SITS stages.
- `mdin_bf.txt`: baseline production (no SITS).
- `SITS.sh`: Slurm batch script that runs each stage.
- `output/SITS/`: default output location for trajectories, restarts, mdout, mdinfo.
- `analysis_ob.ipynb`: helper notebook to select `it` and `prod` parameters.
- `Postprocessing.ipynb`: analysis notebook for results.
- `bf_ref/`: baseline reference trajectory via 250 ns brute-force MD (no SITS).
	- Trajectories are hosted on ModelScope: https://modelscope.cn/datasets/youmans/ala2_ff19SB_250ns

## Prerequisites

- A working SPONGE build and the `SPONGE` executable available in `PATH`.
- GPU node
- Python environment for analysis (see notebook section).

If `SPONGE` is not in `PATH`, edit `SITS.sh` to point to your binary.

## Workflow (Slurm + notebooks)

1. Run `min` and `ob`:

```bash
sbatch SITS.sh min
sbatch SITS.sh ob
```

2. Open `analysis_ob.ipynb`, inspect the SITS diagnostics, and decide `pe_b` and `pe_a` for `it` and `prod`.
3. Update `mdin_SITS_it.txt` and `mdin_SITS_prod.txt` with the selected parameters, then run `it` and `prod`:

```bash
sbatch SITS.sh it
sbatch SITS.sh prod
```

4. Open `Postprocessing.ipynb` to generate plots and compare against `bf_ref/`.

The script writes logs under `logs/` and outputs under `output/SITS/`.

## Optional baseline run (no SITS)

A baseline production (bf) is provided for comparison:

```bash
sbatch SITS.sh bf
```

Outputs are written to `bf_ref/`.

## Analysis

Both notebooks expect outputs under `output/SITS/` and use `Xponge`, `numpy`, and `matplotlib`.

## Notes

- The SITS stages depend on restart files from previous stages. Run them in order.
- If you are not using Slurm, you can execute `SITS.sh` directly after removing or ignoring the `#SBATCH` lines.
