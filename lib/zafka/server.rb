require "socket"
require "set"
require_relative "apis/api_registry"

# allow us to dynamically add more APIs in a semi-railsy way.
Dir[File.expand_path("apis/*.rb", __dir__)].sort.each do |file|
  require file
end

require_relative 'wire'

module Zafka
  class Server
    def self.run
      server = TCPServer.new(9092)

      loop do
        Thread.start(server.accept) do |client|
          Wire.write_response(client)
          client.close # TODO: do I even need this?
        end
      end
    end
  end
end
