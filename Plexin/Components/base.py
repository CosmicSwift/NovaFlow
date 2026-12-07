import re
import numpy as np
import tensorflow as tf
from tensorflow.keras import layers, models, optimizers

class PlexinTensorFlowBuilder:
    def __init__(self, nf_source: str):
        self.nf_source = nf_source
        self.config = {"lr": 0.001, "epochs": 10, "batch_size": 32}
        self.layer_specs = []
        self.model = None

    def parse_novaflow(self):
        lines = [line.strip() for line in self.nf_source.strip().splitlines() if line.strip() and not line.startswith("//")]
        for line in lines:
            if line.startswith("config"):
                params = re.findall(r"(\w+)=([\d\.]+)", line)
                for k, v in params:
                    self.config[k] = float(v) if "." in v else int(v)
            elif line.startswith("layer"):
                match = re.match(r"layer\s+(\w+)\((.*?)\)", line)
                if match:
                    l_type, args_str = match.groups()
                    args = dict(re.findall(r"(\w+)=([\w\.]+)", args_str))
                    self.layer_specs.append((l_type, args))

    def build(self) -> tf.keras.Model:
        self.parse_novaflow()
        model = models.Sequential(name="Plexin_NovaFlow_Net")
        
        for idx, (l_type, args) in enumerate(self.layer_specs):
            if l_type == "dense":
                units = int(args.get("units", 32))
                activation = args.get("act", "relu")
                if idx == 0 and "input" in args:
                    input_dim = int(args["input"])
                    model.add(layers.Input(shape=(input_dim,)))
                model.add(layers.Dense(units, activation=activation))
            elif l_type == "dropout":
                rate = float(args.get("rate", 0.2))
                model.add(layers.Dropout(rate))

        opt = optimizers.Adam(learning_rate=self.config["lr"])
        model.compile(optimizer=opt, loss="binary_crossentropy", metrics=["accuracy"])
        self.model = model
        return model

    def train_and_verify(self):
        if not self.model:
            self.build()
        
        input_dim = self.model.input_shape[-1]
        X_train = np.random.randn(256, input_dim).astype(np.float32)
        y_train = (np.sum(X_train, axis=1) > 0).astype(np.float32)

        print(f"[Plexin-TF] Training NovaFlow model for {self.config['epochs']} epochs...")
        history = self.model.fit(
            X_train, y_train,
            epochs=int(self.config["epochs"]),
            batch_size=int(self.config["batch_size"]),
            verbose=0
        )
        final_acc = history.history["accuracy"][-1]
        print(f"[Plexin-TF] Build & Train Complete | Final Accuracy: {final_acc:.4f}")
        return self.model


if __name__ == "__main__":
    novaflow_script = """
    // NovaFlow Plexin Neural Definition
    config lr=0.005 epochs=15 batch_size=32
    layer dense(input=8, units=32, act=relu)
    layer dropout(rate=0.1)
    layer dense(units=16, act=relu)
    layer dense(units=1, act=sigmoid)
    """
    plexin = PlexinTensorFlowBuilder(novaflow_script)
    plexin.train_and_verify()
      
