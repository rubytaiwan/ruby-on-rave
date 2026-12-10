# A brick-pattern field of small ruby gems, each in its own shade of red.
# /kick  = a wave of light spreads outward from the screen center, gems swell as it passes
# /snare = one random gem flips over (a full turn around its vertical axis)
# /hat   = a random facet on a random gem glints
require_relative '../lib/gem_shape'

class GemsStyle < VJ::Style
  BASE  = [0x19, 0x17, 0x24].freeze
  WHITE = [255, 255, 255].freeze
  BLACK = [0, 0, 0].freeze
  COLORS = [ # all reds, from light coral to deep crimson
    [0xeb, 0x6f, 0x92], # love (Rosé Pine)
    [0xf0, 0x8a, 0x9c], # light coral
    [0xd9, 0x4a, 0x6e], # crimson
    [0xb4, 0x63, 0x7a], # dawn love (Rosé Pine)
    [0xb4, 0x2f, 0x50], # deep ruby
  ].freeze
  FACETS = GemShape::FACETS
  RING_LIFE = 40

  Gem = Struct.new(:cx, :cy, :color, :dist, :pulse, :flip, :facet)

  def initialize(*)
    @tick = 0
    @kicks = [] # [birth_tick, strength]
    super
  end

  def setup
    @pw, @ph = VJ.pixel_grid(w, h)
    rows = @ph < 56 ? 1 : (@ph < 104 ? 2 : 3)
    cell_h = @ph.to_f / rows
    @sg = cell_h / 1.95 # pixels per gem unit (gem is ~1.5 units tall, plus margin)
    cols = [(@pw / (2.3 * @sg)).floor, 1].max
    pitch = @pw.to_f / cols
    @gems = []
    rows.times do |r|
      offset = r.odd? ? 1.0 : 0.5 # odd rows are shifted half a pitch, like bricks
      count = r.odd? ? cols - 1 : cols
      count.times do |i|
        cx = (i + offset) * pitch
        cy = (r + 0.5) * cell_h - GemShape::CENTER_Y * @sg + 0.0
        dist = Math.hypot(cx - @pw / 2.0, (r + 0.5) * cell_h - @ph / 2.0) / (@pw / 2.0)
        @gems << Gem.new(cx, cy, COLORS[(@gems.size * 2 + r) % COLORS.size], dist, 0.0, 0.0, Array.new(FACETS.size, 0.0))
      end
    end
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'  then @kicks << [@tick, [vel, 1.0].min]
    when '/snare' then g = @gems.sample; g.flip = 0.001 if g && g.flip.zero?
    when '/hat'
      (1 + vel).to_i.times do
        g = @gems.sample
        g.facet[rand(FACETS.size)] = 1.0 if g
      end
    end
  end

  def update
    @tick += 1
    @kicks.reject! { |b, _| @tick - b > RING_LIFE }
    @gems.each do |g|
      g.pulse = 0.0
      @kicks.each do |b, s|
        age = @tick - b
        z = (age * 0.05 - g.dist * 0.9) / 0.18
        g.pulse += s * Math.exp(-age * 0.05) * Math.exp(-z * z)
      end
      g.flip = g.flip + 0.28 >= 2 * Math::PI ? 0.0 : g.flip + 0.28 unless g.flip.zero?
      g.facet.map! { |v| v * 0.85 }
    end
  end

  def render
    pix = Array.new(@pw * @ph, BASE)
    @gems.each { |g| draw(pix, g) }
    VJ.pixels(pix, @pw, @ph)
  end

  private

  def draw(pix, g)
    p = g.pulse.clamp(0.0, 1.0)
    sy = @sg * (1.0 + 0.10 * p)
    sx = sy * [Math.cos(g.flip).abs, 0.05].max # flipping = squashing horizontally through zero
    invx = 1.0 / sx
    invy = 1.0 / sy
    edge = g.flip.zero? ? 0.55 : 0.25
    col = g.color
    dark = mix(col, BLACK, 0.65)
    fcol = FACETS.each_with_index.map do |f, i|
      c = mix(dark, col, f[3])
      c = mix(c, WHITE, p * 0.55)
      mix(c, WHITE, g.facet[i].clamp(0.0, 1.0) * 0.8)
    end
    x0 = (g.cx - GemShape::R * sx - 1).floor.clamp(0, @pw - 1)
    x1 = (g.cx + GemShape::R * sx + 1).ceil.clamp(0, @pw - 1)
    y0 = (g.cy - GemShape::R * sy - 1).floor.clamp(0, @ph - 1)
    y1 = (g.cy + GemShape::R * sy + 1).ceil.clamp(0, @ph - 1)
    # facet id of every pixel in the box, plus one extra column/row for the edge test
    gw = x1 - x0 + 2
    gh = y1 - y0 + 2
    ids = Array.new(gw * gh)
    gh.times do |j|
      gy = (y0 + j + 0.5 - g.cy) * invy
      gw.times { |i| ids[j * gw + i] = GemShape.at((x0 + i + 0.5 - g.cx) * invx, gy) }
    end
    edges = {}.compare_by_identity
    (gh - 1).times do |j|
      row = (y0 + j) * @pw + x0
      (gw - 1).times do |i|
        k = j * gw + i
        id = ids[k]; id2 = ids[k + 1]; id3 = ids[k + gw]
        next unless id >= 0 || id2 >= 0 || id3 >= 0
        c = fcol[id >= 0 ? id : (id2 >= 0 ? id2 : id3)]
        pix[row + i] = id != id2 || id != id3 ? (edges[c] ||= mix(c, WHITE, edge * 0.5)) : c # facet edge / outline
      end
    end
  end

  def mix(a, b, k) = [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k]
end
