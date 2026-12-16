module Zafka
  module APIVersions
    # This should tell you what API versions Zafka supports
    API_KEY = 0x12
    MIN_VERSION = 0
    MAX_VERSION = 4

    def self.handle_request(response_writer, request)
      # write_response_header(response_writer, request)
      write_response_body(response_writer, request)
    end

    # TODO: Handle writing response headers

    # def self.write_response_header(response_writer, request)
      # # https://github.com/codecrafters-io/build-your-own-kafka/blob/main/stage_descriptions/base-02-nv3.md#the-message_size-field
      # message_size = 0x00_00_00_00
      # header = [message_size, request.correlation_id].pack("l>*")
      # response_writer.write(header)
    # end

    def self.write_response_body(client, request)
      # body = { # all INT16 values
        # error_code: 0, # when successful
        # describe_log_dirs_code: 35,
        # min_version: 0,
        # max_version: 4
      # }
      #

      unless (MIN_VERSION..MAX_VERSION).include? request.request_api_version
        client.write([35].pack("s>")) # error_code for incorrect version
        # https://kafka.apache.org/42/design/protocol/#The_Messages_DescribeLogDirs
        return
      end

      client.write([0].pack("s>")) # no error

      # client.write(body.values.pack("s>*"))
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

      min_version = 0
      max_version = 4
      tag_buffer = 0

      apis.each do |api|
        client.write([
          api::API_KEY,
          min_version,
          max_version,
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
