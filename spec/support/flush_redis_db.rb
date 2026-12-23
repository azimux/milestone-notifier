RSpec.configure do |c|
  c.before do
    Resque.redis.redis.flushdb
  end
end
