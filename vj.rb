#!/usr/bin/env ruby
# Terminal VJ runner: receives OSC from Sonic Pi and drives a swappable visual style.
#   ruby vj.rb [style]      # style = file name in styles/ (default: gem_spin); Ctrl-C to quit
#   VJ_PORT=4561 VJ_DEBUG=1 ruby vj.rb gem
#   VJ_LOG=/tmp/vj.log ruby vj.rb storm   # timing stats once a second, to find out why frames stutter
#
# A style is a class inheriting VJ::Style, in styles/<name>.rb:
#   setup            (re)allocate buffers; @w/@h = terminal columns/rows (called again on resize)
#   on_event(addr, args)   addr like "/kick", args = numbers sent by osc_send (args[0] is usually velocity)
#   update           advance one frame of state
#   render           return the whole frame as an ANSI string (position every row with \e[row;1H)
# Pixel styles: @pw, @ph = VJ.pixel_grid(w, h), fill a pw*ph array of [r,g,b], return VJ.pixels(pix, @pw, @ph).
require 'io/console'
require 'socket'
require_relative 'lib/glitch'

# The JIT roughly halves frame time for the per-pixel styles.
RubyVM::YJIT.enable if defined?(RubyVM::YJIT) && RubyVM::YJIT.respond_to?(:enable) && !RubyVM::YJIT.enabled?

