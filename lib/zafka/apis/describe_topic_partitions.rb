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
      write_response_body request
    end

    def read_request_body
      topics = Request::read_compact_array(@request_reader) do
        Request::read_compact_string(@request_reader)
      end
      response_partition_limit = @request_reader.read(4).unpack1('L>')
      cursor = @request_reader.read(1).unpack1('C')
      DescribeTopicPartitionsRequest.new(@standard_header, topics, response_partition_limit, cursor)
    end

    def get_unknown_topic(request)
      throttle_time = 0 # not implemented
      next_cursor = -1
      # We're supposed to return the topics with some rules applied
      # https://github.com/codecrafters-io/build-your-own-kafka/blob/main/stage_descriptions/listing-partitions-02-vt6.md
      enriched_topics = request.topics.map do |topic_name|
        TopicElement.new(
          error_code: 3,
          topic_name: topic_name,
          topic_id: "00000000-0000-0000-0000-000000000000",
          is_internal: false,
          partitions_array: [],
          topic_authorized_operations: 0x00000df8
        )
      end
      DescribeTopicPartitionsResponse.new(
        throttle_time,
        enriched_topics,
        next_cursor
      )
    end

    def write_response_body(request)
      response = get_unknown_topic(request)

      Response::write_int32(@response_writer, response.throttle_time)
      Response::write_compact_array(@response_writer, response.topics) do |response_writer, topic|
        topic.write(response_writer)
      end
      Response::write_byte(@response_writer, response.next_cursor)
      Response::write_tag_buffer(@response_writer)
    end

    private

    DescribeTopicPartitionsRequest = Struct.new(*%i[
      header
      topics
      response_partition_limit
      cursor
    ])

    DescribeTopicPartitionsResponse = Struct.new(*%i[
       throttle_time
       topics
       next_cursor
    ])

    TopicElement = Struct.new(*%i[
      error_code
      topic_name
      topic_id
      is_internal
      partitions_array
      topic_authorized_operations
    ]) do
      def write(w)
        Response::write_int16(w, error_code)
        Response::write_compact_string(w, topic_name)
        Response::write_uuid(w, topic_id)
        Response::write_byte(w, is_internal ? 1 : 0)
        # ignore partitions array at this time
        Response::write_compact_array(w,  partitions_array) do |client, ele|
          raise NotImplementedError
        end
        Response::write_uint32(w, topic_authorized_operations)
        Response::write_tag_buffer(w)
      end
    end
  end
end
