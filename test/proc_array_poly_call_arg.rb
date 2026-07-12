# A proc stored in a container (a poly array element, an ivar array) is
# type-erased at its `.call` site, so the argument must be published to the
# boxed side-channel the callee's poly parameter reads back. A raw mrb_int
# argument list left the channel stale and the handler saw garbage (the
# optparse handler-value bug).
handlers = []
x = ""
handlers.push(proc { |v| x = v })
handlers[0].call("hello")
puts x

handlers.clear
y = ""
handlers.push(proc { |a, b| y = a.to_s + ":" + b.to_s })
handlers[0].call("n", 42)
puts y

class Holder
  def initialize
    @cb = []
  end
  def on(&blk)
    @cb.push(blk)
  end
  def fire(v)
    @cb[0].call(v)
  end
end
hold = Holder.new
got = ""
hold.on { |v| got = v.to_s }
hold.fire("ivar-array")
puts got
