#!/bin/bash
# portrait inputs ran out of memory at 160 frames and fell back to 100; retry with the most frames that fit. One GPU process at a time.
cd ~/LHAN/ReplicateAnyScene
source ~/miniconda3/etc/profile.d/conda.sh; conda activate ReplicateAnyScene
R=~/LHAN/RoSE; SL=~/LHAN/SpatialLM
until grep -q SOLV3R_P63_BIG_DONE ~/LHAN/jobs/solv3r_p63_big.out 2>/dev/null; do sleep 20; done
for item in P64_ScanVideo1:$R/P64/ScanVideos/Video1.MOV:P64 I12X_ScanVideo1:inputs/I12X_v1_up.mp4:I12X I12X_ScanVideo2:inputs/I12X_v2_up.mp4:I12X; do
  IFS=: read name vid cat <<< "$item"
  O=./outputs/RoSE_$name; [ "$name" = P64_ScanVideo1 ] && O=./outputs/RoSE_P64
  for n in 150 135 120 100; do
    while [ "$(nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits)" -gt 2000 ]; do sleep 15; done
    python main.py --input_video $vid --output_path $O --category_path assets/rose/$cat.json --max_frames $n > rose_${name}_rerun.log 2>&1 && { echo "RAS $name frames=$n ok"; break; }
    echo "RAS $name frames=$n failed"
  done
  N=${name%%_*}_RAS_${name#*_}
  while [ "$(nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits)" -gt 2000 ]; do sleep 15; done
  cd $SL; ~/miniconda3/envs/spatiallm/bin/python stage3/pipeline.py ~/LHAN/ReplicateAnyScene/$O/point_cloud.ply --out_dir outputs/v2/$N > outputs/v2/$N.log 2>&1; echo "SL $N exit $?"; cd ~/LHAN/ReplicateAnyScene
done
echo RERUN_DONE
