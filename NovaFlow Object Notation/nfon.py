import json
import re
from typing import Any, Dict

class NFONParser:
    @staticmethod
    def loads(text: str) -> Dict[str, Any]:
        result: Dict[str, Any] = {}
        stack = [result]
        
        for raw_line in text.splitlines():
            line = raw_line.split("#")[0].strip()
            if not line:
                continue
                
            if line == "}":
                stack.pop()
                continue
                
            if "=" in line:
                left, right = [part.strip() for part in line.split("=", 1)]
                key = left.split("::")[0].strip()
                
                if right == "{":
                    new_obj: Dict[str, Any] = {}
                    stack[-1][key] = new_obj
                    stack.append(new_obj)
                else:
                    stack[-1][key] = NFONParser._parse_value(right)
                    
        return result

    @staticmethod
    def _parse_value(val: str) -> Any:
        if val.lower() == "true":
            return True
        if val.lower() == "false":
            return False
        if val.startswith('"') and val.endswith('"'):
            return val[1:-1]
        if val.startswith("[") and val.endswith("]"):
            return json.loads(val)
        try:
            return float(val) if "." in val else int(val)
        except ValueError:
            return val

    @staticmethod
    def dumps(data: Dict[str, Any], indent: int = 0) -> str:
        lines = []
        pad = "  " * indent
        for k, v in data.items():
            if isinstance(v, dict):
                lines.append(f"{pad}{k}::obj = {{")
                lines.append(NFONParser.dumps(v, indent + 1))
                lines.append(f"{pad}}}")
            elif isinstance(v, bool):
                lines.append(f"{pad}{k}::bool = {str(v).lower()}")
            elif isinstance(v, int):
                lines.append(f"{pad}{k}::int = {v}")
            elif isinstance(v, float):
                lines.append(f"{pad}{k}::float = {v}")
            elif isinstance(v, list):
                lines.append(f"{pad}{k}::list = {json.dumps(v)}")
            else:
                lines.append(f'{pad}{k}::str = "{v}"')
        return "\n".join(lines)

if __name__ == "__main__":
    sample = '''
    # NovaFlow Config
    engine::str = "NovaFlow"
    threads::int = 4
    flags::list = ["fast", "strict"]
    '''
    parsed = NFONParser.loads(sample)
    print("Parsed:", parsed)
    print("\nSerialized:\n" + NFONParser.dumps(parsed))
          
