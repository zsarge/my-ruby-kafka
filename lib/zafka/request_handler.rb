module Zafka
  class RequestHandler
    attr_reader :response_writer, :request_reader, :standard_header, :response_header_version

    def initialize(response_writer, request_reader, standard_header)
      @response_writer = response_writer
      @request_reader = request_reader
      @standard_header = standard_header
      @response_header_version = 0
    end

    def handle_request
      raise NotImplementedError, "should be overridden by base class"
    end


  end
end
