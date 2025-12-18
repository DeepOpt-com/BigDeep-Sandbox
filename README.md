# BigDeep-Sandbox

Secure Docker/Podman container images for sandboxed code execution.

Used by [Aider.PP](https://github.com/DeepOpt-com/Aider.PP) and [OpenOrchestra](https://github.com/DeepOpt-com/OpenOrchestra) to safely execute untrusted code with strict resource limits.

## Features

- **Security-first design**: Non-root user, minimal packages
- **Cross-platform**: Works with Docker and Podman
- **Resource limits**: Memory, CPU, and timeout controls
- **Network isolation**: No network access by default
- **Read-only root**: Prevents filesystem tampering

## Quick Start

### Pull from Docker Hub

```bash
docker pull deepopt/sandbox:latest
```

### Build Locally

```bash
docker build -t deepopt/sandbox .
```

### Run a Command

```bash
# Run Python code
docker run --rm deepopt/sandbox python -c "print('Hello from sandbox!')"

# Mount workspace and run a script
docker run --rm -v $(pwd):/workspace deepopt/sandbox python script.py

# With resource limits (recommended)
docker run --rm \
  --memory=256m \
  --cpus=1.0 \
  --network=none \
  --read-only \
  --tmpfs /tmp:rw,noexec,nosuid,size=64m \
  -v $(pwd):/workspace:ro \
  deepopt/sandbox python script.py
```

## Podman Support

Replace `docker` with `podman` in any command:

```bash
podman build -t deepopt/sandbox .
podman run --rm deepopt/sandbox python -c "print('Hello!')"
```

## Security Model

The sandbox enforces several security measures:

1. **Non-root execution**: Code runs as `executor` user (UID 1000)
2. **Minimal packages**: Only essential Python packages installed
3. **Network isolation**: Use `--network=none` to block network access
4. **Read-only filesystem**: Use `--read-only` with `--tmpfs /tmp`
5. **Resource limits**: Always set `--memory` and `--cpus`
6. **Timeout**: Use the runtime abstraction or `timeout` command

## Integration

### With BigDeep-Env-API

```python
from bigdeep_env_api.runtime import ContainerExecutor, ContainerConfig

config = ContainerConfig(
    image="deepopt/sandbox:latest",
    timeout_seconds=30,
    memory_limit="256m",
    network_enabled=False,
)

executor = ContainerExecutor(config)
result = await executor.run("python -c 'print(1+1)'")
print(result.stdout)  # "2"
```

### Runtime Auto-Detection

The runtime abstraction automatically detects Docker or Podman:

```python
from bigdeep_env_api.runtime import detect_runtime

runtime = detect_runtime()
if runtime:
    print(f"Using: {runtime.value}")  # "docker" or "podman"
else:
    print("No container runtime found")
```

## Installed Packages

- Python 3.12
- numpy
- pandas
- requests
- httpx
- pydantic
- pytest

## License

Apache-2.0
