class PlexinJSBuilder {
  constructor(nfScript) {
    this.nfScript = nfScript;
    this.lr = 0.05;
    this.epochs = 100;
    this.layers = [];
  }

  compile() {
    const lines = this.nfScript.split('\n').map(l => l.trim()).filter(l => l && !l.startsWith('//'));
    let prevDim = 2;

    for (const line of lines) {
      if (line.startsWith('config')) {
        const lrMatch = line.match(/lr=([\d.]+)/);
        const epMatch = line.match(/epochs=(\d+)/);
        if (lrMatch) this.lr = parseFloat(lrMatch[1]);
        if (epMatch) this.epochs = parseInt(epMatch[1], 10);
      } else if (line.startsWith('layer dense')) {
        const inMatch = line.match(/input=(\d+)/);
        const unitMatch = line.match(/units=(\d+)/);
        const actMatch = line.match(/act=(\w+)/);

        if (inMatch) prevDim = parseInt(inMatch[1], 10);
        const units = unitMatch ? parseInt(unitMatch[1], 10) : 4;
        const act = actMatch ? actMatch[1] : 'sigmoid';

        this.layers.push({
          inDim: prevDim,
          outDim: units,
          act,
          W: Array.from({ length: prevDim }, () =>
            Array.from({ length: units }, () => Math.random() * 2 - 1)
          ),
          b: new Array(units).fill(0),
        });
        prevDim = units;
      }
    }
  }

  sigmoid(x) {
    return 1 / (1 + Math.exp(-x));
  }

  sigmoidDeriv(y) {
    return y * (1 - y);
  }

  forward(x) {
    let activations = [x];
    let current = x;

    for (const layer of this.layers) {
      const next = new Array(layer.outDim).fill(0);
      for (let j = 0; j < layer.outDim; j++) {
        let sum = layer.b[j];
        for (let i = 0; i < layer.inDim; i++) {
          sum += current[i] * layer.W[i][j];
        }
        next[j] = this.sigmoid(sum);
      }
      activations.push(next);
      current = next;
    }
    return activations;
  }

  train(dataset) {
    for (let epoch = 0; epoch < this.epochs; epoch++) {
      for (const { x, y } of dataset) {
        const acts = this.forward(x);
        const output = acts[acts.length - 1];
        let deltas = output.map((out, idx) => (y[idx] - out) * this.sigmoidDeriv(out));

        for (let l = this.layers.length - 1; l >= 0; l--) {
          const layer = this.layers[l];
          const prevAct = acts[l];
          const nextDeltas = new Array(layer.inDim).fill(0);

          for (let j = 0; j < layer.outDim; j++) {
            for (let i = 0; i < layer.inDim; i++) {
              nextDeltas[i] += deltas[j] * layer.W[i][j] * this.sigmoidDeriv(prevAct[i]);
              layer.W[i][j] += this.lr * deltas[j] * prevAct[i];
            }
            layer.b[j] += this.lr * deltas[j];
          }
          deltas = nextDeltas;
        }
      }
    }
  }
}

// Verification with Synthetic XOR Dataset
const nfProgram = `
config lr=0.5 epochs=2000
layer dense(input=2, units=4, act=sigmoid)
layer dense(units=1, act=sigmoid)
`;

const plexinJS = new PlexinJSBuilder(nfProgram);
plexinJS.compile();

const xorData = [
  { x:, y: [0] },
  { x:, y: [1] },
  { x:, y: [1] },
  { x:, y: [0] },
];

plexinJS.train(xorData);
console.log('[Plexin-JS] XOR [1, 0] Prediction:', plexinJS.forward([1, 0]).pop()[0].toFixed(4));
            
