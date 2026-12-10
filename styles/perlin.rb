# Rosé Pine Perlin-noise contour lines, drawn with this file's own source code (color on the text background).
# Events: /kick = shock wave from the center + palette step, /snare = small wave at a random spot, /hat = sparkles.
class PerlinNoise
  def initialize(seed = Random.new_seed)
    rng = Random.new(seed)
    p = (0..255).to_a.shuffle(random: rng)
    @p = (p + p).freeze
  end

  # returns roughly -1..1 (improved Perlin noise, everything inlined for speed)
  def noise(x, y, z)
    fx = x.floor; fy = y.floor; fz = z.floor
    xi = fx & 255; yi = fy & 255; zi = fz & 255
    x -= fx; y -= fy; z -= fz
    u = x * x * x * (x * (x * 6 - 15) + 10)
    v = y * y * y * (y * (y * 6 - 15) + 10)
    w = z * z * z * (z * (z * 6 - 15) + 10)
    p = @p
    a = p[xi] + yi;     aa = p[a] + zi;     ab = p[a + 1] + zi
    b = p[xi + 1] + yi; ba = p[b] + zi;     bb = p[b + 1] + zi
    x1 = x - 1; y1 = y - 1; z1 = z - 1
    g000 = g(p[aa], x, y, z);       g100 = g(p[ba], x1, y, z)
    g010 = g(p[ab], x, y1, z);      g110 = g(p[bb], x1, y1, z)
    g001 = g(p[aa + 1], x, y, z1);  g101 = g(p[ba + 1], x1, y, z1)
    g011 = g(p[ab + 1], x, y1, z1); g111 = g(p[bb + 1], x1, y1, z1)
    l00 = g000 + u * (g100 - g000); l10 = g010 + u * (g110 - g010)
    l01 = g001 + u * (g101 - g001); l11 = g011 + u * (g111 - g011)
    m0 = l00 + v * (l10 - l00); m1 = l01 + v * (l11 - l01)
    m0 + w * (m1 - m0)
  end

  private

  def g(h, x, y, z)
    h &= 15
    u = h < 8 ? x : y
    v = h < 4 ? y : (h == 12 || h == 14 ? x : z)
    ((h & 1) == 0 ? u : -u) + ((h & 2) == 0 ? v : -v)
  end
end

