// Connects to NovaFlow's DataFlow stream and updates the UI
const stream = new WebSocket("ws://127.0.0.1:9001/dataflow");

stream.onmessage = ({ data }) => {
  const { rate, avg, min, max, total } = JSON.parse(data);
  
  requestAnimationFrame(() => {
    document.getElementById("df-rate").textContent = `${rate} msg/s`;
    document.getElementById("df-avg").textContent = avg.toFixed(2);
    document.getElementById("df-range").textContent = `${min} / ${max}`;
    document.getElementById("df-total").textContent = total.toLocaleString();
  });
};
