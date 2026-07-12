require "optparse"
# Switch and value options over both spec styles ("-o OUT" / "--out=OUT" /
# "--out OUT"); a value option matches the "--flag=x", "--flag x" and "-o x"
# argv forms, and parse! consumes matched options while operands stay put.
only = ""
quiet = false
out = ""
oracle = ""
opt = OptionParser.new
opt.banner = "usage: demo [options] file"
opt.on("--only=LIST", "run only these") { |v| only = v.to_s }
opt.on("-q", "--quiet", "less output") { quiet = true }
opt.on("-o OUT", "--out=OUT", "output file") { |v| out = v.to_s }
opt.on("--oracle LEG", "oracle leg") { |v| oracle = v.to_s }

argv = ["--only", "a,b", "-q", "app.rb", "--out=x.bin", "extra"]
opt.parse!(argv)
puts only.split(",").inspect
puts quiet
puts out
puts argv.inspect

argv2 = ["-o", "y.bin", "--oracle", "build", "src.rb"]
opt.parse!(argv2)
puts out
puts oracle
puts argv2.inspect
