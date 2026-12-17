module Zafka
  module DescribeTopicPartitions
    # This should tell you what API versions Zafka supports
    API_KEY = 75
    MIN_VERSION = 0
    MAX_VERSION = 0

    def self.handle_request(response_writer, request)
      write_response_body(response_writer, request)
    end

    def self.write_response_body(client, request)
      raise NotImplementedError
    end

    Zafka::APIRegistry.register(self)
  end
end
