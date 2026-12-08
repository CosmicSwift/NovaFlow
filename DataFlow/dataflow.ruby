require "json"

module NovaFlow
  alias Value = String | Int64 | Float64 | Bool
  alias Record = Hash(String, Value)

  struct DataPacket
    getter id : String
    getter origin : String
    getter route : Array(String)
    getter fields : Record
    getter viewer_tag : String

    def initialize(@id : String, @origin : String, @fields : Record, @route = [] of String, @viewer_tag = "RAW")
    end

    def advance(node_name : String, new_fields : Record, tag : String = @viewer_tag) : DataPacket
      DataPacket.new(@id, @origin, new_fields, @route + [node_name], tag)
    end

    def to_viewer_json : String
      {
        "packet_id" => @id,
        "origin"    => @origin,
        "route"     => @route,
        "viewer"    => @viewer_tag,
        "fields"    => @fields,
      }.to_json
    end
  end

  abstract class FlowBlock
    getter name : String
    getter category : String

    def initialize(@name : String, @category : String)
    end

    abstract def execute(packet : DataPacket) : DataPacket?
  end

  class NovaDigitsBlock < FlowBlock
    def initialize(name : String, @target_field : String, @selector : Int32)
      super(name, "NovaDigits")
      raise ArgumentError.new("Selector must be 1..100") unless (1..100).includes?(@selector)
    end

    def execute(packet : DataPacket) : DataPacket?
      raw = packet.fields[@target_field]?
      return nil unless raw.is_a?(Int64)
      digits = raw.abs.to_s.size
      return nil unless digits == @selector
      updated = packet.fields.merge({"digit_count" => digits.to_i64})
      packet.advance(@name, updated, "DIGITS_MATCH")
    end
  end

  class MathOperatorBlock < FlowBlock
    def initialize(name : String, @field : String, @op : Symbol, @operand : Float64)
      super(name, "MathOperator")
    end

    def execute(packet : DataPacket) : DataPacket?
      val = packet.fields[@field]?
      num = case val
            when Int64   then val.to_f64
            when Float64 then val
            else              return nil
            end
      res = case @op
            when :add then num + @operand
            when :sub then num - @operand
            when :mul then num * @operand
            when :div then @operand == 0.0 ? 0.0 : num / @operand
            else           num
            end
      packet.advance(@name, packet.fields.merge({"#{@field}_calc" => res}), "MATH_OK")
    end
  end

  class PathfinderBlock < FlowBlock
    def initialize(name : String, @hub : String)
      super(name, "NovaMazes")
    end

    def execute(packet : DataPacket) : DataPacket?
      cost = (packet.route.size + 1) * 10_i64
      updated = packet.fields.merge({"maze_hub" => @hub, "path_cost" => cost})
      packet.advance(@name, updated, "ROUTED")
    end
  end

  class DataViewerSink < FlowBlock
    getter frames : Array(String)

    def initialize(name : String)
      super(name, "DataViewer")
      @frames = [] of String
    end

    def execute(packet : DataPacket) : DataPacket?
      finalized = packet.advance(@name, packet.fields, "VIEWER_READY")
      frame = finalized.to_viewer_json
      @frames << frame
      puts "[NovaFlow::DataViewer] #{frame}"
      finalized
    end
  end

  class Engine
    def initialize(@workflow_name : String)
      @blocks = [] of FlowBlock
    end

    def attach(block : FlowBlock) : self
      @blocks << block
      self
    end

    def dispatch(inputs : Array(Record)) : Array(DataPacket)
      puts "=== NovaFlow Engine Boot: #{@workflow_name} ==="
      head = Channel(DataPacket).new(32)

      spawn do
        inputs.each_with_index do |row, i|
          head.send(DataPacket.new("NF-#{1000 + i}", @workflow_name, row))
        end
        head.close
      end

      @blocks.each do |block|
        tail = Channel(DataPacket).new(32)
        spawn do
          while pkt = head.receive?
            out_pkt = block.execute(pkt)
            tail.send(out_pkt) if out_pkt
          end
          tail.close
        end
        head = tail
      end

      output = [] of DataPacket
      while done = head.receive?
        output << done
      end
      puts "=== NovaFlow Completed: #{output.size} packets rendered ==="
      output
    end
  end
end

samples = [
  {"signal" => 4096_i64, "motion" => "blue"} of String => NovaFlow::Value,
  {"signal" => 72_i64, "motion" => "blue"} of String => NovaFlow::Value,
  {"signal" => 8192_i64, "motion" => "blue"} of String => NovaFlow::Value,
]

viewer = NovaFlow::DataViewerSink.new("primary_viewer")
flow = NovaFlow::Engine.new("NovaFlow_Core_Pipeline")
  .attach(NovaFlow::NovaDigitsBlock.new("selector_4d", "signal", 4))
  .attach(NovaFlow::MathOperatorBlock.new("scale_signal", "signal", :mul, 0.25))
  .attach(NovaFlow::PathfinderBlock.new("maze_router", "SECTOR_BLUE_01"))
  .attach(viewer)

flow.dispatch(samples)
