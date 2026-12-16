module Zafka
  module APIRegistry
    APIs = Set.new

    # An API must have:
    # - API_KEY:int
    # - handle_request(client, req_header)

    def self.register(api_module)
      %i[API_KEY MIN_VERSION MAX_VERSION].each do |field|
        raise ArgumentError, "All APIs must include #{field}" unless api_module.constants.include? field
      end
      raise ArgumentError, "All APIs must implement handle_request" unless api_module.methods.include? :handle_request
      APIs.add(api_module)
    end

    def self.get_api_by_key(key)
      APIs.find{|api| api::API_KEY == key}
    end
  end
end
