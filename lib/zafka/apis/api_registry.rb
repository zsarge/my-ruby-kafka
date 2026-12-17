module Zafka
  module APIRegistry
    def self.apis
      RequestHandler.subclasses
    end

    # An API must have:
    # - API_KEY:int
    # - handle_request(client, req_header)

    def self.validate!
      apis.each do |api_module|
        %i[API_KEY MIN_VERSION MAX_VERSION].each do |field|
          raise ArgumentError, "All APIs must include #{field}" unless api_module.constants.include? field
        end
        raise ArgumentError, "All APIs must implement handle_request" unless api_module.method_defined? :handle_request
      end
    end

    def self.get_api_by_key(key)
      apis.find{|api| api::API_KEY == key}
    end
  end
end
