# BigDeep Sandbox - Secure container for code execution
#
# This image is used by Aider.PP and OpenOrchestra to run untrusted code
# in a sandboxed environment with strict resource limits.
#
# Build: docker build -t deepopt/sandbox .
# Run:   docker run --rm -v $(pwd):/workspace deepopt/sandbox python script.py

FROM python:3.12-slim

LABEL org.opencontainers.image.source="https://github.com/DeepOpt-com/BigDeep-Sandbox"
LABEL org.opencontainers.image.description="Secure sandbox for code execution"
LABEL org.opencontainers.image.licenses="Apache-2.0"

# Install common dependencies for code execution
# Keep this minimal for security - only add what's needed
RUN pip install --no-cache-dir \
    numpy \
    pandas \
    requests \
    httpx \
    pydantic \
    pytest

# Security: Create non-root user
RUN useradd -m -s /bin/bash -u 1000 executor

# Set up workspace
WORKDIR /workspace
RUN chown executor:executor /workspace

# Switch to non-root user
USER executor

# Default command - can be overridden
CMD ["python"]
