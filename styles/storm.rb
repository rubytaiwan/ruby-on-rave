# Overcast, stormy beach: heavy clouds racing overhead, a dark sea rolling in, foam washing up the sand, rain.
# /kick  = a big wave crashes: the waterline surges up the beach and throws spray
# /snare = lightning: a forked bolt strikes the far sea and the whole scene flickers
# /hat   = a gust of wind: the rain thickens and slants harder, the figure's scarf and coat whip in the wind
# A lone figure in a long coat stands on the sand in the middle, back to the viewer, watching the sea.
# /shadow = a translucent afterimage of the figure appears off to one side, either walking away toward the edge
#           or walking in toward the middle (the real one stays put)
# idle   = clouds drift, swells roll toward the shore, the swash runs up and back, rain keeps falling
# The sea aims for a painterly, long-exposure look: the far sea dissolves into mist at the horizon, the water is
# built from long perspective brush strokes (a stretched noise texture), one light behind the clouds lays a
# broken silver path on the water, and foam is thin translucent lace rather than solid white.
class StormStyle < VJ::Style
  WHITE       = [255, 255, 255].freeze
  SKY_TOP     = [0x1a, 0x1e, 0x26].freeze
  SKY_HORIZON = [0x55, 0x5d, 0x66].freeze
  CLOUD_DARK  = [0x14, 0x17, 0x1e].freeze
  CLOUD_LIGHT = [0x7a, 0x82, 0x8c].freeze
  SEA_FAR     = [0x3c, 0x46, 0x4c].freeze # the far sea is pale with mist (aerial perspective)
  SEA_NEAR    = [0x1b, 0x28, 0x2c].freeze # the near water is dark
  SHALLOW     = [0x4a, 0x4e, 0x46].freeze
  TROUGH      = [0x0e, 0x15, 0x19].freeze
  SHEEN       = [0x8a, 0x94, 0x9a].freeze # silver light on the water
  GLIMMER     = [0xc8, 0xcc, 0xc8].freeze
  HAZE        = [0x57, 0x5f, 0x68].freeze # matches the sky at the horizon
  GLOW        = [0xb4, 0xb0, 0xa6].freeze # light behind the clouds
  LACE        = [0xb6, 0xbe, 0xbe].freeze
  FOAM        = [0xd6, 0xdc, 0xda].freeze
  FIGURE      = [0x0b, 0x0d, 0x11].freeze
  RIM         = [0xa4, 0xac, 0xb2].freeze
  WET_SAND    = [0x3c, 0x38, 0x33].freeze
  DRY_SAND    = [0x74, 0x6a, 0x58].freeze
  RAIN        = [0xb4, 0xc0, 0xcc].freeze
  BOLT_GLOW   = [0xa8, 0xbc, 0xff].freeze
  FLASH       = [0xd4, 0xdc, 0xf4].freeze
  BOLT_FLICKER = [1.0, 0.35, 1.0, 0.85, 0.4, 0.9, 0.6, 0.35, 0.2, 0.1].freeze

  Drop = Struct.new(:x, :y, :speed, :len, :stop)
  Ghost = Struct.new(:x, :y, :fh, :dir, :age, :life)
  GHOST_LIFE = 72 # frames (~2.4 s)
  GHOST_ALPHA = 0.55


  def initialize(*)
    @tick = 0
    @surge = 0.0
    @surge_pos = 0.0
    @flash = 0.0
    @gust = 0.0
    @bolt = nil # [points, age]
    @spray = [] # [x, y, vx, vy, life]
    @splashes = [] # [x, y, life]
    @ghosts = []
    @q = {}
    super
  end

  def setup
    @pw, @ph = VJ.pixel_grid(w, h)
    @hy = [(@ph * 0.42).round, 2].max # horizon row
    @sy = @ph * 0.72                  # mean shoreline row
    @grain = Array.new(@pw * @ph) { rand }
    @lx = @pw * 0.62 # where the light breaks through, and its reflection on the sea
    build_texture
    build_clouds
    build_glow
    build_sea_rows
    build_sand
    @wet = Array.new(@pw, @sy + 4)
    @edge = Array.new(@pw, @sy)
    @base_drops = [@pw * @ph / 100, 15].max # halved: was / 50, min 30
    @drops = Array.new(@base_drops * 2) { spawn_drop(Drop.new, rand * @ph) }
    @spray.clear
    @splashes.clear
    @ghosts.clear
    @bolt = nil
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'
      @surge = [@surge + 0.8 * vel, 1.3].min
      (@pw / 3).times do
        x = rand(@pw)
        @spray << [x.to_f, @edge[x] - 1, rand(-0.5..0.5) - 0.3 * wind, -rand(0.8..2.2) * (0.6 + 0.4 * vel), 1.0]
      end
    when '/snare' then @bolt = [make_bolt, 0]
    when '/hat'   then @gust = [@gust + 0.3 * vel, 1.0].min
    when '/shadow' then spawn_ghost
    end
  end

  def update
    @tick += 1
    tm = @tick / 30.0
    @surge *= 0.93
    @surge_pos += (@surge - @surge_pos) * 0.25
    @gust *= 0.96
    @flash *= 0.6
    if @bolt
      i = BOLT_FLICKER[@bolt[1]]
      @flash = [@flash, i * 0.75].max if i
      @bolt[1] += 1
      @bolt = nil if @bolt[1] >= BOLT_FLICKER.size
    end

    reach = @ph * 0.13
    @pw.times do |x|
      e = @sy + 4.0 * Math.sin(tm * 0.45) + @surge_pos * reach +
          1.5 * Math.sin(x * 0.06 + tm * 0.7) + 0.8 * Math.sin(x * 0.17 - tm * 1.1)
      @edge[x] = e
      @wet[x] = [e + 1, @wet[x] - 0.03].max # the wet band dries back slowly
    end

    vx = wind
    @drops.each do |d|
      d.y += d.speed
      d.x += vx * d.speed
      next unless d.y >= d.stop || d.x < -2
      @splashes << [d.x, d.stop, 1.0] if d.stop > @hy && d.x >= 0 && rand < 0.5
      spawn_drop(d, -rand * 8)
    end
    @splashes.each { |s| s[2] -= 0.34 }
    @splashes.reject! { |s| s[2] <= 0 }
    @spray.each do |s|
      s[0] += s[2]; s[1] += s[3]; s[3] += 0.12; s[4] -= 0.045
    end
    @spray.reject! { |s| s[4] <= 0 }
    @ghosts.each { |g| g.age += 1 }
    @ghosts.reject! { |g| g.age >= g.life }
  end

  def render
    tm = @tick / 30.0
    pix = []
    off = (@tick * 0.35).to_i % @pw
    @cloud_rows.each { |row| pix.concat(off.zero? ? row : row.rotate(off)) }
    glow_cache = {}.compare_by_identity
    @glow.each do |k, lvl| # fixed light behind the moving clouds
      c = pix[k]
      pix[k] = (glow_cache[c] ||= [])[lvl] ||= q(mix(c, GLOW, lvl / 32.0 * 0.38))
    end
    (@hy...@ph).each { |y| pix.concat(lower_row(y, tm)) }
    if @flash > 0.03
      f = @flash * 0.5
      lit = {}.compare_by_identity
      pix.map! { |c| lit[c] ||= mix(c, FLASH, f) }
    end
    rim_a = 0.18 + 0.55 * @flash # backlight on the figure's edges, brighter in a lightning flash
    @rim = mix(FIGURE, RIM, rim_a)
    @rim_bright = mix(FIGURE, RIM, [rim_a + 0.2, 1.0].min)
    @ghosts.each { |g| draw_ghost(pix, g, tm) }
    draw_figure(pix, tm) # after the flash, so the figure stays a dark silhouette against the lit storm
    draw_bolt(pix) if @bolt
    draw_rain(pix)
    @splashes.each do |x, y, l|
      plot(pix, x, y, RAIN, l * 0.7)
      plot(pix, x - 1, y - 1, RAIN, l * 0.35)
      plot(pix, x + 1, y - 1, RAIN, l * 0.35)
    end
    @spray.each { |x, y, _, _, l| plot(pix, x, y, FOAM, l) }
    VJ.pixels(pix, @pw, @ph)
  end

  private

  def wind = -0.35 - 0.9 * @gust # horizontal drift of the rain per pixel fallen

  def spawn_drop(d, y)
    d.y = y
    d.x = rand * (@pw + @ph * 1.2) # extra width on the right: the wind carries drops leftward
    d.speed = rand(2.6..4.2)
    d.len = (d.speed * 1.3).round
    d.stop = rand < 0.35 ? rand * @ph : @hy + rand * (@ph - @hy) # most drops land on the sea or sand
    d
  end

  # --- sky ---

  def build_clouds
    lat = [4, 8, 16].map { |n| [n, Array.new(n * (n * @ph / @pw * 3 + 4)) { rand }] }
    cells = Array.new((@hy + 1) / 2) do |cy|
      y = cy * 2 + 1.0
      t = (y / @hy).clamp(0.0, 1.0)
      grad = mix(SKY_TOP, SKY_HORIZON, t**1.4)
      Array.new(@pw) do |x|
        n = 0.0
        amp = 0.55
        lat.each do |c, vals|
          n += amp * vnoise(vals, c, x * c.to_f / @pw, y * c.to_f / @pw * 2.4) # stretched wide
          amp *= 0.5
        end
        n /= 0.9625
        d = ((n - 0.3) / 0.45).clamp(0.0, 1.0)
        d = d * d * (3 - 2 * d)
        c = mix(grad, CLOUD_DARK, d * (0.9 - 0.35 * t))       # thick, dark undersides
        c = mix(c, CLOUD_LIGHT, ((0.45 - n) / 0.2).clamp(0.0, 1.0) * 0.55) # pale breaks between clouds
        c = mix(c, CLOUD_LIGHT, (1 - ((n - 0.5).abs / 0.04)).clamp(0.0, 1.0) * 0.18) # lit cloud rims
        q(c)
      end
    end
    @cloud_rows = Array.new(@hy) { |y| cells[y / 2] }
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

  # --- sea and beach ---

  # tileable, horizontally stretched fractal noise: sampled in perspective it reads as long brush strokes
  TEX_W = 256
  TEX_H = 128

  def build_texture
    octaves = [[6, 24], [12, 48], [24, 96]].map { |cx, cy| [cx, cy, Array.new(cx * cy) { rand }] }
    @tex = Array.new(TEX_W * TEX_H) do |k|
      x = k % TEX_W
      y = k / TEX_W
      n = 0.0
      amp = 0.55
      octaves.each do |cx, cy, vals|
        n += amp * vnoise2(vals, cx, cy, x * cx.to_f / TEX_W, y * cy.to_f / TEX_H)
        amp *= 0.5
      end
      n / 0.9625
    end
  end

  # value noise that wraps in both directions
  def vnoise2(vals, cx, cy, x, y)
    xi = x.floor
    yi = y.floor
    fx = x - xi
    fy = y - yi
    fx = fx * fx * (3 - 2 * fx)
    fy = fy * fy * (3 - 2 * fy)
    x0 = xi % cx; x1 = (xi + 1) % cx
    y0 = yi % cy; y1 = (yi + 1) % cy
    a = vals[y0 * cx + x0]; b = vals[y0 * cx + x1]
    c = vals[y1 * cx + x0]; d = vals[y1 * cx + x1]
    top = a + (b - a) * fx
    bot = c + (d - c) * fx
    top + (bot - top) * fy
  end

  # soft light behind the clouds, low over the sea: [pixel index, alpha]
  def build_glow
    gy = @hy * 0.82
    rx = @pw * 0.22
    ry = @hy * 0.55
    @glow = []
    @hy.times do |y|
      @pw.times do |x|
        d = ((x - @lx) / rx)**2 + ((y - gy) / ry)**2
        lvl = (Math.exp(-d * 2.2) * 32).round # alpha in 32 steps, so results can be cached
        @glow << [y * @pw + x, lvl] if lvl >= 2
      end
    end
  end

  def build_sea_rows
    @rows = (@hy...@ph).map do |y|
      t = (y - @hy).to_f / [@sy - @hy, 1].max # 0 at the horizon, 1 at the mean shoreline
      tc = t.clamp(0.0, 1.0)
      z = 1.0 / (t + 0.08)                   # perspective distance
      mist = (1 - t / 0.35).clamp(0.0, 1.0)**1.5 # the horizon dissolves into the sky
      [q(mix(SEA_FAR, SEA_NEAR, tc**0.7)), z, tc, mist, 0.08 * z + 0.25, @pw * (0.02 + 0.12 * tc)]
    end
  end

  def build_sand
    @dry = Array.new(@pw * @ph)
    @damp = Array.new(@pw * @ph)
    (@hy...@ph).each do |y|
      near = ((y - @sy) / (@ph - @sy)).clamp(0.0, 1.0) # lighter toward the viewer
      gw = @pw * (0.12 + 0.06 * near)
      @pw.times do |x|
        k = y * @pw + x
        g = (@grain[k] - 0.5) * 0.14
        @dry[k] = q(scale(mix(DRY_SAND, WHITE, near * 0.08), 1 + g))
        c = mix(WET_SAND, SKY_HORIZON, 0.12 + 0.1 * (1 - near)) # wet sand mirrors the sky...
        c = mix(c, SHEEN, Math.exp(-((x - @lx) / gw)**2) * 0.3)  # ...and the light on it
        @damp[k] = q(scale(c, 1 + g * 0.6))
      end
    end
  end

  SIN_N = 1024
  SIN_LUT = Array.new(SIN_N) { |i| Math.sin(i * 2 * Math::PI / SIN_N) }.freeze
  SIN_K = SIN_N / (2 * Math::PI)

  # one row of sea / sand. Scalar color math (no temporary arrays) because this runs for every pixel.
  def lower_row(y, tm)
    base, z, t, mist, us, gw = @rows[y - @hy]
    row = Array.new(@pw)
    tex = @tex
    trow = ((z * 5.0 + tm * 0.9) * 4).to_i % TEX_H * TEX_W # strokes drift toward the viewer
    uoff = tm * 2.0 + z * 13
    swell_t = z * 1.7 + tm * 1.25
    swell_k = 0.25 + 0.45 * t
    crest_k = 0.16 * (0.3 + t)
    lace_t = t > 0.5 ? (t - 0.5) * 2 : 0.0
    cx = @pw / 2.0
    fth = 2.0 + @surge_pos * 2.5
    br, bg, bb = base
    tr, tg, tb = TROUGH
    sr, sg, sb = SHEEN
    k0 = y * @pw
    @pw.times do |x|
      e = @edge[x]
      if y >= e
        k = k0 + x
        row[x] = y < @wet[x] ? @damp[k] : @dry[k]
        next
      end
      n = tex[trow + (((x - cx) * us + uoff).to_i & (TEX_W - 1))]
      sw = SIN_LUT[((swell_t + n * 1.4) * SIN_K).to_i & (SIN_N - 1)] # broad swells, shaped by the texture
      if sw < 0
        f = -sw * swell_k
        r = br + (tr - br) * f; g = bg + (tg - bg) * f; b = bb + (tb - bb) * f
      else
        f = sw * sw * crest_k
        r = br + (sr - br) * f; g = bg + (sg - bg) * f; b = bb + (sb - bb) * f
      end
      if n > 0.6 # fine strokes of light
        f = (n - 0.6) * 1.5
        r += (sr - r) * f; g += (sg - g) * f; b += (sb - b) * f
      end
      dx = (x - @lx) / gw
      if dx < 2.6 && dx > -2.6 # the light's reflection: a broken silver path
        f = Math.exp(-dx * dx) * ((n - 0.42) * 2.2).clamp(0.0, 1.0) * 0.75
        r, g, b = blend(r, g, b, GLIMMER, f) if f > 0.015
      end
      r, g, b = blend(r, g, b, LACE, (n - 0.58) * 2.2 * lace_t) if lace_t > 0 && sw > 0.8 && n > 0.58 # breaking crests
      dist = e - y
      if dist < 12
        r, g, b = blend(r, g, b, SHALLOW, (1 - dist / 12.0) * 0.45)
        if dist < fth # the swash edge: translucent, lacy foam
          a = 0.45 + 0.5 * (1 - dist / fth)
          r, g, b = n > 0.38 ? blend(r, g, b, FOAM, a) : blend(r, g, b, LACE, a * 0.4)
        elsif (n - 0.5).abs < 0.03 # lace left on the water as the wave pulls back
          r, g, b = blend(r, g, b, LACE, 0.45 * (1 - (dist - fth) / (12 - fth)))
        end
      end
      r, g, b = blend(r, g, b, HAZE, mist) if mist > 0
      row[x] = qrgb(r, g, b)
    end
    row
  end

  def blend(r, g, b, c, f) = [r + (c[0] - r) * f, g + (c[1] - g) * f, b + (c[2] - b) * f]

  # --- the figure: seen from behind, a silhouette with a thin rim of backlight ---
  # Shapes use the figure's own coordinates, in units of its standing height: u right, v up, 0 = the feet.
  # The real figure and its /shadow afterimages are built from the same parts, so they read as one person.

  # head, neck, long coat and scarf; bow lowers the head, flare widens the coat's hem
  def upper_at?(u, v, sway, tm, bow = 0.0, flare = 0.0)
    hv = 0.92 - bow
    return true if (u / 0.072)**2 + ((v - hv) / 0.08)**2 < 1              # head
    return true if v > 0.8 && v < hv - 0.04 && u.abs < 0.04               # neck
    if v > 0.36 && v < 0.85                                              # long coat
      t = (0.85 - v) / 0.49 # 0 at the shoulders, 1 at the hem
      hw = 0.15 + (0.03 + flare) * t
      hw *= Math.sqrt(1 - ((v - 0.8) / 0.05)**2) * 0.45 + 0.55 if v > 0.8 # rounded shoulders
      shift = -sway * t * t * 0.07                                        # the hem is pushed by the wind
      return true if (u - shift).abs < hw
      return true if t > 0.75 && u < shift - hw && u > shift - hw - sway * 0.05 * (t - 0.75) / 0.25 &&
                     Math.sin(v * 90 + tm * 9) > -0.3                     # the hem's leading edge flutters
    end
    len = 0.16 + 0.2 * sway                                              # scarf end, blown to the left
    if u < -0.03 && u > -len
      k = -u / len
      c = 0.82 - bow - 0.06 * k + 0.04 * k * Math.sin(u * 22 + tm * 10)
      return true if (v - c).abs < 0.034 * (1 - 0.45 * k)
    end
    false
  end

  def legs_at?(u, v)
    return false if v > 0.38
    w = 0.05 - 0.012 * (0.38 - v) / 0.38
    return true if (u + 0.055).abs < w || (u - 0.055).abs < w
    v < 0.03 && ((u + 0.06).abs < 0.055 || (u - 0.05).abs < 0.055) # shoes
  end

  # walking toward dir (seen from behind): legs alternate, heel lifts on the trailing foot
  def walking_legs_at?(u, v, dir, phase)
    return false if v > 0.4
    s = Math.sin(phase)
    [[0.03, s], [-0.03, -s]].each do |hx, st|
      fx = dir * 0.12 * st
      fv = st < 0 ? -st * 0.05 : 0.0
      return true if seg_d2(u, v, hx, 0.38, fx, fv + 0.03) < 0.045**2
      return true if ((u - fx - dir * 0.025) / 0.06)**2 + ((v - fv - 0.015) / 0.028)**2 < 1 # shoe
    end
    false
  end

  def figure_at?(u, v, sway, tm) = upper_at?(u, v, sway, tm) || legs_at?(u, v)

  def sway_now(tm) = 0.45 + 0.9 * @gust + 0.12 * Math.sin(tm * 1.7)

  # Rasterizes a shape over the pixel box, then paints it: rim light on the top / right edges, dark inside.
  # The block maps a pixel center (px, py) to true / false. alpha < 1 blends it in (afterimages), with faint
  # scanlines and a weaker echo copy offset by `echo` pixels.
  # reflect: feet row of a figure whose mirror image should show on wet sand.
  def draw_shape(pix, x0, x1, y0, y1, alpha: 1.0, echo: 0, reflect: nil)
    x0 = x0.floor.clamp(0, @pw - 1); x1 = x1.ceil.clamp(0, @pw - 1)
    y0 = y0.floor.clamp(0, @ph - 1); y1 = y1.ceil.clamp(0, @ph - 1)
    bw = x1 - x0 + 3 # one pixel of padding on every side, for the edge test
    bh = y1 - y0 + 3
    mask = Array.new(bw * bh, false)
    (y0..y1).each do |y|
      row = (y - y0 + 1) * bw - x0 + 1
      (x0..x1).each { |x| mask[row + x] = true if yield(x + 0.5, y + 0.5) }
    end
    (y0..y1).each do |y|
      flicker = alpha < 1 && (y + @tick / 2) % 4 == 0 ? 0.82 : 1.0 # faint drifting scanlines on afterimages
      row = (y - y0 + 1) * bw - x0 + 1
      (x0..x1).each do |x|
        m = row + x
        k = y * @pw + x
        if mask[m]
          c = !mask[m - bw] ? @rim_bright : (!mask[m + 1] ? @rim : FIGURE) # the light is ahead, high and right
          pix[k] = alpha >= 1 ? c : mix(pix[k], c, alpha * flicker)
          next unless reflect
          ry = (reflect + (reflect - y) * 0.85).to_i # faint reflection on the wet sand / water
          next if ry >= @ph || ry < 0 || ry >= @wet[x]
          kr = ry * @pw + x
          pix[kr] = mix(pix[kr], FIGURE, 0.38 * alpha * (1 - (ry - reflect) / (reflect - y0 + 1)).clamp(0.0, 1.0))
        elsif echo != 0 && mask[m - echo]
          pix[k] = mix(pix[k], FIGURE, alpha * flicker * 0.3) # the afterimage's echo
        end
      end
    end
  end

  def draw_figure(pix, tm)
    fh = height_at(@ph * 0.9)
    fx = @pw / 2.0
    fy = @ph * 0.9 # feet
    sway = sway_now(tm)
    draw_shape(pix, fx - fh * 0.6, fx + fh * 0.3, fy - fh, fy, reflect: fy) do |px, py|
      figure_at?((px - fx) / fh, (fy - py) / fh, sway, tm)
    end
  end

  # --- afterimages (/shadow): the same figure off to one side, walking away or walking in ---

  # standing height in pixels for a figure whose feet are at row y (shrinks toward the horizon)
  def height_at(y) = [@ph * 0.4 * (y - @hy) / (@ph * 0.9 - @hy), 3.0].max

  def spawn_ghost
    side = rand < 0.5 ? -1 : 1 # which side of the real figure it appears on
    y = @ph * rand(0.84..0.95)
    x, dir =
      if rand < 0.5
        [@pw * (0.5 + side * rand(0.2..0.36)), side]   # walking away: further out toward that side
      else
        [@pw * (0.5 + side * rand(0.4..0.48)), -side] # walking in: from near the edge toward the middle
      end
    @ghosts.shift if @ghosts.size >= 3
    @ghosts << Ghost.new(x, y, height_at(y), dir, 0, GHOST_LIFE)
  end

  # walking toward g.dir, leaning into the walk, leaving a faint trail
  def draw_ghost(pix, g, tm)
    t = g.age.to_f / g.life
    alpha = GHOST_ALPHA * [t / 0.12, 1.0, (1 - t) / 0.35].min.clamp(0.0, 1.0) # fade in, hold, fade out
    return if alpha < 0.02
    fh = g.fh
    sway = sway_now(tm)
    ox = g.x + g.dir * t * 1.1 * fh # distance walked over its life (the stride rate is set by phase below)
    oy = g.y
    phase = g.age * 0.22
    echo = -g.dir * [2, (fh * 0.08).round].max # the trail is left behind
    draw_shape(pix, ox - fh * 0.6, ox + fh * 0.4, oy - fh, oy, alpha: alpha, echo: echo) do |px, py|
      u = (px - ox) / fh
      v = (oy - py) / fh + 0.012 * Math.cos(phase * 2).abs # a slight bob in the step
      upper_at?(u - g.dir * 0.06 * v, v, sway, tm) || walking_legs_at?(u, v, g.dir, phase)
    end
  end

  # squared distance from (px, py) to the segment (ax, ay)-(bx, by)
  def seg_d2(px, py, ax, ay, bx, by)
    dx = bx - ax
    dy = by - ay
    l2 = dx * dx + dy * dy
    t = l2.zero? ? 0.0 : (((px - ax) * dx + (py - ay) * dy) / l2).clamp(0.0, 1.0)
    ex = px - ax - t * dx
    ey = py - ay - t * dy
    ex * ex + ey * ey
  end

  # --- lightning ---

  def make_bolt
    pts = []
    x = rand(@pw * 0.12..@pw * 0.88)
    y = rand(0.0..@hy * 0.15)
    target = @hy + 1.0
    lean = rand(-0.6..0.6)
    while y < target
      ny = [y + rand(1.5..3.5), target].min
      nx = x + lean + rand(-2.2..2.2)
      line(pts, x, y, nx, ny)
      if rand < 0.13 && ny < target - 4 # a branch that peters out
        bx = nx; by = ny
        dir = rand < 0.5 ? -1 : 1
        rand(4..10).times do
          bny = by + rand(1.0..2.5)
          break if bny >= target
          bnx = bx + dir * rand(0.8..2.5)
          line(pts, bx, by, bnx, bny)
          bx = bnx; by = bny
        end
      end
      x = nx; y = ny
    end
    pts.uniq
  end

  def line(pts, x0, y0, x1, y1)
    n = [(x1 - x0).abs, (y1 - y0).abs].max.ceil
    n = 1 if n < 1
    (0..n).each { |i| pts << [(x0 + (x1 - x0) * i / n).round, (y0 + (y1 - y0) * i / n).round] }
  end

  def draw_bolt(pix)
    i = BOLT_FLICKER[@bolt[1]] || 0
    return if i < 0.15
    pts = @bolt[0]
    pts.each do |x, y|
      plot(pix, x - 1, y, BOLT_GLOW, i * 0.45)
      plot(pix, x + 1, y, BOLT_GLOW, i * 0.45)
    end
    pts.each { |x, y| plot(pix, x, y, WHITE, i) }
  end

  # --- rain ---

  def draw_rain(pix)
    vx = wind
    n = @base_drops + (@gust * @base_drops).to_i
    @drops.first(n).each do |d|
      d.len.times do |i|
        a = 0.42 - 0.07 * i
        plot(pix, d.x - vx * i, d.y - i, RAIN, a) if a > 0.05
      end
    end
  end

  def plot(pix, x, y, col, a)
    xi = x.to_i
    yi = y.to_i
    return if x < 0 || y < 0 || xi >= @pw || yi >= @ph
    k = yi * @pw + xi
    pix[k] = mix(pix[k], col, a > 1 ? 1.0 : a)
  end

  # quantize so the scene reuses a small set of color arrays (fewer distinct colors = smaller frames)
  def q(c) = qrgb(c[0], c[1], c[2])

  def qrgb(r, g, b)
    r = r.to_i >> 3; g = g.to_i >> 3; b = b.to_i >> 3
    r = r < 0 ? 0 : (r > 31 ? 31 : r)
    g = g < 0 ? 0 : (g > 31 ? 31 : g)
    b = b < 0 ? 0 : (b > 31 ? 31 : b)
    key = (r << 10) | (g << 5) | b
    @q[key] ||= [r << 3, g << 3, b << 3].freeze
  end

  def scale(c, k) = [c[0] * k, c[1] * k, c[2] * k]

  def mix(a, b, k) = [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k]
end
