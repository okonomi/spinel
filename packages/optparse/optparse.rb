# Spinel stub: optparse
#
# Minimal OptionParser implementation for Spinel compilation.
# Supports the subset of OptionParser used by lrama and the in-tree tools:
#   - .on(spec.., desc) { |v| ... }  (2-4 args with block)
#     switch specs:  "-q", "--quiet"
#     value specs:   "-o OUT", "--out OUT", "--out=OUT"
#     a value option accepts "--out=x", "--out x" and "-o x" at parse time
#   - .banner=
#   - .separator(text)
#   - .on_tail(text)
#   - .parse!(argv)  (matched options are consumed; operands stay in argv)
#   - OptionParser::ParseError
#
# Unknown arguments are left in argv rather than raising (CRuby's
# OptionParser raises InvalidOption); a value option whose value is
# missing at the end of argv is consumed without calling its handler.

class OptionParser
  class ParseError
    def initialize(msg)
      @message = msg
    end

    def message
      @message
    end

    def to_s
      @message
    end
  end

  def initialize
    @banner = ""
    @short_flags = []
    @long_flags = []
    @handlers = []
    @expects_value = []
  end

  def banner=(text)
    @banner = text
  end

  def separator(text)
  end

  def on_tail(text)
  end

  def on(a1, a2 = "", a3 = "", a4 = "", &block)
    short = ""
    long = ""
    has_value = false
    specs = [a1, a2, a3, a4]
    k = 0
    while k < specs.length
      s = specs[k]
      if s.length >= 2 && s[0] == "-"
        # a value placeholder ("--out=FILE" / "--out FILE" / "-o FILE")
        # marks the option value-taking; only the flag itself is stored
        eq = s.index("=")
        sp = s.index(" ")
        cut = eq
        cut = sp if !cut || (sp && sp < cut)
        flag = s
        if cut
          flag = s[0, cut]
          has_value = true
        end
        if s[1] == "-"
          long = flag
        else
          short = flag
        end
      end
      k += 1
    end
    @short_flags.push(short)
    @long_flags.push(long)
    @handlers.push(block)
    @expects_value.push(has_value)
  end

  def parse!(argv)
    new_argv = []
    i = 0
    while i < argv.length
      arg = argv[i]
      matched = false
      j = 0
      while j < @handlers.length
        if !matched
          sf = @short_flags[j]
          lf = @long_flags[j]
          if @expects_value[j]
            if (sf != "" && arg == sf) || (lf != "" && arg == lf)
              # "-o VALUE" / "--flag VALUE" form
              i += 1
              if i < argv.length
                @handlers[j].call(argv[i])
              end
              matched = true
            elsif lf != "" && arg.length > lf.length && arg[0, lf.length] == lf && arg[lf.length] == "="
              # "--flag=VALUE" form
              value = arg[(lf.length + 1), (arg.length - lf.length - 1)]
              @handlers[j].call(value)
              matched = true
            end
          elsif arg == sf || arg == lf
            @handlers[j].call(true)
            matched = true
          end
        end
        j += 1
      end
      if !matched
        new_argv.push(arg)
      end
      i += 1
    end
    # replace argv contents with unmatched args
    argv.clear
    k = 0
    while k < new_argv.length
      argv.push(new_argv[k])
      k += 1
    end
  end

  def to_s
    @banner
  end
end
