DEBUG = ENV["DEBUG"].nil? ? true : ENV["DEBUG"].casecmp?('true')

def dbg!(*args)
  p [:debug, Time.now.iso8601, *args] if DEBUG
end
