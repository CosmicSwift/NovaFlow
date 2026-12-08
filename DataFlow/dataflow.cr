require "json"

module NovaFlow
  alias Payload = Hash(String, String | Int64 | Float64 | Bool)

  struct Packet
    getter id : String
    getter stage : String
    getter data : Payload
    getter timestamp : Time

    def initialize(@id : String, @stage : String, @data : Payload)
      @timestamp = Time.utc
    end

    def with_stage(next_stage : String, updated : Payload) : Packet
      Packet.new(@id, next_stage, updated)
    end
  end

  abstract class Node
    getter name : String

    def initialize(@name : String)
    end

    abstract def process(packet : Packet) : Packet?
  end

  class SourceNode < Node
    def initialize(name : String, @records : Array(Payload))
      super(name)
    end

    def emit(output : Channel(Packet))
      spawn do
        @records.each_with_index do |record, idx|
          packet = Packet.new("nf-#{idx + 1}", @name, record)
          output.send(packet)
          Fiber.yield
        end
        output.close
      end
    end

    def process(packet : Packet) : Packet?
      packet
    end
  end

  class FilterNode < Node
    def initialize(name : String, &@predicate : Payload -> Bool)
      super(name)
    end

    def process(packet : Packet) : Packet?
      return nil unless @predicate.call(packet.data)
      packet.with_stage(@name, packet.data)
    end
  end

  class TransformNode < Node
    def initialize(name : String, &@mapper : Payload -> Payload)
      super(name)
    end

    def process(packet : Packet) : Packet?
      transformed = @mapper.call(packet.data)
      packet.with_stage(@name, transformed)
    end
  end

  class SinkNode < Node
    getter processed : Array(Packet)

    def initialize(name : String)
      super(name)
      @processed = [] of Packet
    end

    def process(packet : Packet) : Packet?
      final_packet = packet.with_stage(@name, packet.data)
      @processed << final_packet
      puts "[#{@name}] Packet #{final_packet.id} -> #{final_packet.data.to_json}"
      final_packet
    end
  end

  class Pipeline
    getter nodes : Array(Node)

    def initialize(@name : String)
      @nodes = [] of Node
    end

    def add(node : Node) : self
      @nodes << node
      self
    end

    def run(source : SourceNode) : Array(Packet)
      puts "Starting NovaFlow pipeline: #{@name}"
      current_channel = Channel(Packet).new(16)
      source.emit(current_channel)

      @nodes.each do |node|
        next_channel = Channel(Packet).new(16)
        spawn do
          while packet = current_channel.receive?
            result = node.process(packet)
            next_channel.send(result) if result
          end
          next_channel.close
        end
        current_channel = next_channel
      end

      results = [] of Packet
      while final_packet = current_channel.receive?
        results << final_packet
      end
      puts "Completed NovaFlow pipeline: #{@name} (#{results.size} packets)"
      results
    end
  end
end

records = [
  {"metric" => "cpu", "value" => 82_i64, "active" => true} of String => String | Int64 | Float64 | Bool,
  {"metric" => "mem", "value" => 41_i64, "active" => true} of String => String | Int64 | Float64 | Bool,
  {"metric" => "disk", "value" => 95_i64, "active" => false} of String => String | Int64 | Float64 | Bool,
  {"metric" => "net", "value" => 67_i64, "active" => true} of String => String | Int64 | Float64 | Bool,
]

source = NovaFlow::SourceNode.new("ingest", records)
filter = NovaFlow::FilterNode.new("active_only") { |data| data["active"] == true }
enrich = NovaFlow::TransformNode.new("classify") do |data|
  val = data["value"].as(Int64)
  status = val >= 75 ? "critical" : "normal"
  data.merge({"status" => status})
end
sink = NovaFlow::SinkNode.new("stdout_sink")

pipeline = NovaFlow::Pipeline.new("telemetry_flow")
  .add(filter)
  .add(enrich)
  .add(sink)

pipeline.run(source)
