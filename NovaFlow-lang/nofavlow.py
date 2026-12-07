import sys


class NovaFlowInterpreter:

    def __init__(self):
        self.variables = {}

    def evaluate(self, code: str):
        for line_num, raw_line in enumerate(code.splitlines(), start=1):
            line = raw_line.strip()
            if not line or line.startswith("//"):
                continue

            if line.startswith("let "):
                self._handle_assignment(line[4:], line_num)
            elif line.startswith("emit "):
                self._handle_emit(line[5:], line_num)
            else:
                raise SyntaxError(
                    f"Line {line_num}: Unknown command '{line}'"
                )

    def _handle_assignment(self, expr: str, line_num: int):
        if "=" not in expr:
            raise SyntaxError(
                f"Line {line_num}: Expected '=' in variable declaration"
            )
        name, val = [part.strip() for part in expr.split("=", 1)]
        self.variables[name] = (
            int(val) if val.isdigit() else val.strip('"')
        )

    def _handle_emit(self, expr: str, line_num: int):
        if expr in self.variables:
            print(self.variables[expr])
        elif expr.startswith('"') and expr.endswith('"'):
            print(expr.strip('"'))
        else:
            raise NameError(f"Line {line_num}: Undefined symbol '{expr}'")


if __name__ == "__main__":
    sample_script = """
    // NovaFlow sample program
    let version = 1
    let greeting = "Welcome to NovaFlow!"
    emit greeting
    emit version
    """
    interpreter = NovaFlowInterpreter()
    interpreter.evaluate(sample_script)
  
