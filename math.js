const NovaOps = {
  color: "#59C059",
  eval: (type, a, b = 0) => ({
    syntax: `@op.${type}`,
    color: NovaOps.color,
    value: { add: a + b, sub: a - b, mul: a * b, div: b ? a / b : 0,
             mod: ((a % b) + b) % b, rand: Math.floor(Math.random() * (b - a + 1)) + a,
             round: Math.round(a), sqrt: Math.sqrt(Math.abs(a)) }[type] ?? 0
  })
};
