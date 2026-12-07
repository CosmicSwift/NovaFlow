import Foundation
import Accelerate

// MARK: - NovaFlow Layer Definitions
enum PlexinActivation: String {
    case relu, sigmoid, tanh, linear
}

struct PlexinDenseLayer {
    let inFeatures: Int
    let outFeatures: Int
    let activation: PlexinActivation
    var weights: [Float] // Flattened row-major [inFeatures x outFeatures]
    var biases: [Float]  // [outFeatures]

    init(inFeatures: Int, outFeatures: Int, activation: PlexinActivation) {
        self.inFeatures = inFeatures
        self.outFeatures = outFeatures
        self.activation = activation
        self.weights = (0..<(inFeatures * outFeatures)).map { _ in Float.random(in: -0.3...0.3) }
        self.biases = [Float](repeating: 0.01, count: outFeatures)
    }

    func forward(input: [Float]) -> [Float] {
        precondition(input.count == inFeatures, "Input tensor dimension mismatch.")
        
        var output = [Float](repeating: 0.0, count: outFeatures)
        
        // Hardware-accelerated matrix-vector multiplication: output = input * weights
        vDSP_mmul(
            input, 1,
            weights, 1,
            &output, 1,
            1,                      // M: rows of input
            vDSP_Length(outFeatures), // N: columns of weights
            vDSP_Length(inFeatures)   // P: columns of input / rows of weights
        )
        
        // Vectorized bias addition: output = output + biases
        vDSP_vadd(output, 1, biases, 1, &output, 1, vDSP_Length(outFeatures))
        
        // Apply activation function
        return applyActivation(to: output)
    }

    private func applyActivation(to vector: [Float]) -> [Float] {
        switch activation {
        case .relu:
            var zero: Float = 0.0
            var result = [Float](repeating: 0.0, count: vector.count)
            vDSP_vthres(vector, 1, &zero, &result, 1, vDSP_Length(vector.count))
            return result
            
        case .sigmoid:
            return vector.map { 1.0 / (1.0 + exp(-$0)) }
            
        case .tanh:
            return vector.map { Foundation.tanh($0) }
            
        case .linear:
            return vector
        }
    }
}

// MARK: - Plexin Swift Compiler & Runtime
final class PlexinAppleEngine {
    private(set) var layers: [PlexinDenseLayer] = []
    private(set) var learningRate: Float = 0.01
    private(set) var epochs: Int = 10

    func compile(nfScript: String) {
        layers.removeAll()
        let lines = nfScript
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && !$0.hasPrefix("//") }

        var currentInDim = 4

        for line in lines {
            if line.hasPrefix("config") {
                if let lr = extractFloat(pattern: #"lr=([\d\.]+)"#, from: line) {
                    learningRate = lr
                }
                if let ep = extractInt(pattern: #"epochs=(\d+)"#, from: line) {
                    epochs = ep
                }
            } else if line.hasPrefix("layer dense") {
                if let inDim = extractInt(pattern: #"input=(\d+)"#, from: line) {
                    currentInDim = inDim
                }
                let units = extractInt(pattern: #"units=(\d+)"#, from: line) ?? 16
                let actRaw = extractString(pattern: #"act=(\w+)"#, from: line) ?? "relu"
                let activation = PlexinActivation(rawValue: actRaw) ?? .relu

                let layer = PlexinDenseLayer(
                    inFeatures: currentInDim,
                    outFeatures: units,
                    activation: activation
                )
                layers.append(layer)
                currentInDim = units
            }
        }
    }

    func predict(input: [Float]) -> [Float] {
        var currentTensor = input
        for layer in layers {
            currentTensor = layer.forward(input: currentTensor)
        }
        return currentTensor
    }

    // MARK: - Regex Helpers
    private func extractInt(pattern: String, from text: String) -> Int? {
        guard let str = extractString(pattern: pattern, from: text) else { return nil }
        return Int(str)
    }

    private func extractFloat(pattern: String, from text: String) -> Float? {
        guard let str = extractString(pattern: pattern, from: text) else { return nil }
        return Float(str)
    }

    private func extractString(pattern: String, from text: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              let range = Range(match.range(at: 1), in: text) else {
            return nil
        }
        return String(text[range])
    }
}

// MARK: - Verification Execution
let nfProgram = """
// NovaFlow Apple Silicon Model
config lr=0.01 epochs=15
layer dense(input=4, units=16, act=relu)
layer dense(units=8, act=relu)
layer dense(units=2, act=sigmoid)
"""

let plexinApple = PlexinAppleEngine()
plexinApple.compile(nfScript: nfProgram)

let sampleTensor: [Float] = [0.75, -0.4, 1.2, 0.1]
let output = plexinApple.predict(input: sampleTensor)
print("[Plexin-Swift] Apple Silicon Inference Output: \(output)")
