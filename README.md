
                                    NOVAFLOW
                     High-Velocity Data & Stream Language
                                 Version 1.3.3-stable.5
------------------------------------------------------------

1. OVERVIEW
--------------------------------------------------------------------------------
NovaFlow is a flexible, complex spatial-typed programming language engineered for 
high-throughput data pipelines, concurrent stream processing, and zero-latency 
system execution. Designed with clean syntax and native pipeline operators, 
NovaFlow eliminates boilerplate while maintaining predictable memory safety.

File Extension : .nf


2. KEY FEATURES
--------------------------------------------------------------------------------
- Native Pipeline Operator (|>): Chain data transformations left-to-right.
- Automatic Concurrency: Built-in worker pools and non-blocking channels.
- Zero-Cost Abstractions: Compiles directly to native machine bytecode.
- Deterministic Memory: Region-based memory management without garbage 
  collection pauses.
- Rich Color & Terminal Primitives: Native support for 100-color ANSI/RGB 
  terminal rendering and formatting.


3. QUICK START & SYNTAX EXAMPLES
--------------------------------------------------------------------------------
3.1 Hello World
---------------
fn main() {
    print("Hello World!")
}

3.2 Variables and Types
-----------------------
let count: int = 42
const PI: float = 3.14159
var status: str = "active"

3.3 Data Pipelines
------------------
fn double(x: int) -> int {
    return x * 2
}

fn is_even(x: int) -> bool {
    return x % 2 == 0
}

fn main() {
    let numbers = [1, 2, 3, 4, 5, 6]
    
    let result = numbers
        |> filter(is_even)
        |> map(double)
        |> sum()
        
    print("Pipeline Result: {result}") // Output: 24
}

3.4 Concurrent Streams
----------------------
stream SensorData {
    emit(101.5)
    emit(102.3)
    emit(99.8)
}

fn main() {
    async for reading in SensorData {
        print("Received: {reading}")
    }
}


4. INSTALLATION
--------------------------------------------------------------------------------
4.1 Desktop (Linux / macOS / Windows WSL)
-----------------------------------------
curl -sSf git clone https://github.com/CosmicSwift/NovaFlow/tree/main/NovaFlow-lang/NovaFlow.git | sh

4.2 Mobile (Termux / iSH)
-------------------------
# Termux (Android)
pkg update & pkg install clang make git
git clone https://github.com/CosmicSwift/NovaFlow/tree/main/NovaFlow-lang/NovaFlow.git
cd novaflow && make install

# iSH (iOS)
apk add build-base git
git clone https://github.com/CosmicSwift/NovaFlow/tree/main/NovaFlow-lang/NovaFlow.git
cd novaflow && make install


5. COMPILING & RUNNING
--------------------------------------------------------------------------------
Use the NovaFlow CLI (`.nvfc`) or a standard Makefile to build `.nf` files:

  Compile to executable:   nfc build main.nf -o app
  Run directly:            nfc run main.nf
  Format source code:      nfc fmt main.nf
  Run test suite:          nfc test


6. PROJECT STRUCTURE
--------------------------------------------------------------------------------
my_novaflow_project/
├── novaflow.toml        # Project manifest and dependencies
├── Makefile             # Build automation script
├── src/
│   ├── main.nf          # Application entry point
│   └── pipeline.nf      # Data stream modules
└── tests/
    └── pipeline_test.nf # Unit and stream tests


7. LICENSE
--------------------------------------------------------------------------------
NovaFlow is distributed under the MIT License. See LICENSE.txt for details.
================================================================================
