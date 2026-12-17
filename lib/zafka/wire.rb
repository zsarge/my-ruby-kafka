require 'stringio'

module Zafka
  module Wire
    # https://github.com/codecrafters-io/build-your-own-kafka/blob/main/stage_descriptions/base-02-nv3.md
    include CommonParsing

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
      handler = api.new(response_writer, request_io, request) # writes to the response_writer
      handler.handle_request

      write_response_header(handler, client, response_writer.size, request)
      client.write(response_writer.string)
    end

    private

    def self.read_request_header(client)
      # https://docs.ruby-lang.org/en/3.4/packed_data_rdoc.html
      request_api_key = client.read(2).unpack1('s>')
      request_api_version = client.read(2).unpack1('s>')
      correlation_id = client.read(4).unpack1('l>')
      client_id_length = client.read(2).unpack1('s>')
      client_id = client.read(client_id_length).unpack1('a*')
      tag_buffer = client.read(1).unpack('C') # not used

      RequestHeader.new(request_api_key, request_api_version, correlation_id, client_id)
    end

    def self.write_response_header(handler, client, message_size, request)
      case handler.response_header_version
      when 0
        write_response_header_v0(client, message_size, request)
      when 1
        write_response_header_v1(client, message_size, request)
      else
        raise ArgumentError, "invalid state"
      end
    end

    def self.write_response_header_v0(client, message_size, request)
      # https://github.com/codecrafters-io/build-your-own-kafka/blob/main/stage_descriptions/base-02-nv3.md#the-message_size-field

      header_size = 4
      header = [message_size + header_size, request.correlation_id].pack("l>2")

      client.write(header)
    end

    def self.write_response_header_v1(client, message_size, request)
      header_size = 5
      client.write([message_size + header_size, request.correlation_id].pack("l>2"))
      Response::write_tag_buffer(client)
    end

    def self.read_full_message(client)
      size = client.read(4).unpack1("N")
      client.read(size)
    end
  end
end
