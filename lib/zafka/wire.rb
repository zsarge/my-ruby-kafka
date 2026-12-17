require 'stringio'

module Zafka
  module Wire
    # https://github.com/codecrafters-io/build-your-own-kafka/blob/main/stage_descriptions/base-02-nv3.md

    # The standard request header
    RequestHeader = Struct.new(*%i[
      request_api_key
      request_api_version
      correlation_id
      client_id
     ])

    def self.write_response(client)
      data = read_full_message(client)
      request_io = StringIO.new(data)
      request = read_request_header(request_io)

      response_writer = StringIO.new
      api = Zafka::APIRegistry.get_api_by_key(request.request_api_key)
      handler = api.initialize(response_writer, request_io, request) # writes to the response_writer
      api.handle_request

      client.write(response_writer.string)
    end

    private

    def self.read_full_message(client)
      size = client.read(4).unpack1("N")
      client.read(size)
    end
  end
end
