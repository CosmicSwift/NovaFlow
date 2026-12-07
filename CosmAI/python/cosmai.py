#!/usr/bin/env python3
"""CosmAI — a provider-independent coding assistant for NovaFlow."""

import argparse
import json
import sys
from pathlib import Path

SUPPORTED = {"go", "lua", "python", "novaflow"}


def generate(prompt: str, language: str, context: str = "") -> dict:
    """Generate a safe local response scaffold when no model provider is configured."""
    header = f"# CosmAI generated {language} scaffold"
    if language == "python":
        code = f'''{header}\n\ndef main():\n    """TODO: implement: {prompt}"""\n    raise NotImplementedError("CosmAI requires a configured code model")\n\n\nif __name__ == "__main__":\n    main()\n'''
    elif language == "lua":
        code = f'''-- {header}\n\nlocal function main()\n    -- TODO: implement: {prompt}\n    error("CosmAI requires a configured code model")\nend\n\nmain()\n'''
    elif language == "go":
        code = f'''// {header}\npackage main\n\nfunc main() {{\n\t// TODO: implement: {prompt}\n\tpanic("CosmAI requires a configured code model")\n}}\n'''
    else:
        code = f'''// {header}\nfn main() {{\n    // TODO: implement: {prompt}\n}}\n'''
    return {"code": code, "language": language, "prompt": prompt}


def main() -> int:
    parser = argparse.ArgumentParser(description="CosmAI coding assistant")
    parser.add_argument("prompt", nargs="?", help="Describe the code to generate")
    parser.add_argument("--language", choices=sorted(SUPPORTED), default="python")
    parser.add_argument("--context", default="")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()

    prompt = args.prompt or sys.stdin.read().strip()
    if not prompt:
        parser.error("provide a prompt as an argument or through stdin")

    result = generate(prompt, args.language, args.context)
    if args.json:
        print(json.dumps(result))
    else:
        print(result["code"])
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
