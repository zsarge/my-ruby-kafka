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
        dbg! __FILE__, __LINE__
        str_length = read_length(client)
        dbg! __FILE__, __LINE__, :str_length, str_length
        str = client.read(str_length).unpack1('a*')
        dbg! __FILE__, __LINE__, :str, str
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


      def write_tag_buffer(response_writer)
        response_writer.write([0x00].pack('C'))
      end
    end
  end
end
