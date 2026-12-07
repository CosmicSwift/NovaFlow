#include <core.p4>
#include <v1model.p4>

header nf_code_t { bit<16> magic; bit<16> inst; }
struct headers { nf_code_t nf; }
struct metadata { }

parser MyParser(packet_in pkt, out headers hdr, inout metadata meta, inout standard_metadata_t smeta) {
    state start { pkt.extract(hdr.nf); transition accept; }
}

control MyIngress(inout headers hdr, inout metadata meta, inout standard_metadata_t smeta) {
    // Calculate matching modified NovaFlow instruction
    action rewrite_nf(bit<16> xor_mask) {
        hdr.nf.inst = hdr.nf.inst ^ xor_mask;
    }

    table nf_matcher {
        key = { hdr.nf.inst : exact; }
        actions = { rewrite_nf; NoAction; }
        default_action = NoAction();
    }

    apply {
        if (hdr.nf.magic == 0x4E46) { // "NF" header check
            nf_matcher.apply();       // Modified before egress/execution
        }
    }
}
