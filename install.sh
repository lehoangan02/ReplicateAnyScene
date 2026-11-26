#!/bin/bash
set -ex
source ~/miniconda3/etc/profile.d/conda.sh
cd ~/LHAN/ReplicateAnyScene
conda env list | grep -q ReplicateAnyScene || conda env create -f environments/default.yml
conda activate ReplicateAnyScene
cd sam-3d-objects
export PIP_EXTRA_INDEX_URL="https://download.pytorch.org/whl/cu121"
pip install -e ".[dev]"
pip install -e ".[p3d]" || pip install -e ".[p3d]"
export PIP_FIND_LINKS="https://nvidia-kaolin.s3.us-east-2.amazonaws.com/torch-2.5.1_cu121.html"
pip install -e ".[inference]"
./patching/hydra
cd ../sam3 && pip install ".[dev,notebooks,train]"
cd ../vggt && pip install -e .
cd .. && pip install colorcet "huggingface_hub[cli]"
mkdir -p models
hf download facebook/VGGT-1B --local-dir models/VGGT
hf download facebook/sam3 --local-dir models/SAM3
hf download facebook/sam-3d-objects --local-dir models/SAM3D
echo INSTALL_DONE