module VJ
  FPS = 30
  MAX_SKIP = 4 # at most this many frames dropped in a row when the terminal falls behind

  class Style
    class << self
      attr_accessor :latest

      def inherited(sub)
        super
        Style.latest = sub
      end
    end

    attr_reader :w, :h

    def initialize(w, h)
      @w = w
      @h = h
      setup
    end

    def resize(w, h)
      @w = w
      @h = h
      setup
    end

    def setup; end
    def on_event(_addr, _args); end
    def update; end
    def render = ''
  end

  # minimal OSC message parser -> [address, [args]] (no bundles; Sonic Pi's osc_send sends plain messages)
  def self.osc_parse(d)
    return nil if d.start_with?('#bundle')
    i = d.index("\0") or return nil
    addr = d[0...i]
    pos = (i + 4) / 4 * 4
    j = d.index("\0", pos) or return [addr, []]
    tags = d[pos...j]
    pos = (j + 4) / 4 * 4
    args = []
    tags.each_char do |c|
      case c
      when 'f' then args << d[pos, 4].unpack1('g'); pos += 4
      when 'i' then args << d[pos, 4].unpack1('l>'); pos += 4
      when 's' then e = d.index("\0", pos); args << d[pos...e]; pos = (e + 4) / 4 * 4
      end
    end
    [addr, args]
  rescue StandardError
    nil
  end

  # Pixel grid size for a terminal of w columns x h rows: every character cell holds two pixels stacked
  # vertically (see VJ.pixels), so pixels come out roughly square.
  def self.pixel_grid(w, h) = [w, h * 2]

  # Helper for pixel-style renderers: pix = flat array (row-major, pw*ph) of [r,g,b], sized by pixel_grid.
  # Each character cell is an upper half block: foreground = top pixel, background = bottom pixel.
  # Only cells that changed since the previous frame are sent (a full frame every FULL_EVERY frames, and
  # after VJ.invalidate): a full frame is 50-120 KB, and an unfocused terminal that draws slowly falls
  # behind on that much output, so the picture lags until the terminal gets focus again.
  FULL_EVERY = 300

  def self.invalidate = (@prev = nil)

  def self.pixels(pix, pw, ph)
    @pixel_frame = true
    pix = Glitch.pixels(pix, pw, ph) if Glitch.active?
    @fg ||= {}
    @bg ||= {}
    (@fg.clear; @bg.clear) if @bg.size > 4000 || @fg.size > 4000
    rows = ph / 2
    @frames = (@frames || 0) + 1
    full = @prev.nil? || @prev.size != rows * pw || (@frames % FULL_EVERY).zero?
    @prev = Array.new(rows * pw) if @prev.nil? || @prev.size != rows * pw
    prev = @prev
    packed = {}.compare_by_identity # most pixels share a few color arrays: pack each array once per frame
    frame = +''
    pf = pb = nil # SGR state carries across cursor moves; vj.rb resets it with \e[0m after each frame
    rows.times do |row|
      top = row * 2 * pw
      bot = top + pw
      cell = row * pw
      cursor = nil # column the cursor sits at after the last cell written on this row
      pw.times do |col|
        c = pix[top + col]
        t = packed[c] ||= pack(c)
        c = pix[bot + col]
        b = packed[c] ||= pack(c)
        key = (t << 24) | b
        next if !full && prev[cell + col] == key
        prev[cell + col] = key
        frame << "\e[#{row + 1};#{col + 1}H" if cursor != col
        cursor = col + 1
        if b != pb
          frame << (@bg[b] ||= "\e[48;2;#{b >> 16};#{(b >> 8) & 255};#{b & 255}m")
          pb = b
        end
        if t == b
          frame << ' '
        else
          if t != pf
            frame << (@fg[t] ||= "\e[38;2;#{t >> 16};#{(t >> 8) & 255};#{t & 255}m")
            pf = t
          end
          frame << '▀'
        end
      end
    end
    frame
  end

  def self.pack(c)
    r = c[0].to_i; g = c[1].to_i; b = c[2].to_i
    r = r < 0 ? 0 : (r > 255 ? 255 : r)
    g = g < 0 ? 0 : (g > 255 ? 255 : g)
    b = b < 0 ? 0 : (b > 255 ? 255 : b)
    (r << 16) | (g << 8) | b
  end

  # Usually another `ruby vj.rb` left running in some other terminal tab: say which one and how to stop it.
  def self.port_in_use_message(port)
    holders = `lsof -nP -t -iUDP:#{port} 2>/dev/null`.split.map do |pid|
      info = `ps -o etime=,tty=,command= -p #{pid} 2>/dev/null`.strip
      "  pid #{pid}: #{info}" unless info.empty?
    end.compact
    msg = +"UDP port #{port} is already in use"
    msg << (holders.empty? ? ".\n" : " by:\n#{holders.join("\n")}\n(running time, terminal, command)\n")
    msg << "Probably another VJ is still running: press Ctrl-C in that terminal, or run `kill <pid>`.\n"
    msg << "Or listen on another port: VJ_PORT=4562 ruby vj.rb ... (Sonic Pi must then send to that port too)."
  end

  def self.term_size
    rows, cols = IO.console&.winsize || [24, 80]
    rows, cols = 24, 80 if rows < 2 || cols < 2
    [cols, rows]
  end

  # VJ_LOG diagnostics: one line per second.
  #   loops   = main-loop iterations (target FPS)      drawn/skipped = frames rendered / dropped
  #   upd+render = ms to update and build a frame        write = ms out.write blocked (terminal reading slowly)
  #   oversleep = ms sleep overran its request (the OS throttling this process)
  #   gap = longest ms between two loop starts            kb = output per drawn frame
  class Stats
    def initialize(path)
      @io = File.open(path, 'a')
      @io.sync = true
      @io.puts "# #{Time.now} pid #{Process.pid}"
      reset(Process.clock_gettime(Process::CLOCK_MONOTONIC))
    end

    def reset(now)
      @t0 = now
      @loops = @drawn = 0
      @render = @write = @wmax = @over = @omax = @gap = 0.0
      @bytes = 0
      @last = nil
    end

    def frame(sec, bytes) = (@drawn += 1; @render += sec; @bytes += bytes)
    def wrote(sec) = (@write += sec; @wmax = sec if sec > @wmax)
    def slept(over) = (@over += over; @omax = over if over > @omax)

    def loop_done(start)
      @loops += 1
      @gap = start - @last if @last && start - @last > @gap
      @last = start
      now = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      return if now - @t0 < 1.0
      d = [@drawn, 1].max
      l = [@loops, 1].max
      @io.puts format('%s loops %3d drawn %3d skipped %3d  upd+render %5.1f  write avg %6.1f max %6.1f  ' \
                      'oversleep avg %5.1f max %6.1f  gap %6.1f  kb %5.1f',
                      Time.now.strftime('%H:%M:%S'), @loops, @drawn, @loops - @drawn, @render / d * 1000,
                      @write / d * 1000, @wmax * 1000, @over / l * 1000, @omax * 1000, @gap * 1000, @bytes / d / 1024.0)
      reset(now)
      @last = start
    end
  end

  def self.run(name)
    path = File.join(__dir__, 'styles', "#{name}.rb")
    unless File.exist?(path)
      avail = Dir[File.join(__dir__, 'styles', '*.rb')].map { |f| File.basename(f, '.rb') }
      abort "unknown style '#{name}'. available: #{avail.join(', ')}"
    end
    require path
    klass = Style.latest or abort "#{path} does not define a VJ::Style subclass"

    port = (ENV['VJ_PORT'] || 4561).to_i
    sock = UDPSocket.new
    begin
      sock.bind('127.0.0.1', port)
    rescue Errno::EADDRINUSE
      abort port_in_use_message(port)
    end

    cols, rows = term_size
    style = klass.new(cols, rows)
    out = $stdout
    out.sync = true
    out.write "\e[?1049h\e[?25l\e[?7l\e[2J" # alt screen, hide cursor, no autowrap (glitch shifts rows past the edge)
    trap('INT') { throw :quit }

    skip = 0 # frames left to skip after a write that blocked
    stats = ENV['VJ_LOG'] && Stats.new(ENV['VJ_LOG'])
    begin
      catch(:quit) do
        loop do
          start = Process.clock_gettime(Process::CLOCK_MONOTONIC)

          c, r = term_size
          if [c, r] != [cols, rows]
            cols, rows = c, r
            style.resize(cols, rows)
            out.write "\e[2J"
            invalidate
          end

          loop do
            data = begin
              sock.recv_nonblock(1024)
            rescue IO::WaitReadable
              break
            end
            addr, args = osc_parse(data)
            next unless addr
            warn "osc #{addr} #{args.inspect}" if ENV['VJ_DEBUG']
            Glitch.trigger(args[0] || 1.0) if addr == '/glitch' # global effect, works with every style
            style.on_event(addr, args)
          end

          t_upd = Process.clock_gettime(Process::CLOCK_MONOTONIC)
          style.update
          Glitch.decay
          if skip.positive?
            skip -= 1 # the terminal is reading slowly: let it catch up instead of queueing more output
          else
            @pixel_frame = false
            frame = style.render
            frame = Glitch.ansi(frame, cols, rows) if Glitch.active? && !@pixel_frame # text styles
            t = Process.clock_gettime(Process::CLOCK_MONOTONIC)
            stats&.frame(t - t_upd, frame.bytesize)
            out.write "\e[?2026h#{frame}\e[0m\e[?2026l" # synchronized update, one write per frame
            took = Process.clock_gettime(Process::CLOCK_MONOTONIC) - t
            skip = [(took * FPS).floor, MAX_SKIP].min
            stats&.wrote(took)
          end
          left = 1.0 / FPS - (Process.clock_gettime(Process::CLOCK_MONOTONIC) - start)
          if left > 0
            t = Process.clock_gettime(Process::CLOCK_MONOTONIC)
            sleep left
            stats&.slept(Process.clock_gettime(Process::CLOCK_MONOTONIC) - t - left)
          end
          stats&.loop_done(start)
        end
      end
    ensure
      out.write "\e[0m\e[?7h\e[?25h\e[?1049l"
    end
  end
end

VJ.run(ARGV[0] || 'gem_spin') if $PROGRAM_NAME == __FILE__
