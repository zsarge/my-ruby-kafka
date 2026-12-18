module Zafka
  module CommonParsing
    module Request
      module_function

      def read_compact_array(client)
        array_length = read_length(client)
        results = []
        array_length.times do
          results << yield
        end
        results
      end

      def read_compact_string(client)
        str_length = read_length(client)
        str = client.read(str_length).unpack1('a*')
        skip_topic_tag_buffer(client)
        str
      end

      def skip_topic_tag_buffer(client)
        client.read(1).unpack1('C')
      end

      def read_length(client)
        client.read(1).unpack1('C') - 1
      end
    end

    module Response
      module_function

      def write_compact_array(response_writer, arr)
        write_length(response_writer, arr.size)
        arr.each do |ele|
          yield response_writer, ele # caller is responsible to describe how to write each element
        end
      end

      MAPPINGS = {
        byte:          "C",
        unsigned_char: "C",
        uint16:        "S>",
        uint32:        "L>",
        uint64:        "Q>",
        uintptr:       "J>",
        signed_char:   "c",
        int16:         "s>",
        int32:         "l>",
        int64:         "q>",
        intptr:        "j>"
      }

      MAPPINGS.each do |name, packing_code|
        define_method("write_#{name}") do |response_writer, value|
          response_writer.write([value].pack(packing_code))
        end
      end

      def write_compact_string(response_writer, str)
        write_length(response_writer, str.size)
        response_writer.write(str) # ruby strs are already utf-8
        write_tag_buffer(response_writer)
      end

      def write_uuid(response_writer, uuid_str)
        bytes = uuid_str.gsub('-','').chars.map(&:to_i).pack('C*')
        response_writer.write(bytes)
      end

      def write_tag_buffer(response_writer)
        response_writer.write([0x00].pack('C'))
      end

      def write_length(response_writer, varint)
        write_varint(response_writer, varint + 1) # encoded as length+1
      end

      def write_varint(response_writer, varint)
        response_writer.write([varint].pack('C'))
      end
    end
  end
end
