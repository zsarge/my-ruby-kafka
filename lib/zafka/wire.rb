require 'stringio'

module Zafka
  module Wire
    # https://github.com/codecrafters-io/build-your-own-kafka/blob/main/stage_descriptions/base-02-nv3.md

    # what we get in the request
    Request = Struct.new(*%i[
      request_api_key
      request_api_version
      correlation_id
      client_id
      TAG_BUFFER
     ])

    def self.write_response(client)
      data = read_full_message(client)
      dbg! [:data, data]
      dbg! [:data_bytes, data.bytes]
      request = read_request_header(StringIO.new(data))
      dbg! [:req_header, request]
      # write_response_header(client, req_header)

      response_writer = StringIO.new
      api = Zafka::APIRegistry.get_api_by_key(request.request_api_key)
      api.handle_request(response_writer, request) # writes to the response_writer

      write_response_header(client, response_writer.size, request)
      client.write(response_writer.string)
    end

    private

    def self.read_full_message(client)
      size = client.read(4).unpack1("N")
      client.read(size)
    end

    def self.write_response_header(client, message_size, request)
      # https://github.com/codecrafters-io/build-your-own-kafka/blob/main/stage_descriptions/base-02-nv3.md#the-message_size-field

      header_size = 4
      header = [message_size + header_size, request.correlation_id].pack("l>2")

      client.write(header)
    end

    def self.read_request_header(client)
      # https://docs.ruby-lang.org/en/3.4/packed_data_rdoc.html
      request_api_key = client.read(2).unpack1('s>')
      request_api_version = client.read(2).unpack1('s>')
      correlation_id = client.read(4).unpack1('l>')
      # client_id = ...
      # TAG_BUFFER = ...
      Request.new(request_api_key, request_api_version, correlation_id)
    end
  end
end
