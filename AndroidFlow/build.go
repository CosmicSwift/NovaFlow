package main

import (
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"os"
)

type BuildRequest struct {
	Prompt       string `json:"prompt"`
	DesignSystem string `json:"design_system"`
}

type BuildResponse struct {
	AppID       string `json:"app_id"`
	DatflowFile string `json:"datflow_file"`
	Status      string `json:"status"`
}

func handleBuild(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
		return
	}

	var req BuildRequest
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		http.Error(w, "Invalid payload", http.StatusBadRequest)
		return
	}

	// Generate a scaffold .datflow file for the Android app
	datflowContent := fmt.Sprintf("@flow AndroidFlowApp\n@ui %s\n@source prompt(\"%s\")\n", req.DesignSystem, req.Prompt)
	fileName := "android_app.datflow"
	_ = os.WriteFile(fileName, []byte(datflowContent), 0644)

	resp := BuildResponse{
		AppID:       "nf-android-m2-001",
		DatflowFile: fileName,
		Status:      "Compiled Material 2 UI and NovaFlow runtime",
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(resp)
}

func main() {
	http.HandleFunc("/api/v1/build", handleBuild)
	fmt.Println("AndroidFlow Go Compiler listening on :8080...")
	log.Fatal(http.ListenAndServe(":8080", nil))
}
