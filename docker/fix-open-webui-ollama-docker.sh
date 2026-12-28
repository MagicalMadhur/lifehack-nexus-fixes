# docker/fix-open-webui-ollama-docker.sh (MIT License)
# Source & full troubleshooting guide: https://www.thelifehacknexus.com/2026/11/fix-open-webui-ollama-connection.html

#!/usr/bin/env bash
set -e
echo "[1/3] Checking host Ollama socket binding..."
curl -s --max-time 3 http://127.0.0.1:11434/api/tags >/dev/null && echo "  OK: Host Ollama alive" || { echo "  FAIL: Ollama not running on host"; exit 1; }

echo "[2/3] Testing host.docker.internal DNS & TCP from inside Open-WebUI..."
docker exec open-webui python3 -c "
import urllib.request, json
req = urllib.request.urlopen('http://host.docker.internal:11434/api/tags', timeout=5)
data = json.loads(req.read().decode())
models = [m['name'] for m in data.get('models', [])]
print(f'  OK: Container reached Ollama! Models visible: {len(models)} -> {models[:3]}')
"

echo "[3/3] Checking Open-WebUI health endpoint..."
curl -s http://127.0.0.1:3000/health && echo -e "\nALL CHECKS PASSED."
