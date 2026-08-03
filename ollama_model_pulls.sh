#!/bin/bash
# Pulls commonly used Ollama models for local inference.
# Requires Ollama to be installed (done by dev_env.sh).

set +e

echo "=== Pulling Ollama Models ==="

# Verify ollama is installed
if ! command -v ollama &> /dev/null; then
    echo "WARNING: Ollama is not installed. Skipping model pulls."
    exit 0
fi

echo "Starting Ollama service..."
ollama serve &
OLLAMA_PID=$!

# Wait for the service to become ready (up to 30 seconds)
TIMEOUT=30
ELAPSED=0
while ! ollama list &> /dev/null; do
    if [ $ELAPSED -ge $TIMEOUT ]; then
        echo "WARNING: Ollama service did not start within ${TIMEOUT}s. Skipping model pulls."
        kill $OLLAMA_PID 2>/dev/null
        exit 0
    fi
    sleep 2
    ELAPSED=$((ELAPSED + 2))
done
echo "Ollama service is ready."

# Embedding Models
echo "--- Pulling embedding models ---"
ollama pull embeddinggemma
ollama pull nomic-embed-text
#ollama pull mxbai-embed-large

# Reasoning Models
echo "--- Pulling reasoning models ---"
ollama pull deepseek-r1:1.5b
ollama pull deepseek-r1:7b

# Coding Models
echo "--- Pulling coding models ---"
ollama pull qwen2.5-coder:3b
ollama pull qwen2.5-coder:7b

# General Models
echo "--- Pulling general models ---"
ollama pull gemma3:4b
ollama pull gemma3:12b

echo "ollama_model_pulls.sh complete."
