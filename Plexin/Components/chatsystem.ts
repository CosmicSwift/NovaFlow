type ActivationType = 'relu' | 'sigmoid' | 'tanh' | 'linear';

interface LayerNode {
  type: 'dense' | 'dropout';
  units?: number;
  inputDim?: number;
  activation?: ActivationType;
  rate?: number;
}

interface NovaFlowGraph {
  learningRate: number;
  epochs: number;
  layers: LayerNode[];
}

class PlexinTSBuilder {
  private graph: NovaFlowGraph = { learningRate: 0.01, epochs: 10, layers: [] };
  private weights: number[][][] = [];
  private biases: number[][] = [];

  constructor(private nfCode: string) {}

  public compile(): void {
    const lines = this.nfCode
      .split('\n')
      .map((l) => l.trim())
      .filter((l) => l.length > 0 && !l.startsWith('//'));

    for (const line of lines) {
      if (line.startsWith('config')) {
        const lrMatch = line.match(/lr=([\d.]+)/);
        const epMatch = line.match(/epochs=(\d+)/);
        if (lrMatch) this.graph.learningRate = parseFloat(lrMatch[1]);
        if (epMatch) this.graph.epochs = parseInt(epMatch[1], 10);
      } else if (line.startsWith('layer dense')) {
        const inputMatch = line.match(/input=(\d+)/);
        const unitsMatch = line.match(/units=(\d+)/);
        const actMatch = line.match(/act=(\w+)/);
        this.graph.layers.push({
          type: 'dense',
          inputDim: inputMatch ? parseInt(inputMatch[1], 10) : undefined,
          units: unitsMatch ? parseInt(unitsMatch[1], 10) : 16,
          activation: (actMatch ? actMatch[1] : 'relu') as ActivationType,
        });
      }
    }
    this.initializeParameters();
  }

  private initializeParameters(): void {
    let currentDim = this.graph.layers[0]?.inputDim ?? 4;
    for (const layer of this.graph.layers) {
      if (layer.type === 'dense' && layer.units) {
        const wMatrix: number[][] = Array.from({ length: currentDim }, () =>
          Array.from({ length: layer.units! }, () => (Math.random() - 0.5) * 0.4)
        );
        const bVec: number[] = new Array(layer.units).fill(0.01);
        this.weights.push(wMatrix);
        this.biases.push(bVec);
        currentDim = layer.units;
      }
    }
  }

  private activate(val: number, type: ActivationType): number {
    switch (type) {
      case 'relu':
        return Math.max(0, val);
      case 'sigmoid':
        return 1 / (1 + Math.exp(-val));
      case 'tanh':
        return Math.tanh(val);
      default:
        return val;
    }
  }

  public forward(input: number[]): number[] {
    let current = [...input];
    this.graph.layers.forEach((layer, idx) => {
      if (layer.type === 'dense' && layer.units) {
        const W = this.weights[idx];
        const b = this.biases[idx];
        const next: number[] = new Array(layer.units).fill(0);
        for (let j = 0; j < layer.units; j++) {
          let sum = b[j];
          for (let i = 0; i < current.length; i++) {
            sum += current[i] * W[i][j];
          }
          next[j] = this.activate(sum, layer.activation || 'relu');
        }
        current = next;
      }
    });
    return current;
  }
}

// Verification Execution
const nfSource = `
config lr=0.01 epochs=5
layer dense(input=4, units=8, act=relu)
layer dense(units=1, act=sigmoid)
`;

const plexinTS = new PlexinTSBuilder(nfSource);
plexinTS.compile();
const sampleInput = [0.5, -1.2, 0.8, 0.3];
console.log('[Plexin-TS] Inference Output:', plexinTS.forward(sampleInput));
                                               
