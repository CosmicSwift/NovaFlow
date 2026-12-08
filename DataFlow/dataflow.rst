use std::collections::VecDeque;
use std::sync::mpsc::{self, Receiver, Sender};
use std::thread;
use std::time::{Duration, Instant};

/// Represents a single incoming data packet in NovaFlow
#[derive(Debug, Clone, Copy)]
pub struct DataPacket {
    pub timestamp: Instant,
    pub value: f64,
}

/// Real-time aggregated metrics emitted to the DataFlow UI
#[derive(Debug, Clone, Copy)]
pub struct DataFlowMetrics {
    pub samples_per_sec: f64,
    pub rolling_avg: f64,
    pub min: f64,
    pub max: f64,
    pub total_processed: u64,
}

/// The core crunching engine for DataFlow
pub struct DataFlowEngine {
    window: VecDeque<DataPacket>,
    window_duration: Duration,
    total_processed: u64,
    running_sum: f64,
}

impl DataFlowEngine {
    pub fn new(window_ms: u64) -> Self {
        Self {
            window: VecDeque::with_capacity(10_000),
            window_duration: Duration::from_millis(window_ms),
            total_processed: 0,
            running_sum: 0.0,
        }
    }

    /// Ingests a batch of packets and evicts expired data in O(1) amortized time
    pub fn process_batch(&mut self, batch: &[DataPacket]) -> Option<DataFlowMetrics> {
        let now = Instant::now();

        for &packet in batch {
            self.window.push_back(packet);
            self.running_sum += packet.value;
            self.total_processed += 1;
        }

        // Evict packets outside the rolling time window
        while let Some(&front) = self.window.front() {
            if now.duration_since(front.timestamp) > self.window_duration {
                if let Some(expired) = self.window.pop_front() {
                    self.running_sum -= expired.value;
                }
            } else {
                break;
            }
        }

        if self.window.is_empty() {
            return None;
        }

        let count = self.window.len() as f64;
        let mut min = f64::INFINITY;
        let mut max = f64::NEG_INFINITY;

        for packet in &self.window {
            if packet.value < min { min = packet.value; }
            if packet.value > max { max = packet.value; }
        }

        Some(DataFlowMetrics {
            samples_per_sec: count / self.window_duration.as_secs_f64(),
            rolling_avg: self.running_sum / count,
            min,
            max,
            total_processed: self.total_processed,
        })
    }
}

/// Spawns the DataFlow pipeline and returns a sender handle for NovaFlow producers
pub fn spawn_dataflow_viewer(window_ms: u64) -> Sender<DataPacket> {
    let (tx, rx): (Sender<DataPacket>, Receiver<DataPacket>) = mpsc::channel();

    thread::spawn(move || {
        let mut engine = DataFlowEngine::new(window_ms);
        let mut batch = Vec::with_capacity(1024);

        loop {
            // Block until at least one packet arrives, then drain all pending packets
            match rx.recv() {
                Ok(first) => {
                    batch.push(first);
                    while let Ok(next) = rx.try_recv() {
                        batch.push(next);
                        if batch.len() >= 1024 {
                            break;
                        }
                    }

                    if let Some(metrics) = engine.process_batch(&batch) {
                        // Hook for NovaFlow DataFlow UI renderer
                        println!(
                            "[DataFlow] Rate: {:.1} msg/s | Avg: {:.2} | Min: {:.2} | Max: {:.2} | Total: {}",
                            metrics.samples_per_sec,
                            metrics.rolling_avg,
                            metrics.min,
                            metrics.max,
                            metrics.total_processed
                        );
                    }
                    batch.clear();
                }
                Err(_) => break, // Channel closed, shut down cleanly
            }
        }
    });

    tx
}

fn main() {
    // Initialize DataFlow with a 1000ms (1-second) rolling window
    let stream_tx = spawn_dataflow_viewer(1000);

    // Simulate a high-frequency NovaFlow data source
    for i in 0..5_000 {
        let packet = DataPacket {
            timestamp: Instant::now(),
            value: (i as f64 * 0.05).sin() * 100.0,
        };
        stream_tx.send(packet).unwrap();

        if i % 500 == 0 {
            thread::sleep(Duration::from_millis(50));
        }
    }
                  }
