# LifeHack Nexus — Local AI, Windows 11 & Docker Fix Scripts

Standalone, copy-pasteable diagnostic and remediation scripts (MIT License) for acute **Ollama / ComfyUI / CUDA**, **Windows 11 hardware**, and **Docker** bugs.

Every script pairs with a tested field guide, comparison matrix, and rollback instructions on [LifeHack Nexus](https://www.thelifehacknexus.com/).

## Script Index

| Script | Issue Fixed | Full Guide |
| :--- | :--- | :--- |
| [`ollama/fix-ollama-cuda-303.ps1`](./ollama/fix-ollama-cuda-303.ps1) | Fix Ollama CUDA error 303 / `0xc0000409` (`shared object initialization failed`) | [Read Guide](https://www.thelifehacknexus.com/2026/12/fix-ollama-cuda-shared-object-init.html) |
| [`docker/fix-docker-bind-mount-puid.sh`](./docker/fix-docker-bind-mount-puid.sh) | Fix Docker bind mount `Permission denied` (`PUID`/`PGID` & UID mapping) | [Read Guide](https://www.thelifehacknexus.com/2026/12/fix-docker-bind-mount-permission-denied.html) |
| [`windows11/fix-amd-am5-usb-disconnects.ps1`](./windows11/fix-amd-am5-usb-disconnects.ps1) | Fix random USB disconnects on AMD AM5 / Windows 11 | [Read Guide](https://www.thelifehacknexus.com/2026/12/fix-random-usb-disconnects-on-amd-am5.html) |
| [`comfyui/fix-comfyui-torch-cuda.bat`](./comfyui/fix-comfyui-torch-cuda.bat) | Fix ComfyUI `Torch not compiled with CUDA enabled` | [Read Guide](https://www.thelifehacknexus.com/2026/12/fix-comfyui-torch-not-compiled-with.html) |
| [`windows11/diagnose-modern-standby-drain.ps1`](./windows11/diagnose-modern-standby-drain.ps1) | Diagnose Windows 11 Modern Standby (S0) battery drain & overheating | [Read Guide](https://www.thelifehacknexus.com/2026/12/fix-windows-11-modern-standby-battery.html) |
| [`ollama/fix-ollama-shared-vram-spillover.ps1`](./ollama/fix-ollama-shared-vram-spillover.ps1) | Fix Ollama `exit status 2` & shared VRAM spillover on Windows | [Read Guide](https://www.thelifehacknexus.com/2026/12/fix-ollama-exit-status-2-shared-vram.html) |
| [`windows11/fix-windows-11-mpo-stutter.ps1`](./windows11/fix-windows-11-mpo-stutter.ps1) | Fix Windows 11 MPO black screen & alt-tab flicker/stutter | [Read Guide](https://www.thelifehacknexus.com/2026/11/fix-windows-11-mpo-black-screen-alt-tab.html) |
| [`ollama/test-ollama-context-truncation.py`](./ollama/test-ollama-context-truncation.py) | Benchmark & fix Ollama 2048-token context truncation & KV-cache memory lag | [Read Guide](https://www.thelifehacknexus.com/2026/11/fix-ollama-2048-context-truncation.html) |
| [`windows11/fix-win11-24h2-nvme-hmb.ps1`](./windows11/fix-win11-24h2-nvme-hmb.ps1) | Fix Windows 11 24H2 NVMe SSD HMB freeze / WHEA BSOD | [Read Guide](https://www.thelifehacknexus.com/2026/11/fix-windows-11-24h2-nvme-ssd-freezes.html) |
| [`docker/fix-open-webui-ollama-docker.sh`](./docker/fix-open-webui-ollama-docker.sh) | Open-WebUI + Ollama Docker `connection refused` diagnostic & fix | [Read Guide](https://www.thelifehacknexus.com/2026/11/fix-open-webui-ollama-connection.html) |
| [`docker/litellm-ollama-failover.yml`](./docker/litellm-ollama-failover.yml) | LiteLLM proxy + Ollama free API failover (`docker-compose.yml` / config) | [Read Guide](https://www.thelifehacknexus.com/2026/11/build-0-litellm-proxy-ollama-api.html) |

## Usage Notes
- **Always read scripts before running them** — several modify Windows environment variables, power plans, or registry keys.
- PowerShell scripts include diagnostic output; pass `-Undo` where supported (e.g. `fix-ollama-cuda-303.ps1 -Undo`) to revert.
- Browse the complete guide index at [thelifehacknexus.com/p/all-guides.html](https://www.thelifehacknexus.com/p/all-guides.html).

## License
[MIT](./LICENSE)
