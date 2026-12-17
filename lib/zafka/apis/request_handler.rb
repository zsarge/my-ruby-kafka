module Zafka
  class RequestHandler
    attr_reader :response_writer, :request_reader, :standard_header

    def initialize(response_writer, request_reader, standard_header)
      @response_writer = response_writer
      @request_reader = request_reader
      @standard_header = standard_header
    end

    def handle_request
      write_response_header_v0
    end

    def read_request_header
      client = @request_reader
      # https://docs.ruby-lang.org/en/3.4/packed_data_rdoc.html
      request_api_key = client.read(2).unpack1('s>')
      request_api_version = client.read(2).unpack1('s>')
      correlation_id = client.read(4).unpack1('l>')
      client_id_length = client.read(2).unpack1('s>')
      client_id = client.read(client_id_length).unpack1('a*')
      tag_buffer = client.read(1).unpack('C') # not used

      RequestHeader.new(request_api_key, request_api_version, correlation_id, client_id)
    end

    def write_response_header_v0(client, message_size, request)
      # https://github.com/codecrafters-io/build-your-own-kafka/blob/main/stage_descriptions/base-02-nv3.md#the-message_size-field

      header_size = 4
      header = [message_size + header_size, request.correlation_id].pack("l>2")

      client.write(header)
    end

    def write_response_header_v1(response_writer, correlation_id)
      write_response_header_v0
      write_tag_buffer(response_writer)
    end
  end
end
