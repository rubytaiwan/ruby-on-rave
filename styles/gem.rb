# Faceted ruby gem (Rosé Pine) on a tiled background: straight lines and flat blocks only (9 triangular facets).
# /kick  = light travels outward through the facets from the center, gem swells slightly
# /snare = one random facet flashes iris
# /hat   = random background tiles flash
# idle   = a diagonal highlight sweeps across the gem every ~10s
require_relative '../lib/gem_shape'

class GemStyle < VJ::Style
  BASE  = [0x19, 0x17, 0x24].freeze
  ALT   = [0x1d, 0x1b, 0x2a].freeze # the other checkerboard tile
  DARK  = [0x4a, 0x14, 0x2c].freeze # darkest ruby
  LOVE  = [0xeb, 0x6f, 0x92].freeze # brightest ruby
  GOLD  = [0xf6, 0xc1, 0x77].freeze
  IRIS  = [0xc4, 0xa7, 0xe7].freeze
  PINE  = [0x31, 0x74, 0x8f].freeze
  WHITE = [255, 255, 255].freeze
  FACETS = GemShape::FACETS
  TILE = 10 # background tile size in pixels
  RING_LIFE = 40

  def initialize(*)
    @tick = 0
    @kicks = [] # [birth_tick, strength]
    @flash = Array.new(FACETS.size, 0.0)
    @pulse = Array.new(FACETS.size, 0.0)
    @swell = 0.0
    super
  end

  def setup
    @pw, @ph = VJ.pixel_grid(w, h)
    @tw = @pw / TILE + 1
    @th = @ph / TILE + 1
    @tiles = Array.new(@tw * @th, 0.0)
    @sc = [@pw / 2.5, @ph / 1.9].min * 0.95 # pixels per gem unit
    @cx = @pw / 2.0
    @cy = @ph / 2.0 - GemShape::CENTER_Y * @sc
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'  then @kicks << [@tick, [vel, 1.0].min]
    when '/snare' then @flash[rand(FACETS.size)] = 1.0
    when '/hat'   then (3 + 4 * vel).to_i.times { @tiles[rand(@tiles.size)] = 1.0 }
    end
  end

  def update
    @tick += 1
    @kicks.reject! { |b, _| @tick - b > RING_LIFE }
    @swell = 0.0
    @pulse.fill(0.0)
    @kicks.each do |b, s|
      age = @tick - b
      fade = Math.exp(-age * 0.06)
      @swell += s * Math.exp(-age * 0.25)
      GemShape.dists.each_with_index do |d, f|
        z = (age * 0.06 - d) / 0.25
        @pulse[f] += s * fade * Math.exp(-z * z)
      end
    end
    @flash.map! { |v| v * 0.86 }
    @tiles.map! { |v| v * 0.9 }
  end

  def render
    sc = @sc * (1.0 + 0.05 * [@swell, 1.0].min)
    inv = 1.0 / sc
    shine_pos = -1.8 + (@tick * 0.012) % 3.6
    fcol = FACETS.each_index.map { |f| facet_color(f) }
    pix = background
    # facet id of every pixel around the gem (one extra column/row for the edge test)
    x0 = (@cx - 1.05 * sc).floor.clamp(0, @pw - 1)
    x1 = (@cx + 1.05 * sc).ceil.clamp(0, @pw - 1)
    y0 = (@cy - 0.65 * sc).floor.clamp(0, @ph - 1)
    y1 = (@cy + 0.95 * sc).ceil.clamp(0, @ph - 1)
    gw = x1 - x0 + 2
    gh = y1 - y0 + 2
    ids = Array.new(gw * gh)
    gh.times do |j|
      gy = (y0 + j - @cy) * inv
      gw.times { |i| ids[j * gw + i] = GemShape.at((x0 + i - @cx) * inv, gy) }
    end
    (gh - 1).times do |j|
      gy = (y0 + j - @cy) * inv
      row = (y0 + j) * @pw
      (gw - 1).times do |i|
        k = j * gw + i
        id = ids[k]; id2 = ids[k + 1]; id3 = ids[k + gw]
        next unless id >= 0 || id2 >= 0 || id3 >= 0
        c = fcol[id >= 0 ? id : (id2 >= 0 ? id2 : id3)]
        s = (x0 + i - @cx) * inv + 0.6 * gy - shine_pos
        c = mix(c, WHITE, 0.55 * Math.exp(-(s / 0.12)**2)) if s.abs < 0.4
        pix[row + x0 + i] = id != id2 || id != id3 ? mix(c, GOLD, 0.55) : c # facet edge / outline
      end
    end
    VJ.pixels(pix, @pw, @ph)
  end

  private

  def facet_color(f)
    c = mix(DARK, LOVE, FACETS[f][3])
    c = mix(c, WHITE, [@pulse[f], 1.0].min * 0.6)
    mix(c, IRIS, [@flash[f], 1.0].min * 0.85)
  end

  # checkerboard of tiles with a 1px gap; built one template row per tile row, then copied
  def background
    k = @swell.clamp(0.0, 1.0) * 0.15 # faint pine glow on kicks
    even = mix(BASE, PINE, k)
    odd = mix(ALT, PINE, k)
    pix = []
    @th.times do |ty|
      gap = Array.new(@pw) { |col| ((col / TILE + ty) & 1).zero? ? even : odd }
      inner = gap.dup
      @tw.times do |tx|
        v = @tiles[ty * @tw + tx]
        next if v <= 0.01
        c = mix(((tx + ty) & 1).zero? ? even : odd, IRIS, v.clamp(0.0, 1.0) * 0.6)
        ((tx * TILE + 1)...[(tx + 1) * TILE, @pw].min).each { |col| inner[col] = c }
      end
      TILE.times do |r|
        break if pix.size >= @pw * @ph
        pix.concat(r.zero? ? gap : inner)
      end
    end
    pix
  end

  def mix(a, b, k) = [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k]
end
