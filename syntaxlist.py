"""
NovaFlow syntax highlighter
45 rainbow representations cycling back to red.
Errors and invalid syntax are shown in red.
"""

from dataclasses import dataclass
from typing import Iterable
from enum import Enum, auto


# NovaFlow palette: red → rainbow → red
PALETTE = [
    "#EF4444", "#F87171", "#FB923C", "#F97316", "#F59E0B",
    "#FACC15", "#EAB308", "#A3E635", "#84CC16", "#65A30D",
    "#22C55E", "#34D399", "#10B981", "#2DD4BF", "#14B8A6",
    "#0D9488", "#0891B2", "#22D3EE", "#38BDF8", "#0EA5E9",
    "#3B82F6", "#2563EB", "#1D4ED8", "#6366F1", "#4F46E5",
    "#7C3AED", "#8B5CF6", "#A855F7", "#9333EA", "#C026D3",
    "#D946EF", "#EC4899", "#DB2777", "#F43F5E", "#FB7185",
    "#E11D48", "#BE123C", "#DC2626", "#C81E1E", "#B91C1C",
    "#991B1B", "#7F1D1D", "#FCA5A5", "#FECACA", "#EF4444",
]

ERROR_COLOR = "#EF4444"


class TokenKind(Enum):
    ERROR = auto()
    KEYWORD = auto()
    TYPE = auto()
    STRING = auto()
    NUMBER = auto()
    COMMENT = auto()
    IDENTIFIER = auto()
    OPERATOR = auto()
    PUNCTUATION = auto()


@dataclass(frozen=True)
class Highlight:
    text: str
    color: str
    kind: TokenKind


def nova_repr(value: object) -> str:
    """Convert common NovaFlow values into color-coded representations."""
    if value is None:
        return "null"
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, (int, float)):
        return str(value)
    if isinstance(value, str):
        return f'"{value}"'
    if isinstance(value, (list, tuple)):
        items = ", ".join(nova_repr(item) for item in value)
        return f"[{items}]"
    if isinstance(value, dict):
        items = ", ".join(
            f"{nova_repr(key)}: {nova_repr(item)}"
            for key, item in value.items()
        )
        return f"{{{items}}}"
    return f"<{type(value).__name__}: {value}>"


def highlight(text: str) -> Iterable[Highlight]:
    """
    Produce syntax-highlighted NovaFlow tokens.

    Rules:
    - Keywords and types use sequential palette colors.
    - Strings, numbers, comments, and operators use rainbow colors.
    - Red is reserved for ERROR and invalid syntax.
    """
    keywords = {
        "flow", "in", "out", "let", "const", "func",
        "if", "else", "for", "while", "return", "import",
        "export", "async", "await", "match", "break", "continue",
    }

    types = {
        "Int", "Float", "String", "Bool", "List",
        "Map", "Nova", "Stream", "Void", "Any",
    }

    token = ""
    index = 0
    color_index = 0
    in_string = False
    quote = ""

    def emit(value: str, kind: TokenKind | None = None) -> Highlight:
        nonlocal color_index

        if kind is None:
            if value in keywords:
                kind = TokenKind.KEYWORD
            elif value in types:
                kind = TokenKind.TYPE
            else:
                kind = TokenKind.IDENTIFIER

        if kind == TokenKind.ERROR:
            color = ERROR_COLOR
        else:
            color = PALETTE[color_index % len(PALETTE)]
            color_index += 1

        return Highlight(value, color, kind)

    while index < len(text):
        char = text[index]

        # String literals
        if char in {'"', "'"}:
            quote = char
            start = index
            index += 1
            escaped = False

            while index < len(text):
                current = text[index]
                if escaped:
                    escaped = False
                elif current == "\\":
                    escaped = True
                elif current == quote:
                    index += 1
                    break
                index += 1
            else:
                yield Highlight(text[start:index], ERROR_COLOR, TokenKind.ERROR)
                continue

            yield Highlight(text[start:index], PALETTE[color_index % len(PALETTE)], TokenKind.STRING)
            color_index += 1
            continue

        # Line comments
        if text.startswith("//", index):
            end = text.find("\n", index)
            if end == -1:
                end = len(text)
            yield Highlight(text[index:end], PALETTE[color_index % len(PALETTE)], TokenKind.COMMENT)
            color_index += 1
            index = end
            continue

        # Numbers
        if char.isdigit():
            start = index
            while index < len(text) and (text[index].isdigit() or text[index] in ".eExX"):
                index += 1
            yield Highlight(text[start:index], PALETTE[color_index % len(PALETTE)], TokenKind.NUMBER)
            color_index += 1
            continue

        # Operators
        if char in "+-*/%=!<>|&^~":
            start = index
            while index < len(text) and text[index] in "+-*/%=!<>|&^~":
                index += 1
            yield Highlight(text[start:index], PALETTE[color_index % len(PALETTE)], TokenKind.OPERATOR)
            color_index +=

