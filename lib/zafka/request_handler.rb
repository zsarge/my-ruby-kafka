module Zafka
  class RequestHandler
    # subclasses are automatically registered by APIRegistry
    attr_reader :response_writer, :request_reader, :standard_header, :response_header_version

    def initialize(response_writer, request_reader, standard_header)
      @response_writer = response_writer
      @request_reader = request_reader
      @standard_header = standard_header
      @response_header_version = 0
    end

    def handle_request
      raise NotImplementedError, "should be overridden by subclass"
    end
  end
end
