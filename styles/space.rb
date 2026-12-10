# Deep space: a drifting nebula, a 3D starfield flying toward the viewer, and a ringed gas giant with a moon.
# /kick  = warp jump: stars stretch into streaks rushing outward, the planet's ring glows
# /snare = a shooting star crosses the sky
# /hat   = random stars twinkle with a small cross
# idle   = stars drift slowly toward the viewer, the nebula scrolls, the moon orbits (passing behind the planet)
class SpaceStyle < VJ::Style
  BASE  = [0x0d, 0x0b, 0x16].freeze
  WHITE = [255, 255, 255].freeze
  IRIS  = [0xc4, 0xa7, 0xe7].freeze
  FOAM  = [0x9c, 0xcf, 0xd8].freeze
  PINE  = [0x31, 0x74, 0x8f].freeze
  LOVE  = [0xeb, 0x6f, 0x92].freeze
  GOLD  = [0xf6, 0xc1, 0x77].freeze
  ROSE  = [0xeb, 0xbc, 0xba].freeze
  NEB_A = [0x5a, 0x3a, 0x8a].freeze # nebula: violet
  NEB_B = [0x1f, 0x4f, 0x7a].freeze # nebula: deep blue
  NEB_C = [0x8a, 0x35, 0x5e].freeze # nebula: magenta core
  STAR_TINTS = [WHITE, WHITE, WHITE, FOAM, GOLD, ROSE].freeze
  LIGHT = begin
    v = [-0.55, -0.5, 0.67]
    l = Math.sqrt(v.sum { |x| x * x })
    v.map { |x| x / l }.freeze
  end
  TILT = -0.32       # ring plane tilt (radians)
  RING_SQUASH = 0.28 # ring ellipse height / width
  BASE_SPEED = 0.0035

  Star = Struct.new(:x, :y, :z, :tint, :twinkle)
  Comet = Struct.new(:x, :y, :vx, :vy, :len)

  def initialize(*)
    @tick = 0
    @warp = 0.0
    @glow = 0.0
    @comets = []
    super
  end

  def setup
    @pw, @ph = VJ.pixel_grid(w, h)
    @cx = @pw / 2.0
    @cy = @ph / 2.0
    @f = [@pw, @ph].max * 0.5 # projection focal length, in pixels
    @stars = Array.new([@pw * @ph / 55, 60].max) { spawn(Star.new, rand(0.08..1.0)) }
    @comets.clear
    build_nebula
    build_planet
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'
      @warp = [@warp + 0.7 * vel, 1.4].min
      @glow = [vel, 1.0].min
    when '/snare'
      dir = rand < 0.5 ? 1 : -1
      sp = @pw / 70.0 * (0.8 + 0.4 * vel)
      x = dir.positive? ? rand * @pw * 0.5 : @pw * (0.5 + rand * 0.5)
      @comets << Comet.new(x, -2.0, dir * sp, sp * rand(0.45..0.7), @pw * 0.2)
    when '/hat'
      (2 + 3 * vel).to_i.times { s = @stars.sample; s.twinkle = 1.0 if s && s.z < 0.8 }
    end
  end

  def update
    @tick += 1
    @warp *= 0.9
    @glow *= 0.9
    speed = BASE_SPEED + 0.03 * @warp
    @stars.each do |s|
      s.z -= speed * s.z.clamp(0.25, 1.0) # slow down near the camera so stars don't pop
      s.twinkle *= 0.86
      sx = @cx + s.x / s.z * @f
      sy = @cy + s.y / s.z * @f
      spawn(s, 1.0) if s.z < 0.03 || sx < -2 || sx > @pw + 2 || sy < -2 || sy > @ph + 2
    end
    @comets.each { |c| c.x += c.vx; c.y += c.vy }
    @comets.reject! { |c| c.y - c.len > @ph || c.x < -c.len || c.x > @pw + c.len }
  end

  def render
    pix = nebula
    speed = BASE_SPEED + 0.03 * @warp
    @stars.each { |s| draw_star(pix, s, speed) }
    @comets.each { |c| draw_comet(pix, c) }
    moon_back = moon_pos
    draw_moon(pix, *moon_back) if moon_back[2].negative?
    draw_planet(pix)
    draw_moon(pix, *moon_back) unless moon_back[2].negative?
    VJ.pixels(pix, @pw, @ph)
  end

  private

  def spawn(s, z)
    s.z = z
    s.x = (rand * @pw - @cx) / @f * z
    s.y = (rand * @ph - @cy) / @f * z
    s.tint = STAR_TINTS.sample
    s.twinkle = 0.0
    s
  end

  # --- nebula: tileable value-noise clouds, built once, scrolled sideways one column at a time ---

  def build_nebula
    lat = [5, 10, 20].map { |n| [n, Array.new(n * (n * @ph / @pw + 3)) { rand }] }
    tint = [3, Array.new(3 * (3 * @ph / @pw + 3)) { rand }]
    # sampled once per character cell (both pixels of a cell get the same color): the clouds are soft anyway,
    # and uniform cells need no half-block glyph, which keeps the frame small
    cell_rows = Array.new((@ph + 1) / 2) do |cy|
      y = cy * 2 + 1.0
      Array.new(@pw) do |x|
        n = 0.0
        amp = 0.55
        lat.each do |cells, vals|
          n += amp * vnoise(vals, cells, x * cells.to_f / @pw, y * cells.to_f / @pw)
          amp *= 0.5
        end
        n /= 0.9625
        d = ((n - 0.36) / 0.4).clamp(0.0, 1.0)
        d = d * d * (3 - 2 * d)
        m = vnoise(tint[1], tint[0], x * 3.0 / @pw, y * 3.0 / @pw)
        c = mix(NEB_B, NEB_A, m)
        c = mix(c, NEB_C, ((d - 0.6) / 0.4).clamp(0.0, 1.0) * 0.6) # warmer, brighter cores
        vign = 1.0 - 0.35 * ((y - @ph / 2.0) / @ph).abs * 2
        q(mix(BASE, c, d * 0.85 * vign))
      end
    end
    @neb_rows = Array.new(@ph) { |y| cell_rows[y / 2] }
  end

  # value noise that wraps horizontally every `cells` lattice cells
  def vnoise(vals, cells, x, y)
    xi = x.floor
    yi = y.floor
    fx = x - xi
    fy = y - yi
    fx = fx * fx * (3 - 2 * fx)
    fy = fy * fy * (3 - 2 * fy)
    x0 = xi % cells
    x1 = (xi + 1) % cells
    a = vals[yi * cells + x0]; b = vals[yi * cells + x1]
    c = vals[(yi + 1) * cells + x0]; d = vals[(yi + 1) * cells + x1]
    top = a + (b - a) * fx
    bot = c + (d - c) * fx
    top + (bot - top) * fy
  end

  # quantize so the nebula reuses a small set of color arrays (keeps VJ.pixels' per-frame cache small)
  def q(c)
    @qcache ||= {}
    key = ((c[0].to_i >> 3) << 16) | ((c[1].to_i >> 3) << 8) | (c[2].to_i >> 3)
    @qcache[key] ||= [c[0].to_i & ~7, c[1].to_i & ~7, c[2].to_i & ~7].freeze
  end

  def nebula
    off = (@tick * 0.15).to_i % @pw
    pix = []
    @neb_rows.each { |row| pix.concat(off.zero? ? row : row.rotate(off)) }
    pix
  end

  # --- stars and comets ---

  def draw_star(pix, s, speed)
    sx = @cx + s.x / s.z * @f
    sy = @cy + s.y / s.z * @f
    b = ((1.0 - s.z) * 1.4).clamp(0.12, 1.0)
    if speed > 0.008
      # streak back toward where the star was a few frames ago
      z0 = [s.z + speed * 6, 1.0].min
      tx = @cx + s.x / z0 * @f
      ty = @cy + s.y / z0 * @f
      n = [[(sx - tx).abs, (sy - ty).abs].max.ceil, 40].min
      n.times do |i|
        t = i.to_f / [n, 1].max
        plot(pix, sx + (tx - sx) * t, sy + (ty - sy) * t, s.tint, b * (1 - t) * 0.9)
      end
    end
    plot(pix, sx, sy, s.tint, b)
    if s.z < 0.3 # close stars are bigger
      plot(pix, sx + 1, sy, s.tint, b * 0.6)
      plot(pix, sx, sy + 1, s.tint, b * 0.6)
      plot(pix, sx + 1, sy + 1, s.tint, b * 0.4)
    end
    return if s.twinkle < 0.1
    k = s.twinkle
    [[1, 0], [-1, 0], [0, 1], [0, -1]].each { |dx, dy| plot(pix, sx + dx, sy + dy, WHITE, k * 0.8) }
    [[2, 0], [-2, 0], [0, 2], [0, -2], [3, 0], [-3, 0]].each { |dx, dy| plot(pix, sx + dx, sy + dy, WHITE, k * 0.35) }
  end

  def draw_comet(pix, c)
    sp = Math.hypot(c.vx, c.vy)
    ux = -c.vx / sp
    uy = -c.vy / sp
    n = c.len.ceil
    n.times do |i|
      t = i.to_f / n
      col = t < 0.15 ? WHITE : mix(GOLD, LOVE, t)
      a = (1 - t)**1.5
      x = c.x + ux * i
      y = c.y + uy * i
      plot(pix, x, y, col, a)
      plot(pix, x - uy, y + ux, col, a * 0.35) if t < 0.5 # a slightly wider tail near the head
    end
    [[1, 0], [-1, 0], [0, 1], [0, -1]].each { |dx, dy| plot(pix, c.x + dx, c.y + dy, WHITE, 0.6) }
  end

  def plot(pix, x, y, col, a)
    xi = x.to_i
    yi = y.to_i
    return if x < 0 || y < 0 || xi >= @pw || yi >= @ph || a <= 0.02
    k = yi * @pw + xi
    pix[k] = mix(pix[k], col, a > 1 ? 1.0 : a)
  end

  # --- planet: precomputed sprite (ring behind, sphere, ring in front, atmosphere halo) ---

  def build_planet
    @pr = [[@pw, @ph].min * 0.2, 4.0].max
    @pcx = @pw * 0.72
    @pcy = @ph * 0.64
    ca = Math.cos(TILT)
    sa = Math.sin(TILT)
    reach = 2.25 * @pr
    @sprite = [] # [pixel index, color, kind (:planet / :ring / :halo), alpha]
    ((@pcy - reach).floor..(@pcy + reach).ceil).each do |y|
      next if y < 0 || y >= @ph
      ((@pcx - reach).floor..(@pcx + reach).ceil).each do |x|
        next if x < 0 || x >= @pw
        dx = (x + 0.5 - @pcx) / @pr
        dy = (y + 0.5 - @pcy) / @pr
        u = dx * ca + dy * sa  # ring frame: u along the ring, v across it
        v = -dx * sa + dy * ca
        rr = Math.hypot(u, v / RING_SQUASH)
        ring = rr > 1.35 && rr < 2.15 && !(rr > 1.74 && rr < 1.8)
        d = Math.hypot(dx, dy)
        k = y * @pw + x
        if ring && (v > 0 || d >= 1.0) # front half of the ring, or back half where the planet doesn't hide it
          @sprite << [k, ring_color(rr, v > 0 ? 1.0 : 0.7), :ring, 1.0]
        elsif d < 1.0
          @sprite << [k, planet_color(dx, dy, v), :planet, 1.0]
        elsif d < 1.14
          @sprite << [k, FOAM, :halo, (1.14 - d) / 0.14 * 0.35]
        end
      end
    end
  end

  def planet_color(dx, dy, v)
    nz = Math.sqrt([1 - dx * dx - dy * dy, 0].max)
    lit = dx * LIGHT[0] + dy * LIGHT[1] + nz * LIGHT[2]
    shade = 0.12 + 0.95 * [lit, 0].max
    band = Math.sin(v * 9.0 + 0.5 * Math.sin(dx * 4.0)) # bands follow the ring plane
    c = band > 0.35 ? IRIS : (band < -0.5 ? LOVE : mix(PINE, IRIS, 0.45))
    c = mix(c, ROSE, 0.35) if (v * 9.0 + 0.5 * Math.sin(dx * 4.0)) % 6.28 < 0.4
    c = [c[0] * shade, c[1] * shade, c[2] * shade]
    rim = (1 - nz)**3 # thin bright atmosphere at the limb
    mix(c, FOAM, rim * 0.5)
  end

  def ring_color(rr, k)
    c = mix(GOLD, ROSE, (rr - 1.35) / 0.8)
    c = mix(c, BASE, 0.35) if Math.sin(rr * 38) > 0.55 # fine ringlets
    [c[0] * k, c[1] * k, c[2] * k]
  end

  def draw_planet(pix)
    g = @glow
    ring_cache = {}.compare_by_identity
    @sprite.each do |k, c, kind, a|
      case kind
      when :planet then pix[k] = c
      when :ring   then pix[k] = g > 0.03 ? (ring_cache[c] ||= mix(c, WHITE, g * 0.55)) : c
      else              pix[k] = mix(pix[k], c, a * (1 + g))
      end
    end
  end

  # moon on a tilted orbit around the planet; returns [x, y, depth] (depth < 0 = behind the planet)
  def moon_pos
    th = @tick * 0.012
    u = Math.cos(th) * 2.4 * @pr
    v = Math.sin(th) * 2.4 * @pr * RING_SQUASH
    ca = Math.cos(TILT)
    sa = Math.sin(TILT)
    [@pcx + u * ca - v * sa, @pcy + u * sa + v * ca, Math.sin(th)]
  end

  def draw_moon(pix, mx, my, _depth)
    r = [@pr * 0.2, 1.5].max
    ((my - r).floor..(my + r).ceil).each do |y|
      next if y < 0 || y >= @ph
      ((mx - r).floor..(mx + r).ceil).each do |x|
        next if x < 0 || x >= @pw
        dx = (x + 0.5 - mx) / r
        dy = (y + 0.5 - my) / r
        dd = dx * dx + dy * dy
        next if dd >= 1
        nz = Math.sqrt(1 - dd)
        lit = [dx * LIGHT[0] + dy * LIGHT[1] + nz * LIGHT[2], 0].max
        s = 0.1 + 0.9 * lit
        crater = Math.sin(dx * 7 + 1) * Math.sin(dy * 6) > 0.6 ? 0.8 : 1.0
        pix[y * @pw + x] = [0xd8 * s * crater, 0xd2 * s * crater, 0xe0 * s * crater]
      end
    end
  end

  def mix(a, b, k) = [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k]
end
