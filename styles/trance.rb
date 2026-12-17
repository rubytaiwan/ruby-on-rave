# Uplifting trance: above a sea of clouds at sunrise. A navy-to-violet sky melts into magenta and gold at the
# horizon, a huge sun sits on the cloud tops with slowly turning god rays fanning across the sky, three layers
# of backlit cumulus (gold silver-lining rims) drift past at different speeds, warm light motes float upward
# and a few last stars hang high up.
# /kick  = the sun pulses and its corona swells, the rays brighten and reach further, cloud rims flare,
#          a horizontal lens streak flashes; a kick right after a snare roll (the drop) releases the build:
#          white-gold flash, expanding light rings from the sun, a shower of sparks, energy resets
# /snare = build-up energy (each hit adds vel, decays slowly): the horizon burns hotter, rays spin faster
#          and longer, motes rise faster and denser, cloud rims warm up
# /hat   = stars twinkle with a cross, sparkles flicker along the cloud edges
# idle   = rays rotate, clouds drift (parallax), motes float, stars shimmer, the sun breathes
class TranceStyle < VJ::Style
  # sky ramp, top of the sky (0.0) to the horizon right under the sun (1.0)
  RAMP = [
    [0.00, [0x08, 0x0a, 0x2a]],
    [0.22, [0x1c, 0x18, 0x56]],
    [0.42, [0x3e, 0x1e, 0x76]],
    [0.58, [0x7a, 0x26, 0x8a]],
    [0.70, [0xc2, 0x3a, 0x82]],
    [0.80, [0xec, 0x66, 0x6a]],
    [0.88, [0xfc, 0x9a, 0x50]],
    [0.94, [0xff, 0xc8, 0x6a]],
    [0.98, [0xff, 0xe8, 0xa8]],
    [1.00, [0xff, 0xf8, 0xe0]]
  ].freeze
  RAY       = [0xff, 0xe4, 0xb0].freeze
  SUN_CORE  = [0xff, 0xff, 0xf4].freeze
  SUN_MID   = [0xff, 0xf0, 0xa8].freeze
  SUN_EDGE  = [0xff, 0xc0, 0x50].freeze
  WHITE     = [255, 255, 255].freeze
  STAR      = [0xe8, 0xec, 0xff].freeze
  MOTE      = [0xff, 0xe6, 0xa8].freeze
  MOTE_HOT  = [0xff, 0xfa, 0xe8].freeze
  SPARK     = [0xff, 0xd8, 0x80].freeze
  FLASH     = [0xff, 0xe2, 0xa0].freeze
  WARM      = [0xff, 0xb8, 0x5a].freeze
  COOL      = [0x4a, 0x3a, 0x9a].freeze
  # clouds: [shadow, body, lit top, rim], back layer (hazy, pale) to front layer (deep, backlit)
  CLOUDS = [
    [[0xa0, 0x5a, 0x9c], [0xd2, 0x80, 0xa4], [0xfa, 0xb4, 0xa0], [0xff, 0xec, 0xc0]],
    [[0x5c, 0x2e, 0x7e], [0x9a, 0x4c, 0x96], [0xe4, 0x84, 0x9a], [0xff, 0xd4, 0x8a]],
    [[0x22, 0x14, 0x4a], [0x4a, 0x26, 0x6e], [0x9c, 0x4a, 0x8c], [0xff, 0xb8, 0x6a]]
  ].freeze
  CLOUD_SPEED = [0.06, 0.16, 0.34].freeze # pixels per frame, back to front
  SHADES = 8      # cloud shade levels: 0..5 body (dark to lit), 6 = just under the rim, 7 = rim
  FLARES = 6      # precomputed cloud flare levels
  BUCKETS = 10    # cloud palettes by horizontal distance from the sun
  ELEVELS = 8     # sky palettes by energy
  RLEVELS = 9     # ray brightness levels
  RAMP_N = 64
  ANG = 720       # god-ray angle bins
  DROP_MIN = 0.35 # energy a kick must find to count as the drop
  DROP_GAP = 8    # frames without a snare before a kick can be the drop...
  KICK_GAP = 24   # ...or frames without a kick (kicks coming back after the roll)

  Star = Struct.new(:x, :y, :b, :twinkle, :phase)
  Mote = Struct.new(:x, :y, :vy, :life, :age, :big, :phase)
  Spark = Struct.new(:x, :y, :vx, :vy, :life)
  Sparkle = Struct.new(:x, :y, :life)
  Ring = Struct.new(:r, :life, :speed)

  def initialize(*)
    @tick = 0
    @kick = 0.0
    @energy = 0.0
    @snap = 0.0      # short flicker on each snare hit
    @burst = 0.0     # drop flash
    @last_snare = -1000
    @last_kick = -1000
    @rot1 = rand * ANG
    @rot2 = rand * ANG
    @motes = []
    @sparks = []
    @sparkles = []
    @rings = []
    @drift = [rand * 1000, rand * 1000, rand * 1000]
    super
  end

  def setup
    @pw, @ph = VJ.pixel_grid(w, h)
    @qcache = {}
    @flash_cache = {}
    @sb = (@ph * 0.6).round                       # back cloud baseline = horizon
    @sun_cx = @pw * 0.5
    @sun_r = [[@pw * 0.11, @ph * 0.17].min, 4.0].max
    @sun_cy = @sb - @sun_r * 0.5
    @motes.clear
    @sparks.clear
    @sparkles.clear
    @rings.clear
    build_sky
    build_rays
    build_sun
    build_stars
    build_clouds
    (@pw * @ph / 260).times { @motes << new_mote(rand * @ph) }
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'
      if @energy > DROP_MIN && (@tick - @last_snare >= DROP_GAP || @tick - @last_kick >= KICK_GAP)
        drop
      else
        @kick = [@kick + 0.9 * vel, 1.2].min
      end
      @last_kick = @tick
    when '/snare'
      @energy = [@energy + 0.045 * vel, 1.0].min
      @snap = [@snap + 0.5 * vel, 1.0].min
      @last_snare = @tick
    when '/hat'
      (2 + 3 * vel).to_i.times { s = @stars.sample; s.twinkle = 1.0 if s }
      (2 + 4 * vel).to_i.times { add_sparkle }
    end
  end

  def update
    @tick += 1
    @kick *= 0.86
    @snap *= 0.7
    @burst *= 0.94
    @energy *= 0.992
    e = @energy
    @rot1 = (@rot1 + 0.12 + 2.6 * e + 1.5 * @burst) % ANG
    @rot2 = (@rot2 - 0.07 - 1.2 * e - 0.8 * @burst) % ANG
    3.times { |i| @drift[i] += CLOUD_SPEED[i] * (1 + 0.6 * e + 2.0 * @burst) }
    @stars.each { |s| s.twinkle *= 0.85 }

    # motes: denser and faster as the energy builds
    rate = @pw * @ph / 260.0 / 300 * (1 + 4 * e + 3 * @burst)
    n = rate.floor + (rand < rate % 1 ? 1 : 0)
    n.times { @motes << new_mote(@ph + 1) }
    speed = 1 + 3.5 * e + 2.5 * @burst
    @motes.each do |m|
      m.y += m.vy * speed
      m.x += Math.sin(@tick * 0.04 + m.phase) * 0.12
      m.age += 1
    end
    @motes.reject! { |m| m.y < -2 || m.age > m.life }

    @sparks.each do |s|
      s.x += s.vx
      s.y += s.vy
      s.vx *= 0.97
      s.vy = s.vy * 0.97 + 0.03
      s.life *= 0.955
    end
    @sparks.reject! { |s| s.life < 0.04 || s.x < -2 || s.x > @pw + 2 || s.y > @ph + 2 }
    @sparkles.each { |s| s.life *= 0.8 }
    @sparkles.reject! { |s| s.life < 0.05 }
    @rings.each { |r| r.r += r.speed; r.speed *= 0.985; r.life *= 0.95 }
    @rings.reject! { |r| r.life < 0.04 }
  end

  def render
    pix = Array.new(@pw * @ph)
    draw_sky(pix)
    @stars.each { |s| draw_star(pix, s) }
    draw_sun(pix)
    draw_streak(pix)
    3.times { |i| draw_clouds(pix, i) }
    @sparkles.each { |s| draw_sparkle(pix, s) }
    @motes.each { |m| draw_mote(pix, m) }
    @rings.each { |r| draw_ring(pix, r) }
    @sparks.each { |s| draw_spark(pix, s) }
    flash(pix) if @burst > 0.12
    VJ.pixels(pix, @pw, @ph)
  end

  private

  # --- the drop: release the built-up energy in one burst ---

  def drop
    e = @energy
    @burst = [0.6 + 0.5 * e, 1.0].min
    @kick = 1.2
    @energy = 0.0
    @rings << Ring.new(@sun_r, 1.0, 2.2 + 1.5 * e)
    @rings << Ring.new(@sun_r * 0.6, 0.7, 1.5 + 1.0 * e)
    (50 + 90 * e).to_i.times do
      a = -rand * Math::PI * 1.1 + Math::PI * 0.05 # mostly upward and sideways
      v = rand(0.6..2.6) * (1 + e)
      @sparks << Spark.new(@sun_cx + Math.cos(a) * @sun_r * 0.8, @sun_cy + Math.sin(a) * @sun_r * 0.8,
                           Math.cos(a) * v, Math.sin(a) * v * 0.8, rand(0.7..1.0))
    end
    (@pw * @ph / 120).times { @motes << new_mote(@sb + rand * (@ph - @sb)) }
  end

  # --- sky: per-pixel ramp index (altitude + sun halo) and god-ray falloff, all prebuilt ---

  def ramp(u)
    u = u.clamp(0.0, 1.0)
    i = RAMP.rindex { |t, _| t <= u } || 0
    i = RAMP.size - 2 if i >= RAMP.size - 1
    (t0, c0), (t1, c1) = RAMP[i], RAMP[i + 1]
    mix(c0, c1, ((u - t0) / (t1 - t0)).clamp(0.0, 1.0))
  end

  def build_sky
    n = @sb * @pw
    @hidx = Array.new(n)
    @ab = Array.new(n)
    @fall = Array.new(n)
    @glow = Array.new(n)
    maxd = Math.hypot(@pw * 0.5, @sun_cy) * 1.1
    r = @sun_r
    @sb.times do |y|
      u = y.to_f / [@sb - 1, 1].max
      @pw.times do |x|
        k = y * @pw + x
        dx = x + 0.5 - @sun_cx
        dy = y + 0.5 - @sun_cy
        d = Math.hypot(dx, dy)
        halo = d > r ? 0.42 * Math.exp(-(d - r) / (r * 1.6)) : 0.42
        band = 0.12 * Math.exp(-dx.abs / (@pw * 0.35)) * u**3 # warm glow along the horizon
        @hidx[k] = (((u**1.5) * 0.8 + halo + band).clamp(0.0, 1.0) * (RAMP_N - 1)).round
        @ab[k] = ((Math.atan2(dy, dx) + Math::PI) / (2 * Math::PI) * ANG).to_i % ANG
        f = (1 - d / maxd).clamp(0.0, 1.0)**1.3 * ((d - r * 0.9) / (r * 0.8)).clamp(0.0, 1.0)
        @fall[k] = dy > 1 ? 0.0 : f
        @glow[k] = d > r ? Math.exp(-(d - r) / (r * 0.45)) : 1.0
      end
    end
    # sky palettes: [energy][ramp index][ray level]; energy pushes the lower sky toward a hotter blaze
    @sky_tab = Array.new(ELEVELS) do |el|
      e = el / (ELEVELS - 1.0)
      Array.new(RAMP_N) do |i|
        u = i / (RAMP_N - 1.0)
        base = ramp(u + e * 0.22 * u * u)
        base = mix(base, WARM, e * 0.18 * u**3)
        Array.new(RLEVELS) { |l| q(mix(base, RAY, l / (RLEVELS - 1.0) * (0.28 + 0.4 * u))) }
      end
    end
  end

  # two ray fans (one turning each way) as angle -> intensity tables, doubled so offsets never wrap
  def build_rays
    @p1 = ray_pattern(13, 0.018..0.05, 0.6..1.0)
    @p2 = ray_pattern(8, 0.04..0.09, 0.25..0.5)
  end

  def ray_pattern(n, widths, strengths)
    rays = Array.new(n) { |i| [(i + rand * 0.7) / n * 2 * Math::PI, rand(widths), rand(strengths)] }
    pat = Array.new(ANG) do |b|
      a = b.to_f / ANG * 2 * Math::PI
      rays.sum do |ra, wd, st|
        da = ((a - ra + Math::PI) % (2 * Math::PI) - Math::PI).abs
        da < wd ? st * (1 - da / wd)**1.4 : 0.0
      end
    end
    pat + pat
  end

  def draw_sky(pix)
    el = ((@energy * 0.85 + @burst + @snap * 0.08) * (ELEVELS - 1)).round
    el = ELEVELS - 1 if el > ELEVELS - 1
    tab = @sky_tab[el]
    p1 = @p1
    p2 = @p2
    o1 = @rot1.to_i
    o2 = @rot2.to_i
    hidx = @hidx
    ab = @ab
    fall = @fall
    glow = @glow
    top = RLEVELS - 1
    gain = top * (0.75 + 0.45 * @kick + 0.6 * @energy + 1.2 * @burst + 0.08 * Math.sin(@tick * 0.03))
    halo = top * (0.9 * @kick + 1.5 * @burst)
    (@sb * @pw).times do |k|
      f = fall[k]
      lvl = f > 0 ? ((p1[ab[k] + o1] + p2[ab[k] + o2]) * f * gain).to_i : 0
      lvl += (glow[k] * halo).to_i if halo > 0.3
      lvl = top if lvl > top
      pix[k] = tab[hidx[k]][lvl]
    end
  end

  # --- stars: only in the dark top of the sky ---

  def build_stars
    @stars = []
    n = [@pw * @sb / 110, 14].max
    n.times do
      x = rand * @pw
      y = rand * @sb * 0.42
      next if Math.hypot(x - @sun_cx, y - @sun_cy) < @sun_r * 2.5
      @stars << Star.new(x, y, rand(0.25..0.85) * (1 - y / (@sb * 0.45)), 0.0, rand * 6.28)
    end
  end

  def draw_star(pix, s)
    b = s.b * (0.7 + 0.3 * Math.sin(@tick * 0.05 + s.phase)) * (1 - @burst * 0.7)
    plot(pix, s.x, s.y, STAR, b)
    return if s.twinkle < 0.1
    k = s.twinkle
    [[1, 0], [-1, 0], [0, 1], [0, -1]].each { |dx, dy| plot(pix, s.x + dx, s.y + dy, STAR, k * 0.75) }
    [[2, 0], [-2, 0], [0, 2], [0, -2]].each { |dx, dy| plot(pix, s.x + dx, s.y + dy, STAR, k * 0.3) }
    plot(pix, s.x, s.y, WHITE, k)
  end

  # --- sun: radial gradient disc; the clouds drawn later hide its lower part ---

  def build_sun
    @sun = [] # [pixel index, distance / radius]
    rr = @sun_r * 1.35
    ((@sun_cy - rr).floor..(@sun_cy + rr).ceil).each do |y|
      next if y < 0 || y >= @ph
      ((@sun_cx - rr).floor..(@sun_cx + rr).ceil).each do |x|
        next if x < 0 || x >= @pw
        d = Math.hypot(x + 0.5 - @sun_cx, y + 0.5 - @sun_cy) / @sun_r
        @sun << [y * @pw + x, d] if d < 1.35
      end
    end
    @sun_pal = Array.new(16) do |i|
      t = i / 15.0
      t < 0.55 ? q(mix(SUN_CORE, SUN_MID, t / 0.55)) : q(mix(SUN_MID, SUN_EDGE, (t - 0.55) / 0.45))
    end
  end

  def draw_sun(pix)
    scale = 1 + 0.025 * Math.sin(@tick * 0.04) + 0.09 * @kick + 0.06 * @energy + 0.12 * @burst
    hot = (0.5 * @kick + @burst).clamp(0.0, 1.0)
    pal = @sun_pal
    @sun.each do |k, d|
      t = d / scale
      next if t > 1
      i = (t * t * 15 * (1 - 0.6 * hot)).round
      pix[k] = pal[i]
    end
  end

  # horizontal anamorphic streak through the sun on kicks and the drop
  def draw_streak(pix)
    a = 0.45 * @kick + 0.8 * @burst + 0.25 * @energy
    return if a < 0.06
    len = @pw * (0.12 + 0.25 * @kick + 0.4 * @burst + 0.15 * @energy)
    y = @sun_cy.round
    x0 = [(@sun_cx - len).floor, 0].max
    x1 = [(@sun_cx + len).ceil, @pw - 1].min
    (x0..x1).each do |x|
      t = 1 - (x + 0.5 - @sun_cx).abs / len
      next if t <= 0
      plot(pix, x, y, WHITE, a * t * t)
      plot(pix, x, y - 1, FLASH, a * t**3 * 0.45)
      plot(pix, x, y + 1, FLASH, a * t**3 * 0.45)
    end
  end

  # --- clouds: three wrapping tiles of overlapping puffs, scrolled at different speeds ---
  # each tile column stores [top row, shade levels]; palettes depend on flare and distance from the sun

  def build_clouds
    s = @ph / 90.0
    @tw = [@pw * 2, 64].max
    specs = [
      # baseline row, clump radius range, clump spacing
      [@sb, (4.0 * s)..(7.0 * s), 11.0 * s],
      [(@sb + (@ph - @sb) * 0.4).round, (6.0 * s)..(10.0 * s), 17.0 * s],
      [(@sb + (@ph - @sb) * 0.78).round, (9.0 * s)..(14.0 * s), 26.0 * s]
    ]
    @layers = specs.map { |base, rr, sp| cloud_tile(base, rr, sp) }
    @xbucket = Array.new(@pw) do |x|
      [((x + 0.5 - @sun_cx).abs / (@pw * 0.5) * BUCKETS).to_i, BUCKETS - 1].min
    end
    @cpal = CLOUDS.each_with_index.map do |cols, li|
      Array.new(FLARES) do |f|
        fl = f / (FLARES - 1.0)
        Array.new(BUCKETS) do |b|
          near = 1 - b / (BUCKETS - 1.0) # 1 next to the sun
          Array.new(SHADES) { |sh| cloud_color(cols, li, sh, fl, near) }
        end
      end
    end
  end

  def cloud_color(cols, li, sh, fl, near)
    shadow, body, lit, rim = cols
    c = if sh <= 2 then mix(shadow, body, sh / 2.0)
        elsif sh <= 5 then mix(body, lit, (sh - 2) / 3.0)
        elsif sh == 6 then mix(lit, rim, 0.45)
        else rim
        end
    c = mix(c, COOL, 0.22 * (1 - near) * (sh < 6 ? 1 : 0.5))     # far from the sun: cooler
    c = mix(c, WARM, 0.18 * near**2 * (sh / 7.0) * (3 - li) / 3) # near the sun: warmer
    if sh >= 6
      c = mix(c, WHITE, (0.3 * near**1.5 + 0.55 * fl) * (sh == 7 ? 1 : 0.6))
    else
      c = mix(c, lit, 0.35 * fl * (sh / 5.0))
    end
    q(c)
  end

  # cumulus clumps: a big dome, smaller shoulders and a few bumps on top, along a gently waving baseline
  def cloud_tile(base, rr, spacing)
    tw = @tw
    waves = Array.new(2) { |i| [rand(1.0..2.5) * rr.first * 0.25, (i + 1) * 2, rand * 6.28] }
    wave = ->(x) { waves.sum { |amp, k, ph| amp * Math.sin(x * k * 2 * Math::PI / tw + ph) } }
    puffs = []
    x = rand * spacing
    while x < tw + 1e-9 && puffs.size < 400
      r = rand(rr)
      r *= 1.3 if rand < 0.2 # an occasional towering dome
      b = base + wave.(x)
      puffs << [x, b - r * 0.3, r]
      [-1, 1].each { |sd| puffs << [x + sd * r * rand(0.7..1.0), b - r * rand(-0.05..0.12), r * rand(0.5..0.7)] }
      rand(1..3).times do
        tr = r * rand(0.32..0.5)
        puffs << [x + r * rand(-0.55..0.55), b - r * rand(1.0..1.2), tr]
      end
      # small low puffs filling the gap to the next clump
      puffs << [x + spacing * 0.5, b + r * 0.1, r * rand(0.35..0.5)]
      x += spacing * rand(0.8..1.3)
    end
    # puffs that reach lower sit in front
    puffs.sort_by! { |_, cy, r| cy + r }
    owner = Array.new(tw) { Array.new(@ph) }
    puffs.each_with_index do |(px, cy, r), pi|
      ((cy - r).floor..(cy + r).ceil).each do |y|
        next if y < 0 || y >= @ph
        dy = y + 0.5 - cy
        span = r * r - dy * dy
        next if span < 0
        hw = Math.sqrt(span)
        ((px - hw).floor..(px + hw).ceil).each do |xx|
          dx = xx + 0.5 - px
          next if dx * dx + dy * dy > r * r
          owner[xx % tw][y] = pi
        end
      end
    end
    tops = Array.new(tw)
    cols = Array.new(tw) do |tx|
      col = owner[tx]
      top = (0...@ph).find { |y| col[y] || y >= base } || base
      tops[tx] = top
      (top...@ph).map do |y|
        pi = col[y]
        if pi.nil?
          next nil if y < base
          d = y - base
          next d < 2 ? 2 : (d < 5 ? 1 : 0)
        end
        px, cy, r = puffs[pi]
        dx = ((tx + 0.5 - px + tw / 2.0) % tw) - tw / 2.0
        ny = (y + 0.5 - cy) / r
        nx = dx / r
        above = y.zero? ? nil : col[y - 1]
        if above.nil? && ny < 0.5
          7 # silhouette: the bright silver lining
        elsif y >= 2 && col[y - 2].nil? && above == pi && ny < 0.2
          6
        elsif above != pi && ny < -0.15
          6 # edge of a puff overlapping another one: softer highlight
        else
          l = 0.55 - ny * 0.55 + 0.12 * (1 - nx.abs) - (Math.hypot(nx, ny) > 0.85 && ny > 0.2 ? 0.2 : 0)
          (l.clamp(0.0, 0.999) * 6).to_i.clamp(0, 5)
        end
      end
    end
    { tops: tops, cols: cols, base: base }
  end

  def draw_clouds(pix, li)
    layer = @layers[li]
    tops = layer[:tops]
    cols = layer[:cols]
    tw = @tw
    fl = ((0.55 * @kick + 0.35 * @energy + @burst) * (FLARES - 1)).round
    fl = FLARES - 1 if fl > FLARES - 1
    pals = @cpal[li][fl]
    off = @drift[li].to_i
    pw = @pw
    @pw.times do |x|
      tx = (x + off) % tw
      pal = pals[@xbucket[x]]
      k = tops[tx] * pw + x
      cols[tx].each do |sh|
        pix[k] = pal[sh] if sh
        k += pw
      end
    end
  end

  # top row of the frontmost cloud whose edge is visible at screen column x
  def visible_top(x)
    best = nil
    3.times do |li|
      l = @layers[li]
      t = l[:tops][(x + @drift[li].to_i) % @tw]
      best = t if best.nil? || t < best
    end
    best
  end

  def add_sparkle
    x = rand(@pw)
    y = visible_top(x)
    @sparkles << Sparkle.new(x, y + rand(0..1), rand(0.6..1.0)) if y
  end

  def draw_sparkle(pix, s)
    plot(pix, s.x, s.y, WHITE, s.life)
    [[1, 0], [-1, 0], [0, -1], [0, 1]].each { |dx, dy| plot(pix, s.x + dx, s.y + dy, FLASH, s.life * 0.45) }
  end

  # --- motes, sparks and rings ---

  def new_mote(y)
    Mote.new(rand * @pw, y, -rand(0.12..0.4), rand(140..420), 0, rand < 0.25, rand * 6.28)
  end

  def draw_mote(pix, m)
    fade = [m.age / 20.0, 1.0].min * [(m.life - m.age) / 40.0, 1.0].min
    tw = 0.75 + 0.25 * Math.sin(@tick * 0.11 + m.phase)
    a = fade * tw * (0.55 + 0.35 * @energy)
    col = @energy > 0.5 || @burst > 0.3 ? MOTE_HOT : MOTE
    plot(pix, m.x, m.y, col, a)
    return unless m.big
    [[1, 0], [-1, 0], [0, 1], [0, -1]].each { |dx, dy| plot(pix, m.x + dx, m.y + dy, MOTE, a * 0.3) }
  end

  def draw_spark(pix, s)
    plot(pix, s.x, s.y, s.life > 0.6 ? WHITE : SPARK, s.life)
    plot(pix, s.x - s.vx, s.y - s.vy, SPARK, s.life * 0.45) # short trail
  end

  def draw_ring(pix, ring)
    r = ring.r
    n = (r * 7).to_i.clamp(24, 2400)
    a = ring.life
    n.times do |i|
      t = i * 2 * Math::PI / n
      c = Math.cos(t)
      s = Math.sin(t)
      plot(pix, @sun_cx + c * r, @sun_cy + s * r, WHITE, a * 0.85)
      plot(pix, @sun_cx + c * (r - 1.2), @sun_cy + s * (r - 1.2), FLASH, a * 0.4)
      plot(pix, @sun_cx + c * (r + 1.2), @sun_cy + s * (r + 1.2), SPARK, a * 0.25)
    end
  end

  # white-gold wash over the whole frame right after the drop
  def flash(pix)
    a = ((@burst - 0.12) * 0.6).clamp(0.0, 0.45)
    lvl = (a * 10).round
    return if lvl < 1
    cache = (@flash_cache[lvl] ||= {}.compare_by_identity)
    cache.clear if cache.size > 6000
    k = lvl / 10.0
    pix.map! { |c| cache[c] ||= q(mix(c, FLASH, k)) }
  end

  # --- helpers ---

  def plot(pix, x, y, col, a)
    return if x < 0 || y < 0 || a <= 0.03
    xi = x.to_i
    yi = y.to_i
    return if xi >= @pw || yi >= @ph
    k = yi * @pw + xi
    pix[k] = q(mix(pix[k], col, a > 1 ? 1.0 : a))
  end

  # quantize so layers reuse a small set of color arrays (keeps VJ.pixels' per-frame cache small)
  def q(c)
    key = ((c[0].to_i >> 2) << 16) | ((c[1].to_i >> 2) << 8) | (c[2].to_i >> 2)
    @qcache[key] ||= [c[0].to_i & ~3, c[1].to_i & ~3, c[2].to_i & ~3].freeze
  end

  def mix(a, b, k) = [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k]
end
