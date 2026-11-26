set -x
python main.py --input_video ~/LHAN/RoSE/Bedroom1/ScanVideos/Video1.mp4 --output_path ./outputs/RoSE_Bedroom1 --category_path assets/rose/Bedroom1.json --max_frames 160 > rose_Bedroom1.log 2>&1
python main.py --input_video ~/LHAN/RoSE/P64/ScanVideos/Video1.MOV --output_path ./outputs/RoSE_P64 --category_path assets/rose/P64.json --max_frames 160 > rose_P64.log 2>&1
echo ROSE_DONE
