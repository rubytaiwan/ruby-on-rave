# Synthwave / outrun, side view: a bright blue widebody sports car (in profile) drives right along a neon highway,
# past a magenta grid plain, two parallax layers of neon-edged mountains and a striped retro sun.
# /kick  = speed surge (everything scrolls faster), the grid and headlights flare, the car bumps, speed streaks
# /snare = tail lights flash with a red bloom, the sun flares
# /hat   = random stars twinkle with a small cross
# idle   = the world scrolls past, wheels spin, the sun's stripes drift down, the car drifts gently
class SynthwaveStyle < VJ::Style
  SKY_TOP   = [0x0b, 0x06, 0x20].freeze
  SKY_MID   = [0x2a, 0x0e, 0x52].freeze
  SKY_LOW   = [0x8a, 0x1f, 0x78].freeze
  SKY_HOR   = [0xff, 0x5a, 0x9e].freeze
  HALO      = [0xff, 0x6a, 0x8a].freeze
  SUN_TOP   = [0xff, 0xe0, 0x5a].freeze
  SUN_MID   = [0xff, 0x8f, 0x3a].freeze
  SUN_BOT   = [0xff, 0x2f, 0x8e].freeze
  FAR_LOW   = [0x1a, 0x08, 0x34].freeze
  FAR_HIGH  = [0x3e, 0x16, 0x6a].freeze
  FAR_EDGE  = [0x3e, 0xf0, 0xff].freeze
  NEAR_LOW  = [0x07, 0x02, 0x12].freeze
  NEAR_HIGH = [0x1c, 0x08, 0x32].freeze
  GROUND    = [0x0a, 0x03, 0x16].freeze
  HAZE      = [0xc8, 0x3a, 0xa8].freeze
  LINE      = [0xff, 0x2f, 0xd6].freeze
  LINE_HOT  = [0xff, 0xd0, 0xff].freeze
  WHITE     = [255, 255, 255].freeze
  ASPH_FAR  = [0x16, 0x0c, 0x28].freeze
  ASPH_NEAR = [0x0c, 0x06, 0x18].freeze
  DASH      = [0xff, 0xe6, 0x9a].freeze
  # car
  BLUE      = [0x22, 0xa6, 0xf2].freeze
  BLUE_HI   = [0xa8, 0xea, 0xff].freeze
  BLUE_DARK = [0x0c, 0x4e, 0xa0].freeze
  OUTLINE   = [0x06, 0x14, 0x34].freeze
  WING      = [0x3a, 0x40, 0x5a].freeze
  WING_HI   = [0xa0, 0xaa, 0xc8].freeze
  SPOKE     = [0x5e, 0x64, 0x7c].freeze
  STRIPE    = [0xe0, 0xfa, 0xff].freeze
  GLASS_LO  = [0x10, 0x16, 0x3a].freeze
  GLASS_HI  = [0x6a, 0xa0, 0xe8].freeze
  ARCH      = [0x04, 0x03, 0x0a].freeze
  TIRE      = [0x10, 0x0e, 0x18].freeze
  RIM       = [0xc8, 0xd0, 0xe0].freeze
  RIM_DARK  = [0x1c, 0x1e, 0x2a].freeze
  HUB       = [0x3e, 0xf0, 0xff].freeze
  HEAD      = [0xff, 0xf6, 0xd8].freeze
  BEAM      = [0xff, 0xf0, 0xc0].freeze
  FLAME     = [0xff, 0x7a, 0x2a].freeze
  FLAME_CORE = [0xc8, 0xe8, 0xff].freeze
  LIGHT     = [0xb0, 0x0c, 0x30].freeze
  LIGHT_ON  = [0xff, 0x8c, 0x96].freeze
  BLOOM     = [0xff, 0x20, 0x40].freeze
  SIGN_FACE = [0x0a, 0x6c, 0x4c].freeze
  SIGN_EDGE = [0xe8, 0xf4, 0xf0].freeze
  SIGN_TEXT = [0xd8, 0xf0, 0xe8].freeze
  SIGN_POST = [0x6a, 0x6a, 0x84].freeze
  SIGN_SPEED = 0.35   # signs drift past at this fraction of the road speed
  GRID = 0.3         # grid row spacing in world units (camera height = 1)
  GRID_X = 0.55       # spacing of the grid lines that run away from the camera
  BASE_SPEED = 2.0    # road pixels per frame

  Star = Struct.new(:x, :y, :b, :twinkle)
  Streak = Struct.new(:x, :y, :len, :life)

  def initialize(*)
    @tick = 0
    @kick = 0.0
    @brake = 0.0
    @flash = 0.0
    @dist = 0.0
    @streaks = []
    super
  end

  def setup
    @pw, @ph = VJ.pixel_grid(w, h)
    @cx = @pw / 2.0
    @hy = (@ph * 0.52).round                     # first ground row
    @rt = [(@ph * 0.78).round, @ph - 6].min      # first road row
    rh = @ph - @rt
    @dash_y = @rt + (rh * 0.3).round
    @gy = [@rt + (rh * 0.72).round, @ph - 3].min # row the tires touch
    @f = @ph * 0.25                              # projection focal length, in pixels
    @sun_cx = @pw * 0.6
    @sun_r = [[@pw * 0.16, @ph * 0.26].min, 4.0].max
    @sun_cy = @hy - @sun_r * 0.45
    @qcache = {}
    build_sky
    build_stars
    build_sun
    build_mountains
    build_road
    build_car
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'
      @kick = [@kick + 0.8 * vel, 1.3].min
      (1 + 2 * vel).to_i.times do
        @streaks << Streak.new(rand(@pw * 0.2..@pw * 1.1), rand(@hy + 1..@ph - 2).to_f, rand(5..14), rand(0.5..1.0))
      end
    when '/snare'
      @brake = [vel, 1.0].min
      @flash = [0.8 * vel, 1.0].min
    when '/hat'
      (2 + 3 * vel).to_i.times { s = @stars.sample; s.twinkle = 1.0 if s }
    end
  end

  def update
    @tick += 1
    @kick *= 0.88
    @brake *= 0.9
    @flash *= 0.88
    @speed = BASE_SPEED + 5.0 * @kick
    @dist += @speed
    @stars.each { |s| s.twinkle *= 0.86 }
    @streaks.each { |s| s.x -= @speed * 2.5; s.life *= 0.9 }
    @streaks.reject! { |s| s.life < 0.05 || s.x + s.len < 0 }
  end

  def render
    pix = @sky_pix.dup
    @stars.each { |s| draw_star(pix, s) }
    draw_sun(pix)
    draw_mountains(pix, @far)
    draw_mountains(pix, @near)
    draw_ground(pix)
    draw_road(pix)
    draw_signs(pix)
    @streaks.each { |s| draw_streak(pix, s) }
    draw_car(pix)
    VJ.pixels(pix, @pw, @ph)
  end

  private

  # --- sky: vertical gradient plus a soft halo around the sun, built once ---

  def build_sky
    stops = [[0.0, SKY_TOP], [0.5, SKY_MID], [0.85, SKY_LOW], [1.0, SKY_HOR]]
    @sky_pix = []
    @hy.times do |y|
      t = y.to_f / [@hy - 1, 1].max
      i = stops.rindex { |s, _| s <= t } || 0
      i = stops.size - 2 if i >= stops.size - 1
      (t0, c0), (t1, c1) = stops[i], stops[i + 1]
      row = mix(c0, c1, ((t - t0) / (t1 - t0)).clamp(0.0, 1.0))
      @pw.times do |x|
        d = Math.hypot(x + 0.5 - @sun_cx, y + 0.5 - @sun_cy) / @sun_r
        c = d > 1.0 && d < 1.7 ? mix(row, HALO, ((1.7 - d) / 0.7)**2 * 0.45) : row
        @sky_pix << q(c)
      end
    end
  end

  def build_stars
    n = [@pw * @hy / 90, 25].max
    @stars = []
    n.times do
      x = rand * @pw
      y = rand * @hy * 0.6
      next if Math.hypot(x - @sun_cx, y - @sun_cy) < @sun_r * 1.4
      @stars << Star.new(x, y, rand(0.25..0.8), 0.0)
    end
  end

  def draw_star(pix, s)
    b = s.b * (0.85 + 0.15 * Math.sin(@tick * 0.07 + s.x)) # faint shimmer
    plot(pix, s.x, s.y, WHITE, b)
    return if s.twinkle < 0.1
    k = s.twinkle
    [[1, 0], [-1, 0], [0, 1], [0, -1]].each { |dx, dy| plot(pix, s.x + dx, s.y + dy, WHITE, k * 0.8) }
    [[2, 0], [-2, 0], [0, 2], [0, -2]].each { |dx, dy| plot(pix, s.x + dx, s.y + dy, WHITE, k * 0.3) }
  end

  # --- sun: gradient disc; the lower half is cut by horizontal gaps that widen and drift downward ---

  def build_sun
    @sun = [] # [pixel index, row, color]
    top = @sun_cy - @sun_r
    ((top.floor)..(@hy - 1)).each do |y|
      next if y < 0
      ((@sun_cx - @sun_r).floor..(@sun_cx + @sun_r).ceil).each do |x|
        next if x < 0 || x >= @pw
        next if Math.hypot(x + 0.5 - @sun_cx, y + 0.5 - @sun_cy) > @sun_r
        v = (y + 0.5 - top) / (2 * @sun_r)
        c = v < 0.5 ? mix(SUN_TOP, SUN_MID, v / 0.5) : mix(SUN_MID, SUN_BOT, (v - 0.5) / 0.5)
        @sun << [y * @pw + x, y, q(c)]
      end
    end
  end

  def draw_sun(pix)
    top = @sun_cy - @sun_r
    period = [@sun_r * 0.22, 3.0].max
    phase = @tick * 0.12
    gap = Array.new(@hy) do |y|
      v = (y + 0.5 - top) / (2 * @sun_r)
      next false if v < 0.4
      ((y - top - phase) % period) / period < (v - 0.4) * 1.3
    end
    hot = {}.compare_by_identity
    @sun.each do |k, y, c|
      next if gap[y]
      pix[k] = @flash > 0.03 ? (hot[c] ||= mix(c, WHITE, @flash * 0.5)) : c
    end
  end

  # --- mountains: two ridged layers scrolling left at different speeds (parallax), neon crest + contours ---

  def build_mountains
    @far = mountain_layer(FAR_LOW, FAR_HIGH, FAR_EDGE, @ph * 0.27, 0.06, [4.0, 11.0, 27.0])
    @near = mountain_layer(NEAR_LOW, NEAR_HIGH, LINE, @ph * 0.15, 0.2, [7.0, 17.0, 41.0])
  end

  def mountain_layer(low, high, edge, hmax, speed, freqs)
    pal = Array.new(16) { |i| q(mix(low, high, i / 15.0)) }
    {
      pal: pal,
      contour: pal.map { |c| q(mix(c, edge, 0.16)) },
      crest: q(edge),
      crest2: q(mix(high, edge, 0.35)),
      hmax: hmax, speed: speed, freqs: freqs,
      phase: Array.new(3) { rand * 6.28 }
    }
  end

  def draw_mountains(pix, m)
    off = @dist * m[:speed]
    f1, f2, f3 = m[:freqs]
    p1, p2, p3 = m[:phase]
    pal = m[:pal]
    con = m[:contour]
    @pw.times do |x|
      u = (x + off) / @pw
      n = 0.6 * ridge(u * f1 + p1) + 0.3 * ridge(u * f2 + p2) + 0.1 * ridge(u * f3 + p3)
      hh = (m[:hmax] * (0.3 + 0.7 * n)).round
      next if hh < 1
      top = @hy - hh
      (top...@hy).each do |y|
        next if y < 0
        k = y * @pw + x
        if y == top then pix[k] = m[:crest]
        elsif y == top + 1 then pix[k] = m[:crest2]
        else
          d = @hy - y
          i = d * 15 / hh
          pix[k] = d % 4 == 0 ? con[i] : pal[i]
        end
      end
    end
  end

  def ridge(t) = (1 - Math.sin(t).abs)**1.5

  # --- ground: the plain beyond the road, a perspective grid seen from the side, sliding left ---

  def draw_ground(pix)
    line = mix(LINE, LINE_HOT, (@kick * 0.6).clamp(0.0, 0.8))
    rows = [@rt - @hy, 1].max
    shift = @dist / (@ph - @hy) / GRID_X # world scroll, matched to the road's speed at the bottom row
    (@hy...@rt).each do |y|
      dy = y + 0.5 - @hy
      z = @f / dy
      zpix = GRID * dy * dy / @f   # screen pixels between two horizontal lines here
      pos = z / GRID
      hd = (pos - pos.round).abs * zpix
      hi = (1.3 - hd).clamp(0.0, 1.0) * ((zpix - 1.5) / 3).clamp(0.0, 1.0)
      sp = GRID_X * @f / z         # screen pixels between two receding lines here
      vfade = ((sp - 3.5) / 3).clamp(0.0, 1.0)
      fog = (1 - (y - @hy).to_f / rows)**4
      glow = 0.75 + 0.25 * (1 - fog) + @kick * 0.25
      pal = Array.new(9) do |i|
        c = mix(GROUND, line, (i / 8.0 * glow).clamp(0.0, 1.0))
        q(mix(c, HAZE, fog * 0.85))
      end
      if vfade <= 0
        lvl = (hi * 8).round
        @pw.times { pix << pal[lvl] }
        next
      end
      @pw.times do |x|
        c = (x + 0.5 - @cx) / sp + shift
        vi = (1.3 - (c - c.round).abs * sp).clamp(0.0, 1.0) * vfade
        pix << pal[((hi > vi ? hi : vi) * 8).round]
      end
    end
  end

  # --- road: neon edge, scrolling dashed center line, asphalt ---

  def build_road
    @road_rows = (@rt...@ph).map do |y|
      t = (y - @rt).to_f / [@ph - @rt - 1, 1].max
      base = mix(ASPH_FAR, ASPH_NEAR, t)
      if y == @rt + 1 then q(mix(base, LINE, 0.3))
      elsif y == @ph - 2 then q(mix(base, FAR_EDGE, 0.45))
      else q(base)
      end
    end
  end

  def draw_road(pix)
    edge = q(mix(LINE, LINE_HOT, (@kick * 0.5).clamp(0.0, 0.7)))
    dash = q(DASH)
    (@rt...@ph).each do |y|
      c = y == @rt ? edge : @road_rows[y - @rt]
      if y == @dash_y
        @pw.times { |x| pix << ((x + @dist) % 14 < 8 ? dash : c) }
      else
        @pw.times { pix << c }
      end
    end
  end

  # --- road signs: green highway signs on the far roadside, drifting past slowly ---

  def draw_signs(pix)
    sw = [(@pw * 0.11).round, 10].max          # board width
    bh = [(sw * 0.42).round, 5].max            # board height
    post = [((@rt - @hy) * 0.45).round, 3].max # post height
    bottom = @rt - post                        # row under the board
    top = bottom - bh
    spacing = @pw * 0.9
    off = @dist * SIGN_SPEED
    n = (off / spacing).floor
    (0..(@pw / spacing).ceil + 1).each do |k|
      id = n + k
      x0 = (id * spacing - off).round
      next if x0 + sw < 0 || x0 >= @pw
      # posts
      [x0 + (sw * 0.25).round, x0 + (sw * 0.75).round].each do |px|
        next if px < 0 || px >= @pw
        (bottom...@rt).each { |y| pix[y * @pw + px] = SIGN_POST if y >= 0 }
      end
      # board: white border, green face, two lines of "text"
      (top...bottom).each do |y|
        next if y < 0
        (x0...x0 + sw).each do |x|
          next if x < 0 || x >= @pw
          ix = x - x0
          iy = y - top
          c = if iy == 0 || iy == bh - 1 || ix == 0 || ix == sw - 1 then SIGN_EDGE
              elsif ix >= 2 && ix < sw - 2 && (iy == 2 || (iy == 4 && bh >= 7)) && sign_text?(id, iy, ix)
                SIGN_TEXT
              else SIGN_FACE
              end
          pix[y * @pw + x] = c
        end
      end
    end
  end

  # pseudo-random "words" per sign, stable for each sign
  def sign_text?(id, line, col)
    word = ((id * 7 + line * 3 + col / 4) * 2654435761) % 1000
    gap = ((id * 13 + line * 5 + col) * 40503) % 1000
    word > 250 && gap > 180
  end

  def draw_streak(pix, s)
    s.len.times { |i| plot(pix, s.x + i, s.y, STRIPE, s.life * (1 - i.to_f / s.len) * 0.7) }
  end

  # --- car: widebody JDM sports car in profile (bubble roof, flared arches, GT wing), facing right ---
  # a sprite of [dx, dy] offsets from its rear-bottom corner; wheels are drawn per frame so they spin

  def build_car
    @cl = [[@pw * 0.5, 30.0].max, @gy * 0.75 / 0.3].min # length in pixels
    @ch = @cl * 0.3                                      # height (roof)
    @wr = @ch * 0.25                                     # wheel radius
    @wheels = [@cl * 0.19, @cl * 0.79]
    grid = {}
    (0..@cl.ceil).each do |ix|
      (0..@ch.ceil).each do |iy|
        c = car_pixel(ix + 0.5, iy + 0.5)
        grid[[ix, iy]] = c if c
      end
    end
    # cartoon outline: body pixels on the silhouette edge turn dark
    @car = [] # [dx, dy, color or :light]
    lights = []
    grid.each do |(ix, iy), c|
      edge = [[1, 0], [-1, 0], [0, 1], [0, -1]].any? { |dx, dy| !grid[[ix + dx, iy + dy]] }
      c = OUTLINE if edge && c != :light && c != HEAD && iy > 0
      @car << [ix, -iy, c]
      lights << [ix, -iy] if c == :light
    end
    occupied = grid.keys.map { |ix, iy| [ix, -iy] }.to_h { |k| [k, true] }
    @bloom = [] # [dx, dy, alpha]: soft red glow around the tail light
    (-7..8).each do |ix|
      (-@ch.ceil..4).each do |iy|
        next if occupied[[ix, iy]]
        d = lights.map { |lx, ly| Math.hypot(ix - lx, iy - ly) }.min
        @bloom << [ix, iy, (1 - d / 6.0)**1.3] if d && d < 6.0
      end
    end
    @beam = [] # [dx, dy, alpha]: headlight cone ahead of the car
    reach = @cl * 0.6
    (1..reach.floor).each do |dx|
      t = dx / reach
      cy = @ch * (0.3 - 0.14 * t)
      hw = 0.8 + t * @ch * 0.4
      ((cy - hw).floor..(cy + hw).ceil).each do |iy|
        e = 1 - (iy + 0.5 - cy).abs / hw
        next if e <= 0
        @beam << [@cl.floor + dx, -iy, (1 - t)**1.4 * e**1.2 * 0.4]
      end
    end
    @glow = [] # [dx, dy, alpha]: neon underglow on the road and under the sills
    (0..@cl.ceil).each do |ix|
      ex = 1 - ((ix + 0.5) / @cl - 0.5).abs * 2 # 1 in the middle, 0 at the ends
      next if ex <= 0.05
      (-2..3).each do |iy|
        next if occupied[[ix, iy]]
        @glow << [ix, iy, ex**0.7 * (1 - (iy + 2) / 6.0)]
      end
    end
  end

  # beltline without the fender flares: rounded tail, trunk, long hood, rounded nose
  def belt(u)
    if u < 0.03 then 0.3 + u / 0.03 * 0.17
    elsif u < 0.25 then 0.47 + (u - 0.03) / 0.22 * 0.03
    elsif u < 0.7 then 0.5 - (u - 0.25) / 0.45 * 0.06
    elsif u < 0.97 then 0.44 - (u - 0.7) / 0.27 * 0.12
    else 0.32 - (u - 0.97) / 0.03 * 0.1
    end
  end

  def body_top(u)
    bump = @wheels.map { |wx| 1 - ((u * @cl - wx) / (@wr * 1.7))**2 }.max
    belt(u) + (bump > 0 ? 0.05 * bump : 0) # widebody flares over the wheels
  end

  def body_bottom(u)
    if u > 0.93 then 0.1 + (u - 0.93) * 1.0
    elsif u < 0.03 then 0.1 + (0.03 - u) * 2
    else 0.1
    end
  end

  # bubble roof: a half-ellipse over the beltline
  def cabin_top(u, shrink = 0.0)
    c = 0.49
    hw = (u < c ? 0.2 : 0.23) - shrink
    x = (u - c) / hw
    return nil if x.abs >= 1
    belt(u) + (0.84 - shrink * 2 - belt(c)) * (1 - x * x)**0.55
  end

  def car_pixel(px, py)
    u = px / @cl
    v = py / @ch
    s = 1.0 / @ch # one pixel, in v units
    # GT wing on a tall stand
    wing_lo = 0.7
    wing_hi = wing_lo + [0.07, 2.2 * s].max
    if u < 0.2 && v > body_top(u)
      return WING_HI if v >= wing_hi - s && v < wing_hi
      return WING if v >= wing_lo && v < wing_hi
      return WING if v < wing_lo && ((px - @cl * 0.07).abs < 0.8 || (px - @cl * 0.14).abs < 0.8)
      return WING if u < 0.015 && v < wing_hi + s && v > wing_lo - 2 * s # endplate
      return nil
    end
    return nil if v < body_bottom(u)
    t = body_top(u)
    if v <= t
      return ARCH if @wheels.any? { |wx| Math.hypot(px - wx, py - @wr) < @wr * 1.12 }
      return :light if px < [@cl * 0.02, 1.5].max && v > 0.34 && v < 0.34 + [0.08, 1.5 * s].max
      return HEAD if u > 0.92 && v > t - 1.6 * s
      return ARCH if u > 0.9 && v > 0.14 && v < 0.14 + [0.06, 1.2 * s].max # front intake
      return HUB if (v - 0.12).abs < s * 0.55 && u > 0.03 && u < 0.93     # neon sill line
      return OUTLINE if (px - @cl * 0.57).abs < 0.5 && v > 0.18 && v < t - 2 * s # door shut line
      return BLUE_HI if v > t - s
      return mix(BLUE, BLUE_HI, 0.3) if v > t - 3 * s
      return mix(BLUE, BLUE_DARK, 0.6) if v < 0.2
      return BLUE
    end
    c = cabin_top(u)
    return nil unless c && v <= c
    inner = cabin_top(u, 2.2 / @cl)
    if inner && v < inner - 0.6 * s && v > t + 1.2 * s && (u - 0.5).abs > 0.012
      g = mix(GLASS_LO, GLASS_HI, ((v - t) / (c - t)).clamp(0.0, 1.0))
      return (u * 2.2 + v) % 0.6 < 0.07 ? mix(g, WHITE, 0.4) : g # diagonal reflection
    end
    return BLUE_HI if v > c - s
    BLUE
  end

  def draw_car(pix)
    x0 = (@cx - @cl * 0.55 + Math.sin(@tick * 0.015) * @pw * 0.02 + @kick * 2).round
    by = @gy - (@kick > 0.5 ? 1 : 0) # body bounces, wheels stay on the road
    # shadow, then neon underglow on the road
    (@gy + 1..@gy + 2).each do |y|
      next if y >= @ph
      ((x0 + @cl * 0.05).round..(x0 + @cl * 0.95).round).each do |x|
        next if x < 0 || x >= @pw
        k = y * @pw + x
        pix[k] = mix(pix[k], ARCH, y == @gy + 1 ? 0.6 : 0.3)
      end
    end
    blit_glow(pix, @glow, x0, @gy, HUB, 0.55 + 0.25 * Math.sin(@tick * 0.15) + 0.5 * @kick)
    blit_glow(pix, @beam, x0, by, BEAM, 0.6 + 0.6 * @kick)
    lit = mix(LIGHT, LIGHT_ON, @brake)
    @car.each do |dx, dy, c|
      x = x0 + dx
      y = by + dy
      next if x < 0 || x >= @pw || y < 0 || y >= @ph
      pix[y * @pw + x] = c == :light ? lit : c
    end
    @wheels.each { |wx| draw_wheel(pix, x0 + wx, @gy + 1 - @wr) }
    blit_glow(pix, @bloom, x0, by, BLOOM, 0.25 + 0.95 * @brake)
    draw_exhaust(pix, x0, by - (@ch * 0.16).round)
  end

  # exhaust flame on the kick: blue-white core fading to orange
  def draw_exhaust(pix, x0, y)
    len = (@kick * 9).round
    return if len < 1
    len.times do |i|
      t = i.to_f / len
      col = t < 0.3 ? mix(FLAME_CORE, FLAME, t / 0.3) : FLAME
      a = (1 - t) * @kick.clamp(0.0, 1.0)
      plot(pix, x0 - 1 - i, y, col, a)
      plot(pix, x0 - 1 - i, y - 1, FLAME, a * 0.4) if i < len * 0.6
    end
  end

  def blit_glow(pix, list, x0, y0, col, strength)
    list.each do |dx, dy, a|
      x = x0 + dx
      y = y0 + dy
      next if x < 0 || x >= @pw || y < 0 || y >= @ph
      k = y * @pw + x
      pix[k] = mix(pix[k], col, (a * strength).clamp(0.0, 1.0))
    end
  end

  # low-profile tire, silver rim lip, dark multi-spoke wheel, silver center cap
  def draw_wheel(pix, wcx, wcy)
    r = @wr
    rot = -@dist * 0.08
    ((wcy - r).floor..(wcy + r).ceil).each do |y|
      next if y < 0 || y >= @ph
      ((wcx - r).floor..(wcx + r).ceil).each do |x|
        next if x < 0 || x >= @pw
        ex = x + 0.5 - wcx
        ey = y + 0.5 - wcy
        d = Math.hypot(ex, ey)
        next if d > r
        c = if d > r * 0.8 then TIRE
            elsif d > r * 0.68 then RIM
            elsif d < r * 0.18 then RIM
            else
              a = (Math.atan2(ey, ex) + rot) * 6 / (2 * Math::PI)
              (a - a.floor) < 0.35 ? SPOKE : RIM_DARK
            end
        pix[y * @pw + x] = c
      end
    end
  end

  # --- helpers ---

  def plot(pix, x, y, col, a)
    xi = x.to_i
    yi = y.to_i
    return if x < 0 || y < 0 || xi >= @pw || yi >= @ph || a <= 0.02
    k = yi * @pw + xi
    pix[k] = mix(pix[k], col, a > 1 ? 1.0 : a)
  end

  # quantize so the static layers reuse a small set of color arrays (keeps VJ.pixels' per-frame cache small)
  def q(c)
    key = ((c[0].to_i >> 2) << 16) | ((c[1].to_i >> 2) << 8) | (c[2].to_i >> 2)
    @qcache[key] ||= [c[0].to_i & ~3, c[1].to_i & ~3, c[2].to_i & ~3].freeze
  end

  def mix(a, b, k) = [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k]
end
