module Zafka
  module APIVersions
    # This should tell you what API versions Zafka supports
    API_KEY = 0x12
    MIN_VERSION = 0
    MAX_VERSION = 4

    def self.handle_request(response_writer, request_reader, standard_header)
      write_response_body(response_writer, standard_header)
    end


    def self.write_response_body(client, request)
      unless (MIN_VERSION..MAX_VERSION).include? request.request_api_version
        client.write([35].pack("s>")) # error_code for incorrect version
        # https://kafka.apache.org/42/design/protocol/#The_Messages_DescribeLogDirs
        return
      end

      client.write([0].pack("s>")) # no error

      write_api_array(client, request)

      ms_throttled = 0 # I have not implemented throttling
      client.write([ms_throttled].pack("L>"))
      write_tag_buffer(client)
    end

    Zafka::APIRegistry.register(self)

    private

    def self.write_api_array(client, request)
      apis = Zafka::APIRegistry::APIs
      client.write([apis.size + 1].pack("C"))

      apis.each do |api|
        client.write([
          api::API_KEY,
          api::MIN_VERSION,
          api::MAX_VERSION,
        ].pack("S>*"))
        write_tag_buffer(client)
      end
    end

    def self.write_tag_buffer(response_writer)
      tag_buffer = 0
      response_writer.write([tag_buffer].pack('C'))
    end
  end
end
