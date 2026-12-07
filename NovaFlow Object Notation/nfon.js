export type NFONValue = string | number | boolean | NFONValue[] | NFONObject;
export interface NFONObject {
  [key: string]: NFONValue;
}

export class NFON {
  static parse(input: string): NFONObject {
    const root: NFONObject = {};
    const stack: NFONObject[] = [root];

    for (const rawLine of input.split("\n")) {
      const line = rawLine.split("#")[0].trim();
      if (!line) continue;

      if (line === "}") {
        stack.pop();
        continue;
      }

      const eqIndex = line.indexOf("=");
      if (eqIndex !== -1) {
        const left = line.slice(0, eqIndex).trim();
        const right = line.slice(eqIndex + 1).trim();
        const key = left.split("::")[0].trim();

        if (right === "{") {
          const nested: NFONObject = {};
          stack[stack.length - 1][key] = nested;
          stack.push(nested);
        } else {
          stack[stack.length - 1][key] = this.parseValue(right);
        }
      }
    }
    return root;
  }

  private static parseValue(val: string): NFONValue {
    if (val === "true") return true;
    if (val === "false") return false;
    if (val.startsWith('"') && val.endsWith('"')) return val.slice(1, -1);
    if (val.startsWith("[") && val.endsWith("]")) return JSON.parse(val);
    if (!isNaN(Number(val))) return Number(val);
    return val;
  }

  static stringify(obj: NFONObject, indent = 0): string {
    const pad = "  ".repeat(indent);
    const lines: string[] = [];

    for (const [key, value] of Object.entries(obj)) {
      if (typeof value === "object" && value !== null && !Array.isArray(value)) {
        lines.push(`${pad}${key}::obj = {`);
        lines.push(this.stringify(value as NFONObject, indent + 1));
        lines.push(`${pad}}`);
      } else if (typeof value === "boolean") {
        lines.push(`${pad}${key}::bool = ${value}`);
      } else if (typeof value === "number") {
        const tag = Number.isInteger(value) ? "int" : "float";
        lines.push(`${pad}${key}::${tag} = ${value}`);
      } else if (Array.isArray(value)) {
        lines.push(`${pad}${key}::list = ${JSON.stringify(value)}`);
      } else {
        lines.push(`${pad}${key}::str = "${value}"`);
      }
    }
    return lines.join("\n");
  }
}

// Example Usage
const nfonData = `
  project::str = "NovaFlowCore"
  retries::int = 3
  meta::obj = {
    verified::bool = true
  }
`;

const obj = NFON.parse(nfonData);
console.log(obj);
console.log(NFON.stringify(obj));
