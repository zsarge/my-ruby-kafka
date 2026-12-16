module Zafka
  module APIRegistry
    APIs = Set.new

    # An API must have:
    # - API_KEY:int
    # - handle_request(client, req_header)

    def self.register(api_module)
      raise ArgumentError, "All APIs must include API_KEY" unless api_module.constants.include? :API_KEY
      raise ArgumentError, "All APIs must include MIN_VERSION" unless api_module.constants.include? :MIN_VERSION
      raise ArgumentError, "All APIs must include MAX_VERSION" unless api_module.constants.include? :MAX_VERSION
      raise ArgumentError, "All APIs must implement handle_request" unless api_module.methods.include? :handle_request
      APIs.add(api_module)
    end

    def self.get_api_by_key(key)
      APIs.find{|api| api::API_KEY == key}
    end
  end
end
