# ollama/test-ollama-context-truncation.py (MIT License)
# Source & full troubleshooting guide: https://www.thelifehacknexus.com/2026/11/fix-ollama-2048-context-truncation.html

#!/usr/bin/env python3
"""
LifeHack Nexus — Ollama Context Window & VRAM Stress Tester
Benchmarks actual token processing speed and detects memory limits before OOM crashes.
"""
import time
import requests
import sys

OLLAMA_HOST = "http://localhost:11434"
TARGET_MODEL = "qwen2.5:14b" # Change to your installed model
TEST_CONTEXTS = [2048, 8192, 16384, 32768, 65536]

def generate_synthetic_payload(tokens_needed):
    # Generates a repeating contextual document
    base_paragraph = "System Architecture log: verifying low-latency memory pipeline for distributed agents. "
    multiplier = max(1, tokens_needed // 10)
    return (base_paragraph * multiplier)[:tokens_needed * 4]

def benchmark_context():
    print("=" * 65)
    print(f"[*] Benchmarking Ollama Model: {TARGET_MODEL}")
    print(f"[*] Target Endpoint: {OLLAMA_HOST}/api/generate")
    print("=" * 65)

    for ctx in TEST_CONTEXTS:
        print(f"\n[+] Testing Context Window: {ctx:,} tokens...")
        prompt_text = generate_synthetic_payload(ctx - 100)
        
        payload = {
            "model": TARGET_MODEL,
            "prompt": prompt_text + "\nQuestion: Summarize the primary objective in one sentence.",
            "options": {
                "num_ctx": ctx,
                "temperature": 0.2
            },
            "stream": False
        }
        
        t0 = time.time()
        try:
            resp = requests.post(f"{OLLAMA_HOST}/api/generate", json=payload, timeout=180)
            elapsed = time.time() - t0
            
            if resp.status_code == 200:
                data = resp.json()
                eval_count = data.get("prompt_eval_count", 0)
                eval_duration_sec = data.get("prompt_eval_duration", 0) / 1e9
                speed = eval_count / eval_duration_sec if eval_duration_sec > 0 else 0
                
                print(f"    SUCCESS! Ingested {eval_count:,} tokens in {elapsed:.2f}s")
                print(f"    Prompt Processing Speed: {speed:.1f} tokens/sec")
            else:
                print(f"    FAILED with HTTP {resp.status_code}: {resp.text}")
                break
        except requests.exceptions.RequestException as e:
            print(f"    CRASH / TIMEOUT at {ctx:,} tokens: {e}")
            print("    Recommendation: Clamp context to the previous passing tier.")
            break

if __name__ == "__main__":
    benchmark_context()
