#!/bin/bash
#SBATCH -J dialanine-SITS
#SBATCH -p gpu3
#SBATCH --gres=gpu:1
#SBATCH -c 16
#SBATCH --mem=32G
#SBATCH -t 10:00:00
#SBATCH -o logs/slurm-%x-%j.out
#SBATCH -e logs/slurm-%x-%j.err

set -euo pipefail
mkdir -p logs

step="${1:-all}"   # 默认 all，也可以传 min/ob/it/prod/bf

run_step () {
  local name="$1"; shift
  local log="logs/${name}.${SLURM_JOB_ID}.log"

  echo "==> Running step: $name" | tee -a "$log"
  echo "+ SPONGE $*" | tee -a "$log"

  SPONGE \
    "$@" >>"$log" 2>&1 || {
      echo "==> Step $name FAILED. Last 200 lines of $log:"
      tail -n 200 "$log" || true
      exit 1
    }
}

case "$step" in
  min)
    run_step min -mdin mdin_SITS_min.txt -crd ./output/SITS/traj_SITS_min_1.dat -mdout ./output/SITS/mdout_SITS_min_1.txt -mdinfo ./output/SITS/mdinfo_SITS_min_1.txt -rst ./output/SITS/restart_SITS_min_1
    ;;
  ob)
    run_step ob  -mdin mdin_SITS_ob.txt  -crd ./output/SITS/traj_SITS_ob_1.dat  -mdout ./output/SITS/mdout_SITS_ob_1.txt  -mdinfo ./output/SITS/mdinfo_SITS_ob_1.txt  -rst ./output/SITS/restart_SITS_ob_1
    ;;
  it)
    run_step it  -mdin mdin_SITS_it.txt  -crd ./output/SITS/traj_SITS_it_1.dat  -mdout ./output/SITS/mdout_SITS_it_1.txt  -mdinfo ./output/SITS/mdinfo_SITS_it_1.txt  -rst ./output/SITS/restart_SITS_it_1
    ;;
  prod)
    run_step prod -mdin mdin_SITS_prod.txt -crd ./output/SITS/traj_SITS_prod_1.dat -mdout ./output/SITS/mdout_SITS_prod_1.txt -mdinfo ./output/SITS/mdinfo_SITS_prod_1.txt -rst ./output/SITS/restart_SITS_prod_1 -box ./mdbox_1.txt
    ;;
  all)
    steps=(min ob it prod)
    for s in "${steps[@]}"; do
      echo "==> Starting $s"
      case "$s" in
        min)
          run_step min -mdin mdin_SITS_min.txt -crd ./output/SITS/traj_SITS_min_1.dat \
            -mdout ./output/SITS/mdout_SITS_min_1.txt -mdinfo ./output/SITS/mdinfo_SITS_min_1.txt \
            -rst ./output/SITS/restart_SITS_min_1
          ;;
        ob)
          run_step ob -mdin mdin_SITS_ob.txt -crd ./output/SITS/traj_SITS_ob_1.dat \
            -mdout ./output/SITS/mdout_SITS_ob_1.txt -mdinfo ./output/SITS/mdinfo_SITS_ob_1.txt \
            -rst ./output/SITS/restart_SITS_ob_1
          ;;
        it)
          run_step it -mdin mdin_SITS_it.txt -crd ./output/SITS/traj_SITS_it_1.dat \
            -mdout ./output/SITS/mdout_SITS_it_1.txt -mdinfo ./output/SITS/mdinfo_SITS_it_1.txt \
            -rst ./output/SITS/restart_SITS_it_1
          ;;
        prod)
          run_step prod -mdin mdin_SITS_prod.txt -crd ./output/SITS/traj_SITS_prod_1.dat \
            -mdout ./output/SITS/mdout_SITS_prod_1.txt -mdinfo ./output/SITS/mdinfo_SITS_prod_1.txt \
            -rst ./output/SITS/restart_SITS_prod_1 -box ./mdbox_1.txt
          ;;
      esac
      echo "==> Finished $s"
    done
    ;;
  bf)
    run_step bf -mdin mdin_bf.txt -crd ./bf_ref/traj_bf_prod.dat -mdout ./bf_ref/mdout_bf_prod.txt -mdinfo ./bf_ref/mdinfo_bf_prod.txt -rst ./bf_ref/restart_bf_prod
    ;;
  *)
    echo "Unknown step: $step (use: min|ob|it|prod|all)" >&2
    exit 2
    ;;
esac