#!/bin/bash
cd ~/LHAN/ReplicateAnyScene
source ~/miniconda3/etc/profile.d/conda.sh; conda activate ReplicateAnyScene
SL=~/LHAN/SpatialLM
until grep -q RERUN_DONE run_rerun.log 2>/dev/null; do sleep 20; done
name=P63_StrayScanner1; O=./outputs/RoSE_$name
for n in 150 135 120 100; do
  while [ "$(nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits)" -gt 2000 ]; do sleep 15; done
  python main.py --input_video inputs/P63_s1_up.mp4 --output_path $O --category_path assets/rose/P63.json --max_frames $n > rose_${name}_rerun.log 2>&1 && { echo "RAS $name frames=$n ok"; break; }
  echo "RAS $name frames=$n failed"
done
cd $SL; ~/miniconda3/envs/spatiallm/bin/python stage3/pipeline.py ~/LHAN/ReplicateAnyScene/$O/point_cloud.ply --out_dir outputs/v2/P63_RAS_StrayScanner1 > outputs/v2/P63_RAS_StrayScanner1.log 2>&1; echo "SL exit $?"
echo RERUN2_DONE
