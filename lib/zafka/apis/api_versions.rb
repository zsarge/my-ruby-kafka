module Zafka
  class APIVersions < RequestHandler
    include CommonParsing
    # This should tell you what API versions Zafka supports
    API_KEY = 0x12
    MIN_VERSION = 0
    MAX_VERSION = 4

    def handle_request
      write_response_body
    end

    def write_response_body
      unless (MIN_VERSION..MAX_VERSION).include? @standard_header.request_api_version
        @response_writer.write([35].pack("s>")) # error_code for incorrect version
        # https://kafka.apache.org/42/design/protocol/#The_Messages_DescribeLogDirs
        return
      end

      @response_writer.write([0].pack("s>")) # no error

      write_api_array(@response_writer, @standard_header)

      ms_throttled = 0 # I have not implemented throttling
      @response_writer.write([ms_throttled].pack("L>"))
      Response::write_tag_buffer(@response_writer)
    end

    Zafka::APIRegistry.register(self)

    private

    def write_api_array(client, request)
      apis = Zafka::APIRegistry::APIs
      client.write([apis.size + 1].pack("C"))

      apis.each do |api|
        client.write([
          api::API_KEY,
          api::MIN_VERSION,
          api::MAX_VERSION,
        ].pack("S>*"))
        Response::write_tag_buffer(client)
      end
    end
  end
end
