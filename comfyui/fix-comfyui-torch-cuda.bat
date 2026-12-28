REM comfyui/fix-comfyui-torch-cuda.bat (MIT License)
REM Source & full troubleshooting guide: https://www.thelifehacknexus.com/2026/12/fix-comfyui-torch-not-compiled-with.html

@echo off
setlocal
echo === ComfyUI PyTorch CUDA Auto-Repair Utility ===

if exist "python_embeded\python.exe" (
    set "PY=python_embeded\python.exe"
) else if exist "venv\Scripts\python.exe" (
    set "PY=venv\Scripts\python.exe"
) else (
    set "PY=python"
)

echo [1/4] Using Python executable: %PY%
"%PY%" -c "import torch; print('Current Torch:', torch.__version__, '| CUDA:', torch.cuda.is_available())"

echo [2/4] Removing CPU-only PyTorch packages...
"%PY%" -m pip uninstall -y torch torchvision torchaudio

echo [3/4] Installing PyTorch CUDA 12.4 wheels (no cache)...
"%PY%" -m pip install --no-cache-dir torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu124

echo [4/4] Verifying live CUDA GPU detection...
"%PY%" -c "import torch; print('FIXED Torch:', torch.__version__, '| CUDA Available:', torch.cuda.is_available(), '| GPU:', torch.cuda.get_device_name(0) if torch.cuda.is_available() else 'NONE')"
pause
