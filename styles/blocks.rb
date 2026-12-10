# LED block matrix: mirrored equalizer bars built from square blocks, with falling peak markers.
# /kick  = tall bars in the center      /snare = mid bars on both sides      /hat = short bars at the edges
# idle   = a faint sine ripple so the matrix never goes completely dark
class BlocksStyle < VJ::Style
  BASE  = [0x19, 0x17, 0x24].freeze
  UNLIT = [0x21, 0x1f, 0x31].freeze
  WHITE = [255, 255, 255].freeze
  # bottom -> top of a bar (Rosé Pine): pine, foam, iris, rose, gold, love
  RAMP = [[0x31, 0x74, 0x8f], [0x9c, 0xcf, 0xd8], [0xc4, 0xa7, 0xe7], [0xeb, 0xbc, 0xba], [0xf6, 0xc1, 0x77], [0xeb, 0x6f, 0x92]].freeze

  BW = 3  # block size in pixels
  BH = 3
  GAP = 1 # gap between blocks, in pixels
  PX = BW + GAP
  PY = BH + GAP

  def initialize(*)
    @tick = 0
    @flash = 0.0
    super
  end

  def setup
    @pw, @ph = VJ.pixel_grid(w, h)
    @cols = [@pw / PX, 1].max
    @rows = [@ph / PY, 1].max
    @ox = (@pw - @cols * PX + GAP) / 2 # center the matrix
    @oy = (@ph - @rows * PY + GAP) / 2
    @hgt = Array.new(@cols, 0.0)   # bar height in blocks
    @peak = Array.new(@cols, 0.0)  # peak marker height
    @hold = Array.new(@cols, 0)
    @eff = Array.new(@cols, 0.0)
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'
      bump(0.0, 0.40, 0.95 * vel)
      @flash = [vel, 1.0].min
    when '/snare' then bump(0.25, 0.75, 0.75 * vel)
    when '/hat'   then bump(0.60, 1.00, 0.45 * vel)
    end
  end

  def update
    @tick += 1
    @flash *= 0.8
    @cols.times do |c|
      @hgt[c] *= 0.88
      idle = 0.06 * @rows * (1 + Math.sin(@tick * 0.06 + c * 0.4))
      @eff[c] = [@hgt[c], idle].max
      if @eff[c] >= @peak[c]
        @peak[c] = @eff[c]
        @hold[c] = 12
      elsif @hold[c] > 0
        @hold[c] -= 1
      else
        @peak[c] = [@peak[c] - 0.25, @eff[c]].max
      end
    end
  end

  def render
    pix = Array.new(@pw * @ph, BASE)
    @ph.times do |y|
      yb = @ph - 1 - y - @oy
      next if yb < 0
      ri = yb / PY
      next if ri >= @rows || yb % PY >= BH
      @pw.times do |x|
        xb = x - @ox
        next if xb < 0
        ci = xb / PX
        next if ci >= @cols || xb % PX >= BW
        pix[y * @pw + x] = block_color(ci, ri)
      end
    end
    VJ.pixels(pix, @pw, @ph)
  end

  private

  # raise the bars of the columns whose distance from the center falls in lo..hi (0 = center, 1 = edge)
  def bump(lo, hi, amp)
    half = (@cols - 1) / 2.0
    @cols.times do |c|
      d = half.zero? ? 0.0 : (c - half).abs / half
      next if d < lo || d > hi
      pos = (d - lo) / (hi - lo) # 0..1 across the region
      bell = Math.sin(Math::PI * (0.15 + 0.7 * pos))
      h = amp * @rows * (0.55 + 0.45 * rand) * (0.4 + 0.6 * bell)
      @hgt[c] = h if h > @hgt[c]
    end
  end

  def block_color(ci, ri)
    lit = ri < @eff[ci].round
    peak = ri == @peak[ci].round - 1 && ri >= @eff[ci].round
    return UNLIT unless lit || peak
    t = @rows > 1 ? ri.to_f / (@rows - 1) : 0.0
    x = t * (RAMP.size - 1)
    i = [x.floor, RAMP.size - 2].min
    c = mix(RAMP[i], RAMP[i + 1], x - i)
    c = mix(c, WHITE, 0.55) if peak
    mix(c, WHITE, @flash * 0.25)
  end

  def mix(a, b, k) = [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k]
end
