#include <iostream>
#include <vector>
#include <string>
#include <sstream>
#include <cmath>
#include <random>
#include <regex>

struct DenseLayer {
    int in_features;
    int out_features;
    std::string activation;
    std::vector<std::vector<double>> weights;
    std::vector<double> biases;

    DenseLayer(int in_f, int out_f, const std::string& act)
        : in_features(in_f), out_features(out_f), activation(act) {
        std::mt19937 gen(42);
        std::uniform_real_distribution<double> dist(-0.3, 0.3);
        weights.resize(in_f, std::vector<double>(out_f));
        biases.resize(out_f, 0.01);
        for (int i = 0; i < in_f; ++i)
            for (int j = 0; j < out_f; ++j)
                weights[i][j] = dist(gen);
    }

    double apply_activation(double x) const {
        if (activation == "relu") return x > 0.0 ? x : 0.0;
        if (activation == "sigmoid") return 1.0 / (1.0 + std::exp(-x));
        return x;
    }

    std::vector<double> forward(const std::vector<double>& input) const {
        std::vector<double> output(out_features, 0.0);
        for (int j = 0; j < out_features; ++j) {
            double sum = biases[j];
            for (int i = 0; i < in_features; ++i) {
                sum += input[i] * weights[i][j];
            }
            output[j] = apply_activation(sum);
        }
        return output;
    }
};

class PlexinCppEngine {
private:
    std::vector<DenseLayer> layers;

public:
    void parse_and_build(const std::string& nf_script) {
        std::istringstream stream(nf_script);
        std::string line;
        std::regex layer_regex(R"(layer\s+dense\(.*units=(\d+).*act=(\w+)\))");
        std::regex input_regex(R"(input=(\d+))");
        int current_in = 4;

        while (std::getline(stream, line)) {
            std::smatch match;
            if (std::regex_search(line, match, layer_regex)) {
                std::smatch in_match;
                if (std::regex_search(line, in_match, input_regex)) {
                    current_in = std::stoi(in_match[1]);
                }
                int units = std::stoi(match[1]);
                std::string act = match[2];
                layers.emplace_back(current_in, units, act);
                current_in = units;
            }
        }
    }

    std::vector<double> predict(const std::vector<double>& input) const {
        std::vector<double> current = input;
        for (const auto& layer : layers) {
            current = layer.forward(current);
        }
        return current;
    }
};

int main() {
    std::string nf_code =
        "config lr=0.01 epochs=20\n"
        "layer dense(input=4, units=6, act=relu)\n"
        "layer dense(units=2, act=sigmoid)\n";

    PlexinCppEngine plexin;
    plexin.parse_and_build(nf_code);

    std::vector<double> test_tensor = {1.0, -0.5, 0.25, 0.9};
    std::vector<double> result = plexin.predict(test_tensor);

    std::cout << "[Plexin-C++] Output Tensor: [ ";
    for (double val : result) std::cout << val << " ";
    std::cout << "]\n";

    return 0;
}
