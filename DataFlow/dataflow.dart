require 'json'

module NovaFlow
  DataPacket = Struct.new(:id, :signal, :route, :fields, :viewer_tag, keyword_init: true)

  class Engine
    def initialize(name)
      @name = name
      @blocks = []
    end

    def attach(&block)
      @blocks << block
      self
    end

    def dispatch(records)
      records.each_with_index.filter_map do |rec, idx|
        pkt = DataPacket.new(id: "NF-#{1000 + idx}", signal: rec[:signal], route: [], fields: rec, viewer_tag: "RAW")
        @blocks.reduce(pkt) { |acc, blk| acc ? blk.call(acc) : nil }
      end
    end
  end
end

engine = NovaFlow::Engine.new("NovaFlow_Core_Pipeline")
  .attach { |p| p.signal.abs.to_s.length == 4 ? (p.route << "NovaDigits"; p) : nil }
  .attach { |p| p.fields[:scaled] = p.signal * 0.25; p.route << "MathOperator"; p }
  .attach { |p| p.fields[:hub] = "SECTOR_BLUE_01"; p.viewer_tag = "VIEWER_READY"; p }

results = engine.dispatch([{ signal: 4096 }, { signal: 72 }, { signal: 8192 }])
results.each { |r| puts "[NovaFlow::DataViewer] #{r.to_h.to_json}" }
