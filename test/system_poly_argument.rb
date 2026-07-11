# system()'s argv must unbox a poly-typed argument to const char *, and
# raise TypeError (not silently stringify) when it isn't actually a String.

x = "x"
x = 1 if false
system("ruby", "-e", "puts ARGV[0]", x)

y = 1
y = "y" if false
begin
  system("ruby", "-e", "puts ARGV[0]", y)
  puts "BUG: no raise"
rescue TypeError => e
  puts "TypeError: " + e.message
end