class PerlinStyle < VJ::Style
  BASE = [0x19, 0x17, 0x24].freeze
  BASE_PACKED = (BASE[0] << 16) | (BASE[1] << 8) | BASE[2]
  DIM = [0x1c, 0x1a, 0x29].freeze # code text outside the lines
  ROSE_PINE = [
    [0xeb, 0x6f, 0x92], # love
    [0xf6, 0xc1, 0x77], # gold
    [0xeb, 0xbc, 0xba], # rose
    [0xc4, 0xa7, 0xe7], # iris
    [0x9c, 0xcf, 0xd8], # foam
    [0x31, 0x74, 0x8f], # pine
  ].freeze
  SATURATION = 1.2
  PALETTE_LUT = Array.new(512) do |i|
    x = i / 512.0 * ROSE_PINE.size
    k = x.floor
    f = x - k
    a = ROSE_PINE[k % ROSE_PINE.size]
    b = ROSE_PINE[(k + 1) % ROSE_PINE.size]
    r, g, bl = [0, 1, 2].map { |c| a[c] + (b[c] - a[c]) * f }
    luma = 0.299 * r + 0.587 * g + 0.114 * bl
    [r, g, bl].map { |v| (luma + (v - luma) * SATURATION).clamp(0, 255) }
  end.freeze

  # Pixels are square (VJ.pixel_grid: a character cell is 1 pixel wide, 2 tall); each cell shows one
  # character, colored by the field sampled at the cell center.
  SCALE = 0.0055  # smaller = bigger rings
  BANDS = 24.0    # contour lines per noise unit
  LINE_PX = 0.55  # line half-width in pixels (grows to 2x for horizontal lines, since a cell is 2 pixels tall)
  MAX_GRAD = [0.4, 0.2].freeze # lines closer than 1/MAX_GRAD pixels apart (x, y) fade out; rows are 2px apart
  SPEED = 0.001
  PARTICLE_STEP = 0.24
  GLOW_DECAY = 0.75
  DRIFT = [14.0, 9.0].freeze
  GRID = 4        # the field is evaluated every GRID pixels and interpolated in between
  RING_LIFE = 90
  CHARS = File.read(__FILE__).gsub(/[^!-~]/, '').chars.freeze # printable ASCII only

  Particle = Struct.new(:x, :y, :dir, :age, :life)

  def initialize(*)
    @perlin = PerlinNoise.new
    @t = 0.0
    @tick = 0
    @rings = [] # [birth_tick, cx, cy, amp, speed_px_per_tick, width_px]
    @hue = 0.0
    @hue_target = 0.0
    @sgr_cache = {}
    super
  end

  def setup
    @pw, @ph = VJ.pixel_grid(w, h)
    @glow = Array.new(@pw * @ph, 0.0)
    @parts = Array.new([@pw * @ph / 160, 25].max) { spawn(Particle.new).tap { |p| p.age = rand(p.life) } }
    @gw = @pw / GRID + 2
    @gh = @ph / GRID + 2
    @fgrid = Array.new(@gw * @gh, 0.0)
    # per column / per row: grid cell index and interpolation weight of the cell center
    @col_gi = Array.new(w) { |c| ((c + 0.5) / GRID).floor }
    @col_fx = Array.new(w) { |c| (c + 0.5) / GRID % 1.0 }
    @row_gj = Array.new(h) { |r| ((r * 2 + 1.0) / GRID).floor }
    @row_fy = Array.new(h) { |r| (r * 2 + 1.0) / GRID % 1.0 }
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'
      @rings << [@tick, @pw / 2.0, @ph / 2.0, 0.18 * vel, 3.0, 10.0]
      @hue_target += 0.04
    when '/snare'
      @rings << [@tick, rand * @pw, rand * @ph, 0.10 * vel, 3.6, 7.0]
    when '/hat'
      (12 * vel + 8).to_i.times { @glow[rand(@ph) * @pw + rand(@pw)] = 1.0 }
    end
  end

  def update
    @t += SPEED
    @tick += 1
    @rings.reject! { |r| @tick - r[0] > RING_LIFE }
    @hue += (@hue_target - @hue) * 0.2

    @glow.map! { |g| g * GLOW_DECAY }
    @parts.each do |pt|
      # move along the contour: perpendicular to the field gradient
      gx = field(pt.x + 0.5, pt.y) - field(pt.x - 0.5, pt.y)
      gy = field(pt.x, pt.y + 0.5) - field(pt.x, pt.y - 0.5)
      len = Math.sqrt(gx * gx + gy * gy)
      if len > 1e-6
        pt.x += -gy / len * pt.dir * PARTICLE_STEP
        pt.y +=  gx / len * pt.dir * PARTICLE_STEP
      end
      pt.age += 1
      if pt.x < 0 || pt.x >= @pw || pt.y < 0 || pt.y >= @ph || pt.age > pt.life
        spawn(pt)
        next
      end
      @glow[pt.y.to_i * @pw + pt.x.to_i] = 1.0
    end

    @gh.times { |j| @gw.times { |i| @fgrid[j * @gw + i] = field(i * GRID, j * GRID) } }
  end

  def render
    frame = +''
    prev = nil
    n = CHARS.size
    @sgr_cache.clear if @sgr_cache.size > 8000
    h.times do |row|
      frame << "\e[#{row + 1};1H"
      w.times do |col|
        color = cell(col, row)
        if color != prev # skip repeated color codes
          frame << (@sgr_cache[color] ||= sgr(color))
          prev = color
        end
        frame << CHARS[(row * w + col) % n]
      end
    end
    frame
  end

  private

  def spawn(pt)
    pt.x = rand * @pw
    pt.y = rand * @ph
    pt.dir = rand < 0.5 ? -1 : 1
    pt.life = 80 + rand(240)
    pt.age = 0
    pt
  end

  def field(x, y)
    px = x; py = y # un-drifted screen position, for the rings
    x += @t * DRIFT[0]
    y += @t * DRIFT[1]
    v = @perlin.noise(x * SCALE, y * SCALE, @t) + 0.2 * @perlin.noise(x * SCALE * 2.3 + 50, y * SCALE * 2.3 + 50, @t * 1.4)
    @rings.each do |b, cx, cy, amp, sp, rw|
      age = @tick - b
      z = (Math.hypot(px - cx, py - cy) - age * sp) / rw
      v += amp * Math.exp(-z * z - age * 0.04)
    end
    v
  end

  # returns the cell's background color packed as 0xRRGGBB
  def cell(col, row)
    fx = @col_fx[col]; fy = @row_fy[row]
    i = @row_gj[row] * @gw + @col_gi[col]
    top = @fgrid[i] + (@fgrid[i + 1] - @fgrid[i]) * fx
    bottom = @fgrid[i + @gw] + (@fgrid[i + @gw + 1] - @fgrid[i + @gw]) * fx
    band = (top + (bottom - top) * fy) * BANDS
    idx = band.floor
    frac = band - idx
    d = frac < 0.5 ? frac : 1.0 - frac # distance to nearest contour, in bands
    # convert to pixels with the local gradient, so every line has the same screen width
    gx = (@fgrid[i + 1] - @fgrid[i] + @fgrid[i + @gw + 1] - @fgrid[i + @gw]) * (0.5 / GRID) * BANDS
    gy = (@fgrid[i + @gw] - @fgrid[i] + @fgrid[i + @gw + 1] - @fgrid[i + 1]) * (0.5 / GRID) * BANDS
    grad = Math.sqrt(gx * gx + gy * gy) + 1e-6
    dpx = d / grad
    lw = LINE_PX * (1.0 + gy.abs / grad)
    k = row * 2 * @pw + col
    gl = @glow[k]
    g2 = @glow[k + @pw]
    gl = g2 if g2 > gl
    return BASE_PACKED if dpx >= lw && gl <= 0.01
    a = dpx >= lw ? 0.0 : 1 - dpx / lw
    a *= a * (3 - 2 * a) # smoothstep for anti-aliased edges
    a = [a * 1.4, 1.0].min
    e = Math.sqrt((gx / MAX_GRAD[0])**2 + (gy / MAX_GRAD[1])**2)
    a *= ((1.0 - e) / 0.4).clamp(0.0, 1.0) if e > 0.6 # fade lines packed too tight (avoids moire)
    r, g, b = PALETTE_LUT[(((idx * 0.11 + @t * 0.4 + @hue) % 1.0) * 512).to_i]
    cr = BASE[0] + (r - BASE[0]) * a
    cg = BASE[1] + (g - BASE[1]) * a
    cb = BASE[2] + (b - BASE[2]) * a
    if gl > 0.01
      # brighten the line's own color instead of painting white
      k = (gl > 1.0 ? 1.0 : gl) * 0.55
      cr += (r + (255 - r) * 0.35 - cr) * k
      cg += (g + (255 - g) * 0.35 - cg) * k
      cb += (b + (255 - b) * 0.35 - cb) * k
    end
    (cr.to_i << 16) | (cg.to_i << 8) | cb.to_i
  end

  # lit cells get dark text on the colored background; unlit cells keep the dim text on the base color
  def sgr(bg)
    r = bg >> 16; g = (bg >> 8) & 255; b = bg & 255
    lift = [r - BASE[0], g - BASE[1], b - BASE[2]].max
    k = (lift / 60.0).clamp(0.0, 1.0)
    fr, fg, fb = [0, 1, 2].map { |i| (DIM[i] + (BASE[i] - DIM[i]) * k).to_i }
    "\e[38;2;#{fr};#{fg};#{fb};48;2;#{r};#{g};#{b}m"
  end
end
