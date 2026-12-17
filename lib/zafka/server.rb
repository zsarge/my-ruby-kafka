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
      dbg! "server started"

      APIRegistry.validate!

      loop do
        Thread.start(server.accept) do |client|
          loop do
            dbg! "connection accepted"
            Wire.write_response(client)
          end
        rescue EOFError, NoMethodError, Errno::ECONNRESET => e
          dbg! "client closed the connection", e, e.backtrace
        ensure
          client.close
        end
      end
    end
  end
end
