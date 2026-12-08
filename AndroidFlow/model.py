import torch
import torch.nn as nn

class AndroidFlowGenerator(nn.Module):
    def __init__(self, vocab_size: int, embed_dim: int, hidden_dim: int, num_m2_widgets: int):
        super().__init__()
        self.embedding = nn.Embedding(vocab_size, embed_dim)
        self.encoder = nn.LSTM(embed_dim, hidden_dim, batch_first=True)
        self.m2_layout_head = nn.Linear(hidden_dim, num_m2_widgets)
        self.datflow_head = nn.Linear(hidden_dim, 64)

    def forward(self, prompt_tokens: torch.Tensor):
        embedded = self.embedding(prompt_tokens)
        _, (hidden, _) = self.encoder(embedded)
        context = hidden.squeeze(0)
        
        widget_logits = self.m2_layout_head(context)
        datflow_vector = torch.tanh(self.datflow_head(context))
        return widget_logits, datflow_vector

if __name__ == "__main__":
    model = AndroidFlowGenerator(vocab_size=5000, embed_dim=128, hidden_dim=256, num_m2_widgets=12)
    sample_prompt = torch.randint(0, 5000, (1, 10))
    widgets, flow_graph = model(sample_prompt)
    print(f"Predicted Material 2 Widget Logits: {widgets.shape}")
    print(f"Generated NovaFlow Binding Vector: {flow_graph.shape}")
  
