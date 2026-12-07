package cosmai

// Engine defines the provider-independent interface used by CosmAI.
type Engine interface {
	Generate(prompt, language, context string) (string, error)
}

// Result represents a generated code response.
type Result struct {
	Code     string `json:"code"`
	Language string `json:"language"`
}
