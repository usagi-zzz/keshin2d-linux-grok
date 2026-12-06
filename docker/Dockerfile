# Linux runtime for Keshin2D Unlimited's partsgen (character -> avatar pipeline)
# Node 22 + Chromium (headless checks) + Python (numpy/opencv/pillow) + Vulkan (Real-ESRGAN) + Grok CLI + Codex CLI
FROM mcr.microsoft.com/playwright/python:v1.49.1-noble
RUN apt-get update && apt-get install -y --no-install-recommends curl xz-utils ca-certificates \
        mesa-vulkan-drivers libvulkan1 libgomp1 unzip python3-venv openssh-client && \
    curl -fsSL https://nodejs.org/dist/v22.21.1/node-v22.21.1-linux-x64.tar.xz | tar -xJ -C /opt && \
    for b in node npm npx; do ln -s /opt/node-v22.21.1-linux-x64/bin/$b /usr/local/bin/$b; done && \
    npm install -g playwright@1.49.1 @xai-official/grok@1.0.89 @openai/codex && \
    ln -sf /opt/node-v22.21.1-linux-x64/bin/grok /usr/local/bin/grok && ln -sf /opt/node-v22.21.1-linux-x64/bin/codex /usr/local/bin/codex && \
    pip install --no-cache-dir --break-system-packages numpy opencv-python-headless pillow && \
    rm -rf /var/lib/apt/lists/*
ENV AVATAR_CHROME=/ms-playwright/chromium-1148/chrome-linux/chrome \
    NODE_PATH=/opt/node-v22.21.1-linux-x64/lib/node_modules PLAYWRIGHT_BROWSERS_PATH=/ms-playwright
