#!/bin/bash
cd ~/LHAN/ReplicateAnyScene
source ~/miniconda3/etc/profile.d/conda.sh
R=~/LHAN/RoSE; SL=~/LHAN/SpatialLM
# wait for the Solv3r queue to finish
until grep -q SOLV3R_REST2_DONE ~/LHAN/jobs/solv3r_rest2.out 2>/dev/null; do sleep 20; done
for item in I12X_ScanVideo1:inputs/I12X_v1_up.mp4:I12X I12X_ScanVideo2:inputs/I12X_v2_up.mp4:I12X I64_ScanVideo1:$R/I64/ScanVideos/Video1_T3/session.mp4:I64 I87X_ScanVideo1:$R/I87X/ScanVideos/Video1.MOV:I87X I87X_ScanVideo2:$R/I87X/ScanVideos/Video2_T3/session.mp4:I87X P63_StrayScanner1:inputs/P63_s1_up.mp4:P63; do
  IFS=: read name vid cat <<< "$item"
  while [ "$(nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits)" -gt 2000 ]; do sleep 20; done
  conda activate ReplicateAnyScene
  O=./outputs/RoSE_$name
  python main.py --input_video $vid --output_path $O --category_path assets/rose/$cat.json --max_frames 160 > rose_$name.log 2>&1 || python main.py --input_video $vid --output_path $O --category_path assets/rose/$cat.json --max_frames 100 > rose_$name.log 2>&1
  echo "RAS $name exit $? $(ls $O/final_scene.glb 2>&1 | tail -1)"
  if [ -f $O/point_cloud.ply ]; then
    cd $SL; V=outputs/v2; N=${name%%_*}_RAS_${name#*_}
    ~/miniconda3/envs/spatiallm/bin/python stage3/pipeline.py ~/LHAN/ReplicateAnyScene/$O/point_cloud.ply --out_dir $V/$N > $V/$N.log 2>&1
    echo "SL $N exit $?"
    cd ~/LHAN/ReplicateAnyScene
  fi
done
echo REST_DONE
