module Zafka
  class DescribeTopicPartitions < RequestHandler
    include CommonParsing

    # This should tell you what API versions Zafka supports
    API_KEY = 75
    MIN_VERSION = 0
    MAX_VERSION = 0

    def handle_request
      @response_header_version = 1
      request = read_request_body
      Response::write_response_header_v1(@request_writer, request.header.correlation_id)
      write_response_body
    end

    def read_request_body
      topics = Request::read_compact_array(@request_reader) do
        Request::read_compact_string(@request_reader)
      end
      response_partition_limit = @request_reader.read(4).unpack1('L>')
      cursor = @request_reader.read(1).unpack1('C')
      DescribeTopicPartitionsRequest.new(@standard_header, topics, response_partition_limit, cursor)
    end

    def write_response_body
    end

    Zafka::APIRegistry.register(self)

    private

    DescribeTopicPartitionsRequest = Struct.new(*%i[
      header
      topics
      response_partition_limit
      cursor
    ])
  end
end
