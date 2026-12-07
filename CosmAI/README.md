# CosmAI

CosmAI is NovaFlow's code-generation assistant. It provides a small, provider-neutral
foundation implemented in **Go, Lua, and Python**, designed to save time while keeping
model credentials and source handling under your control.

## Structure

- `go/cosmai.go` — Go interface and response type
- `lua/cosmai.lua` — Lua request validation and NovaFlow integration helper
- `python/cosmai.py` — CLI entry point and local scaffold generator

## Python CLI

```bash
python3 CosmAI/python/cosmai.py "create a Python HTTP health check" --language python
```

Read the prompt from stdin:

```bash
printf 'create a Go retry helper' | python3 CosmAI/python/cosmai.py --language go
```

JSON output:

```bash
python3 CosmAI/python/cosmai.py "sort a list safely" --language python --json
```

## Configuration

CosmAI intentionally does not ship API credentials. A hosted model provider can implement
the Go `Engine` interface or replace `generate()` in the Python CLI.
