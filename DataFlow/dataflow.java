import com.ms.wfc.core.*;

public class NovaFlowPipeline {
    static class DataPacket {
        String id;
        int signal;
        double scaled;
        String hub;
        boolean valid;

        DataPacket(String id, int signal) {
            this.id = id;
            this.signal = signal;
            this.valid = true;
        }
    }

    public static DataPacket runNovaDigits(DataPacket pkt, int selector) {
        int digits = String.valueOf(Math.abs(pkt.signal)).length();
        if (digits != selector) {
            pkt.valid = false;
        }
        return pkt;
    }

    public static DataPacket runMathAndRoute(DataPacket pkt, double factor, String hub) {
        if (!pkt.valid) return pkt;
        pkt.scaled = pkt.signal * factor;
        pkt.hub = hub;
        return pkt;
    }

    public static void main(String[] args) {
        int[] signals = { 4096, 72, 8192 };
        for (int i = 0; i < signals.length; i++) {
            DataPacket pkt = new DataPacket("NF-" + (1000 + i), signals[i]);
            pkt = runNovaDigits(pkt, 4);
            pkt = runMathAndRoute(pkt, 0.25, "SECTOR_BLUE_01");

            if (pkt.valid) {
                System.out.println("[NovaFlow::DataViewer] ID=" + pkt.id +
                    " | Scaled=" + pkt.scaled + " | Hub=" + pkt.hub);
            }
        }
    }
}
