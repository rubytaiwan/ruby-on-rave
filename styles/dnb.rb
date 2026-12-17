# Neon jungle at night (liquid / jungle drum & bass): parallax layers of canopy, palms, banana plants and ferns
# drift sideways under a pale moon half hidden by the leaves; bioluminescent mushrooms, flowers and vine tips glow
# cyan / lime / magenta, mist creeps along the ground, fireflies wander, huge monstera leaves frame the corners.
# /kick  = the bioluminescence pulses (glow rings spread out from the mushrooms), the foreground leaves dip,
#          a faint ripple runs through the ground mist, the layers surge forward a little
# /snare = vel >= 0.6: a cyan-white flash sweeps through the canopy from a random point and the leaves shake;
#          ghost (low vel): one mushroom / flower / vine tip flickers white
# /hat   = a few fireflies blink brighter
# idle   = layers drift, leaves and vines sway, fireflies wander, mist flows, the glow breathes
class DnbStyle < VJ::Style
  SKY_TOP    = [0x02, 0x06, 0x10].freeze
  SKY_MID    = [0x05, 0x16, 0x24].freeze
  SKY_LOW    = [0x0c, 0x2e, 0x3a].freeze
  SKY_HOR    = [0x16, 0x46, 0x4c].freeze
  HALO       = [0x7a, 0xc8, 0xb4].freeze
  MOON       = [0xe6, 0xf2, 0xdc].freeze
  MOON_DIM   = [0xb0, 0xc8, 0xb4].freeze
  CRATER     = [0xc2, 0xd6, 0xc2].freeze
  STAR       = [0xd8, 0xf0, 0xff].freeze
  MIST       = [0x5a, 0x9c, 0x98].freeze
  FLASH      = [0xc8, 0xff, 0xff].freeze
  WHITE      = [255, 255, 255].freeze
  CYAN       = [0x30, 0xf0, 0xff].freeze
  LIME       = [0xa8, 0xff, 0x4a].freeze
  MAGENTA    = [0xff, 0x48, 0xd8].freeze
  FIREFLY    = [0xe0, 0xff, 0x8c].freeze
  STEM_DARK  = [0x2a, 0x3a, 0x38].freeze
  STEM_LIGHT = [0xb8, 0xe0, 0xd4].freeze
  VINE       = [0x06, 0x1a, 0x18].freeze
  VINE_LEAF  = [0x0a, 0x2c, 0x26].freeze
  # layer palettes, by index: 0 empty, 1 lit side, 2 shaded side, 3 moonlit rim, 4 vein / midrib,
  # 5 trunk, 6 trunk ring / bark, 7 ground, 8 glowing moss
  FAR_PAL  = [nil, [0x0e, 0x34, 0x3a], [0x0b, 0x2a, 0x31], [0x2c, 0x6a, 0x6c], [0x12, 0x3c, 0x42],
              [0x0c, 0x2c, 0x32], [0x09, 0x22, 0x28], [0x0a, 0x26, 0x2c], [0x1c, 0x50, 0x52]].freeze
  MID_PAL  = [nil, [0x07, 0x22, 0x24], [0x05, 0x18, 0x1a], [0x1c, 0x5e, 0x52], [0x0c, 0x30, 0x2e],
              [0x08, 0x1c, 0x1e], [0x04, 0x12, 0x14], [0x05, 0x14, 0x16], [0x16, 0x58, 0x50]].freeze
  NEAR_PAL = [nil, [0x04, 0x16, 0x16], [0x03, 0x0e, 0x10], [0x14, 0x4c, 0x3c], [0x08, 0x26, 0x20],
              [0x05, 0x12, 0x12], [0x02, 0x0a, 0x0c], [0x03, 0x0b, 0x0d], [0x18, 0x7a, 0x6a]].freeze
  FG_PAL   = [nil, [0x02, 0x0d, 0x0e], [0x01, 0x07, 0x08], [0x16, 0x50, 0x42], [0x07, 0x24, 0x1e],
              [0x03, 0x0c, 0x0c], [0x01, 0x05, 0x06], [0x01, 0x05, 0x06], [0x10, 0x48, 0x3c]].freeze
  FLASH_W  = [0, 0.45, 0.3, 1.0, 0.75, 0.35, 0.25, 0.2, 0.8].freeze # how much each index lights up in a flash
  FLASH_LV = 16   # flash palette levels
  BAND = 2        # flash palettes vary per 4-pixel column band (x >> BAND)
  FG_M = 8        # horizontal margin of the foreground canvases, so sway never reveals an empty edge

  Layer = Struct.new(:tile, :tw, :y0, :y1, :speed, :fpals, :spans)
  Glow = Struct.new(:x, :y, :kind, :hue, :size, :phase, :flick)
  Vine = Struct.new(:x, :y, :len, :phase, :hue, :leaves, :flick)
  Fly = Struct.new(:x, :y, :vx, :phase, :blink)

  def initialize(*)
    @tick = 0
    @scroll = 0.0
    @kick = 0.0
    @kick_vel = 0.0
    @kick_age = 99
    @flash = 0.0
    @flash_x = 0.0
    @flash_age = 99
    @shake = 0.0
    super
  end

  def setup
    @pw, @ph = VJ.pixel_grid(w, h)
    @s = @ph / 90.0                    # art scale: the scene is designed for a 90-pixel-tall grid
    @rng = Random.new(174)             # same jungle after every resize
    @qcache = {}
    @mist_cache = {}.compare_by_identity
    @nb = (@pw >> BAND) + 1
    @band_flash = Array.new(@nb, 0)
    @gy = (@ph * 0.86).round           # near ground line
    @moon_x = @pw * 0.66
    @moon_y = @ph * 0.2
    @moon_r = [@ph * 0.09, 3.5].max
    build_sky
    @far = build_far
    @mid = build_mid
    @near = build_near
    @fg_top, @fg_bot = build_fg
    build_vines
    build_fireflies
    build_mist
    @sway = Array.new(@ph, 0)
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'
      @kick = [@kick + 0.9 * vel, 1.6].min
      @kick_vel = [vel, 1.5].min
      @kick_age = 0
    when '/snare'
      if vel >= 0.6
        @flash = [vel, 1.2].min
        @flash_x = @rng.rand(@pw * 0.1..@pw * 0.9)
        @flash_age = 0
        @shake = 1.0
      else
        ghost_flicker(vel)
      end
    when '/hat'
      (2 + 2 * vel).to_i.times { f = @flies.sample(random: @rng); f.blink = 1.0 if f }
    end
  end

  def update
    @tick += 1
    @scroll += 1.0 + 1.2 * @kick
    @kick *= 0.74
    @kick_age += 1
    @flash *= 0.8
    @flash_age += 1
    @shake *= 0.76
    @flies.each { |f| move_fly(f) }
    @glows.each { |g| g.flick *= 0.7 }
    @vines.each { |v| v.flick *= 0.7 }
    update_flash_bands
  end

  def render
    pix = @sky.dup
    draw_stars(pix)
    draw_layer(pix, @far, 0.5, 0.4)
    draw_mist(pix, @mist_far)
    draw_layer(pix, @mid, 1.2, 1.0)
    draw_layer(pix, @near, 0.8, 0.8)
    draw_mist(pix, @mist_low)
    draw_glows(pix)
    draw_flies(pix)
    draw_vines(pix)
    draw_fg(pix, @fg_top, :top)
    draw_fg(pix, @fg_bot, :bottom)
    VJ.pixels(pix, @pw, @ph)
  end

  private

  # --- sky: gradient, moon with craters and a soft halo, a few stars; built once ---

  def build_sky
    stops = [[0.0, SKY_TOP], [0.4, SKY_MID], [0.75, SKY_LOW], [1.0, SKY_HOR]]
    craters = [[-0.35, -0.2, 0.26], [0.3, 0.22, 0.22], [0.02, 0.5, 0.14], [-0.45, 0.35, 0.13], [0.42, -0.4, 0.12]]
    @sky = []
    @ph.times do |y|
      row = gradient(stops, y.to_f / [@ph - 1, 1].max)
      @pw.times do |x|
        dx = (x + 0.5 - @moon_x) / @moon_r
        dy = (y + 0.5 - @moon_y) / @moon_r
        d = Math.sqrt(dx * dx + dy * dy)
        c = if d <= 1.0
              m = mix(MOON, MOON_DIM, d**4 * 0.6)
              craters.any? { |cx, cy, cr| Math.hypot(dx - cx, dy - cy) < cr } ? mix(m, CRATER, 0.7) : m
            elsif d < 4.5
              mix(row, HALO, ((4.5 - d) / 3.5)**2.4 * 0.45)
            else row
            end
        @sky << q(c)
      end
    end
    @stars = Array.new([(@pw * @ph / 160), 12].max) do
      x = @rng.rand(@pw.to_f)
      y = @rng.rand(@ph * 0.45)
      next nil if Math.hypot(x - @moon_x, y - @moon_y) < @moon_r * 2
      [x, y, @rng.rand(0.2..0.7), @rng.rand(6.28)]
    end.compact
  end

  def draw_stars(pix)
    @stars.each do |x, y, b, ph|
      plot(pix, x, y, STAR, b * (0.6 + 0.4 * Math.sin(@tick * 0.05 + ph)) + @flash * 0.3)
    end
  end

  # --- canvases and shape painters (all work on rows of palette indices; 0 = transparent) ---

  def canvas(tw, rows = @ph) = Array.new(rows) { Array.new(tw, 0) }

  def put(cv, x, y, v)
    return if y < 0 || y >= cv.size
    row = cv[y]
    if @wrap
      row[x % row.size] = v
    elsif x >= 0 && x < row.size
      row[x] = v
    end
  end

  def get(cv, x, y)
    return 0 if y < 0 || y >= cv.size
    row = cv[y]
    return row[x % row.size] if @wrap
    x >= 0 && x < row.size ? row[x] : 0
  end

  def disc(cv, cx, cy, r)
    ((cy - r).floor..(cy + r).ceil).each do |y|
      ((cx - r).floor..(cx + r).ceil).each do |x|
        dx = x + 0.5 - cx
        dy = y + 0.5 - cy
        next if dx * dx + dy * dy > r * r
        v = block_given? ? yield(dx, dy) : 1
        put(cv, x, y, v) if v
      end
    end
  end

  # a thick stroke from (x0,y0) to (x1,y1), bowing sideways by `bow` pixels in the middle
  def stroke(cv, x0, y0, x1, y1, w0, w1, v, bow = 0.0, ring = 0)
    len = Math.hypot(x1 - x0, y1 - y0)
    n = [(len * 2).ceil, 1].max
    nx = -(y1 - y0) / [len, 0.01].max
    ny = (x1 - x0) / [len, 0.01].max
    (0..n).each do |i|
      t = i.to_f / n
      b = bow * Math.sin(Math::PI * t)
      cx = x0 + (x1 - x0) * t + nx * b
      cy = y0 + (y1 - y0) * t + ny * b
      r = (w0 + (w1 - w0) * t) / 2.0
      vv = ring > 0 && (t * len).round % ring == 0 ? 6 : v
      if r < 0.75
        put(cv, cx.floor, cy.floor, vv)
      else
        disc(cv, cx, cy, r) { vv }
      end
    end
  end

  # leaf-like shapes, sampled per pixel in leaf space: u runs base -> tip (0..1), `across` is the signed
  # distance from the midrib, which droops by `droop * len * u^2` (always toward the ground)
  def leaf(cv, bx, by, ang, len, wid, kind, droop = 0.0)
    ca = Math.cos(ang)
    sa = Math.sin(ang)
    sgn = ca >= 0 ? 1 : -1
    bend = droop * sgn
    r = len + wid + len * droop.abs + 2
    ((by - r).floor..(by + r).ceil).each do |y|
      next if y < 0 || y >= cv.size
      ((bx - r).floor..(bx + r).ceil).each do |x|
        dx = x + 0.5 - bx
        dy = y + 0.5 - by
        along = dx * ca + dy * sa
        next if along < -wid * 0.4 || along > len
        u = along / len
        across = (-dx * sa + dy * ca - bend * len * u * u) * sgn
        v = leaf_shape(kind, u, along, across, len, wid)
        put(cv, x, y, v) if v
      end
    end
  end

  def leaf_shape(kind, u, along, across, len, wid)
    a = across.abs
    side = across > 0 ? 2 : 1
    case kind
    when :blade # banana leaf: long blade with diagonal tears
      return nil if u < 0
      w = wid * Math.sin(Math::PI * u)**0.55
      return nil if a > w
      return 4 if a < 0.6 && u < 0.97
      g = (along - a * 0.7) / [wid * 0.55, 2.4].max
      return nil if a > w * 0.3 && (g - g.floor) < 0.12 && ((g.floor * 7) % 3) != 0
      side
    when :monstera # heart-shaped, slits from the edge and oval holes
      w = wid * Math.sqrt([1 - ((u - 0.42) / 0.58)**2, 0].max)
      return nil if a > w
      return nil if u < 0.05 && a < wid * (0.05 - u) * 3.5 # notch at the stem
      return 4 if a < 0.7 && u > 0 && u < 0.92
      n = a / wid
      g = (u - 0.32 * n) * 7.5
      f = g - g.round
      return nil if n > 0.5 && f.abs < 0.06 + 0.04 * n && u > 0.12 && u < 0.92
      return nil if n > 0.22 && n < 0.38 && (f.abs - 0.5).abs < 0.11 && u > 0.18 && u < 0.85
      return 4 if f.abs < 0.035 && n < 0.5 && u > 0.1
      side
    when :frond # palm frond: thin spine with drooping leaflets
      return nil if u < 0
      return 4 if a < 0.55
      w = wid * Math.sin(Math::PI * [u * 0.9 + 0.1, 1.0].min)**0.5
      return nil if a > w || u < 0.08
      p = [wid * 0.4, 2.2].max
      g = (along - a * 1.1) / p
      (g - g.floor) < 0.72 ? side : nil
    when :fern # fern: leaflets shrinking toward the tip
      return nil if u < 0
      return 4 if a < 0.5
      w = wid * Math.sin(Math::PI * [u, 1.0].min)**0.8 * (1.1 - u * 0.5)
      return nil if a > w
      p = [wid * 0.45, 1.5].max
      g = (along - a * 0.6) / p
      (g - g.floor) < 0.6 ? side : nil
    end
  end

  # moonlit rim: lit/shaded pixels whose upper or right neighbor is empty (the moon is up and to the right)
  def rim_pass(cv)
    hits = []
    cv.each_with_index do |row, y|
      row.each_with_index do |v, x|
        next unless v == 1 || v == 2 || v == 5
        hits << [x, y] if (y > 0 && get(cv, x, y - 1) == 0) || get(cv, x + 1, y) == 0
      end
    end
    hits.each { |x, y| put(cv, x, y, 3) }
  end

  def make_layer(cv, tw, speed, pal)
    rows = cv.each_index.select { |y| cv[y].any? { |v| v != 0 } }
    spans = cv.map do |row|
      xs = row.each_index.select { |x| row[x] != 0 }
      xs.empty? ? nil : [xs.first, xs.last]
    end
    fpals = Array.new(FLASH_LV + 1) do |lv|
      pal.each_with_index.map { |c, i| c && q(mix(c, FLASH, lv.to_f / FLASH_LV * FLASH_W[i])) }.freeze
    end
    Layer.new(cv, tw, rows.first || 0, (rows.last || -1) + 1, speed, fpals, spans)
  end

  def r(a, b) = @rng.rand(a.to_f..b.to_f)

  # --- plants ---

  def palm(cv, x, base_y, height, lean, fronds = 9)
    tx = x + lean
    ty = base_y - height
    stroke(cv, x, base_y, tx, ty, 2.6 * @s, 1.4 * @s, 5, lean * 0.25, (2 * @s).round.clamp(2, 4))
    fronds.times do |i|
      ang = -Math::PI + 0.2 + (Math::PI - 0.4) * i / (fronds - 1) + r(-0.12, 0.12)
      len = height * r(0.32, 0.46)
      leaf(cv, tx, ty, ang, len, len * 0.2, :frond, r(0.3, 0.55))
    end
    [0.35, Math::PI - 0.35].each do |ang|
      len = height * r(0.25, 0.33)
      leaf(cv, tx, ty, ang + r(-0.1, 0.1), len, len * 0.18, :frond, 0.15)
    end
    disc(cv, tx, ty, 1.6 * @s) { 6 } # coconut cluster
  end

  def banana(cv, x, base_y, size)
    top = base_y - size * 0.35
    stroke(cv, x, base_y, x + r(-1, 1), top, 2.2 * @s, 1.6 * @s, 5)
    n = @rng.rand(4..6)
    n.times do |i|
      ang = -Math::PI * 0.88 + Math::PI * 0.76 * i / (n - 1) + r(-0.15, 0.15)
      len = size * r(0.55, 0.8)
      leaf(cv, x, top, ang, len, len * 0.19, :blade, r(0.15, 0.32))
    end
  end

  def fern(cv, x, base_y, size, n = 7)
    n.times do |i|
      ang = -Math::PI * 0.94 + Math::PI * 0.88 * i / (n - 1) + r(-0.1, 0.1)
      len = size * r(0.7, 1.0) * (1.0 - 0.25 * (Math.sin(ang).abs < 0.5 ? 1 : 0))
      leaf(cv, x, base_y, ang, len, len * 0.2, :fern, r(0.35, 0.6))
    end
  end

  # --- far layer: bumpy canopy treeline with a few emergent palms ---

  def build_far
    tw = (@pw * 2.2).round
    @wrap = true
    cv = canvas(tw)
    bottom = (@ph * 0.9).round
    period = 2 * Math::PI / tw
    # emergent palms first: the canopy hides their lower trunks
    (tw / (@pw * 0.5)).floor.times do |i|
      px = (i + r(0.1, 0.9)) * @pw * 0.5
      palm(cv, px, @ph * 0.62, @ph * r(0.25, 0.34), r(-4, 4) * @s, 8)
    end
    x = 0.0
    while x < tw
      rad = r(4, 9) * @s
      top = @ph * 0.5 + @ph * 0.07 * Math.sin(x * period * 3) + @ph * 0.05 * Math.sin(x * period * 8 + 1) + r(-4, 3) * @s
      disc(cv, x, top + rad, rad) { |dx, dy| -dx * 0.6 + dy > rad * 0.35 ? 2 : 1 }
      ((x - rad).floor..(x + rad).ceil).each do |xx|
        ((top + rad).floor...bottom).each { |y| put(cv, xx, y, 2) if get(cv, xx, y) == 0 }
      end
      x += rad * 0.8
    end
    rim_pass(cv)
    make_layer(cv, tw, 0.12, FAR_PAL)
  end

  # --- mid layer: palms, banana plants and big trunks ---

  def build_mid
    tw = (@pw * 2.6).round
    @wrap = true
    cv = canvas(tw)
    base = (@ph * 0.9).round
    # thick trunks rising out of frame, with buttress roots and bark
    (tw / (@pw * 0.9)).floor.times do |i|
      x = (i + r(0.2, 0.8)) * @pw * 0.9
      wd = r(5, 8) * @s
      stroke(cv, x, base, x + r(-3, 3) * @s, -2, wd, wd * 0.75, 5, r(-2, 2) * @s)
      [-1, 1].each { |d| stroke(cv, x + d * wd * 1.4, base, x + d * wd * 0.2, base - wd * 2.2, 1.6 * @s, 1.0 * @s, 5) }
      (-2..((base + 2) / 3)).each do |k|
        y = k * 3 + (x.to_i % 3)
        put(cv, (x + r(-wd * 0.3, wd * 0.3)).round, y, 6) if @rng.rand < 0.5
      end
    end
    (tw / (@pw * 0.42)).floor.times do |i|
      x = (i + r(0.0, 0.6)) * @pw * 0.42
      palm(cv, x, base, @ph * r(0.55, 0.72), r(-10, 10) * @s)
    end
    (tw / (@pw * 0.35)).floor.times do |i|
      x = (i + r(0.3, 0.9)) * @pw * 0.35
      banana(cv, x, base, @ph * r(0.32, 0.42))
    end
    rim_pass(cv)
    make_layer(cv, tw, 0.3, MID_PAL)
  end

  # --- near layer: ground, ferns, bushes; mushrooms and flowers are glowing sprites placed on it ---

  def build_near
    tw = (@pw * 3).round
    @wrap = true
    cv = canvas(tw)
    period = 2 * Math::PI / tw
    @ground = Array.new(tw) do |x|
      (@gy + (1.6 * Math.sin(x * period * 6) + 1.0 * Math.sin(x * period * 17 + 2)) * @s).round
    end
    @glows = []
    # bushes
    (tw / (@pw * 0.2)).floor.times do |i|
      x = (i + r(0, 1)) * @pw * 0.2
      gy = @ground[x.floor % tw]
      3.times { |k| rad = r(3, 6) * @s; disc(cv, x + (k - 1) * rad, gy - rad * 0.6, rad) { |dx, dy| -dx * 0.5 + dy > rad * 0.3 ? 2 : 1 } }
    end
    # ferns, some carrying glowing flowers
    (tw / (@pw * 0.16)).floor.times do |i|
      x = (i + r(0, 1)) * @pw * 0.16
      gy = @ground[x.floor % tw]
      size = @ph * r(0.12, 0.2)
      fern(cv, x, gy, size)
      next unless @rng.rand < 0.8
      @glows << Glow.new(x + r(-size * 0.5, size * 0.5), gy - size * r(0.45, 0.8), :flower,
                         [MAGENTA, MAGENTA, CYAN].sample(random: @rng), 1, r(0, 6.28), 0.0)
    end
    # grass tufts
    (tw / 3).times do
      x = r(0, tw)
      gy = @ground[x.floor % tw]
      @rng.rand(2..4).times { stroke(cv, x, gy, x + r(-2.5, 2.5) * @s, gy - r(2, 5) * @s, 1, 1, 1) }
    end
    # ground with a mossy top edge
    tw.times do |x|
      g = @ground[x]
      (g...@ph).each do |y|
        v = if y == g then 4
            elsif @rng.rand < 0.035 * (1 - (y - g).to_f / (@ph - g)) then 8 # glowing moss specks
            elsif y.odd? && (x * 7 + y * 3) % 11 == 0 then 2
            else 7
            end
        put(cv, x, y, v)
      end
    end
    rim_pass(cv)
    # mushroom clusters on the ground
    (tw / (@pw * 0.14)).floor.times do |i|
      x = (i + r(0.1, 0.9)) * @pw * 0.14
      hue = [CYAN, CYAN, LIME, MAGENTA].sample(random: @rng)
      @rng.rand(1..3).times do |k|
        mx = x + k * r(3, 5) * @s
        @glows << Glow.new(mx, @ground[mx.floor % tw] + 1, :mush, hue, r(1.6, 3.4) * @s * (k.zero? ? 1.2 : 0.8),
                           r(0, 6.28), 0.0)
      end
    end
    @mush_sprites = {}
    make_layer(cv, tw, 0.55, NEAR_PAL)
  end

  # --- foreground: a canopy fringe at the top and huge monstera leaves in the bottom corners ---

  def build_fg
    @wrap = false
    cw = @pw + 2 * FG_M
    top = canvas(cw)
    x = 0.0
    while x < cw
      rad = r(2.5, 6) * @s
      yy = r(-rad, rad * 0.3)
      yy += rad * 0.8 if (x - FG_M - @moon_x).abs < @moon_r * 2.5 # thinner over the moon
      disc(top, x, yy, rad) { |dx, dy| -dx * 0.5 + dy > rad * 0.3 ? 2 : 1 }
      if @rng.rand < 0.45
        len = @ph * r(0.08, 0.2)
        leaf(top, x, yy + rad * 0.6, Math::PI / 2 + r(-0.5, 0.5), len, len * 0.22, @rng.rand < 0.5 ? :blade : :fern, 0.1)
      end
      x += rad * r(0.9, 1.8)
    end
    rim_pass(top)

    bot = canvas(cw)
    [[FG_M - 4 * @s, 1], [cw - FG_M + 4 * @s, -1]].each do |cx, dir|
      by = @ph + 3 * @s
      specs = [[0.32, 0.5], [0.72, 0.42], [-0.12, 0.4], [1.05, 0.3]]
      specs.each do |tilt, sz|
        ang = -Math::PI / 2 + dir * tilt
        len = @ph * sz
        stem = len * 0.35
        sx = cx + Math.cos(ang) * stem
        sy = by + Math.sin(ang) * stem
        stroke(bot, cx, by, sx, sy, 1.6 * @s, 1.2 * @s, 5)
        leaf(bot, sx, sy, ang + dir * 0.15, len, len * 0.34, :monstera, 0.12)
      end
      fern(bot, cx + dir * @pw * 0.1, by, @ph * 0.28, 5)
    end
    rim_pass(bot)
    [make_layer(top, cw, 0, FG_PAL), make_layer(bot, cw, 0, FG_PAL)]
  end

  # --- vines hang from the canopy fringe; their tips glow ---

  def build_vines
    t = @fg_top.tile
    @vines = []
    n = [(@pw / 14.0).round, 5].max
    n.times do |i|
      x = ((i + r(0.2, 0.8)) * @pw / n).round
      next if x < 3 || x > @pw - 4
      col = x + FG_M
      y0 = (0...@ph).select { |y| t[y][col] != 0 }.max || 0
      len = @ph * r(0.12, 0.42)
      leaves = (3..len.to_i).step([(3 * @s).round, 2].max).map { |k| [k, k.odd? ? 1 : -1] }
      @vines << Vine.new(x, y0, len, r(0, 6.28), [LIME, CYAN, LIME, MAGENTA].sample(random: @rng), leaves, 0.0)
    end
  end

  def draw_vines(pix)
    @vines.each do |v|
      n = v.len.to_i
      tx = ty = nil
      (0..n).each do |i|
        t = i.to_f / n
        x = v.x + (Math.sin(@tick * 0.045 + v.phase) * 2.2 * @s + @shake * 1.8 * Math.sin(@tick * 1.7 + i)) * t**1.4
        y = v.y + i
        plot(pix, x, y, VINE, 1.0)
        tx = x
        ty = y
      end
      v.leaves.each do |k, d|
        t = k.to_f / n
        x = v.x + (Math.sin(@tick * 0.045 + v.phase) * 2.2 * @s) * t**1.4
        plot(pix, x + d, v.y + k, VINE_LEAF, 1.0)
        plot(pix, x + 2 * d, v.y + k - 1, VINE_LEAF, 0.8)
      end
      b = breathe(v.phase) + v.flick
      glow(pix, tx, ty + 1, v.hue, b, 2.2 * @s * (1 + v.flick))
      plot(pix, tx, ty + 1, mix(v.hue, WHITE, (0.3 + v.flick).clamp(0.0, 1.0)), 1.0)
      sparkle(pix, tx, ty + 1, v.flick) if v.flick > 0.15
    end
  end

  # --- fireflies ---

  def build_fireflies
    @flies = Array.new([(@pw * @ph / 360), 12].max) do
      Fly.new(r(0, @pw), r(@ph * 0.3, @ph * 0.92), r(-0.25, 0.25), r(0, 6.28), 0.0)
    end
  end

  def move_fly(f)
    f.x += f.vx + 0.35 * Math.sin(@tick * 0.04 + f.phase)
    f.y += 0.28 * Math.sin(@tick * 0.031 + f.phase * 1.7)
    f.x %= @pw
    f.y = f.y.clamp(@ph * 0.25, @ph - 3.0)
    f.blink *= 0.72
  end

  def draw_flies(pix)
    @flies.each do |f|
      b = (0.15 + 0.6 * Math.sin(@tick * 0.08 + f.phase).abs**3) + f.blink
      plot(pix, f.x, f.y, FIREFLY, b)
      a = (b - 0.4) * 0.45
      [[1, 0], [-1, 0], [0, 1], [0, -1]].each { |dx, dy| plot(pix, f.x + dx, f.y + dy, FIREFLY, a) } if a > 0.03
      next if f.blink < 0.25
      [[2, 0], [-2, 0], [0, 2], [0, -2], [1, 1], [-1, -1], [1, -1], [-1, 1]].each do |dx, dy|
        plot(pix, f.x + dx, f.y + dy, FIREFLY, f.blink * 0.25)
      end
    end
  end

  # --- glowing mushrooms and flowers on the near layer ---

  def breathe(ph) = 0.45 + 0.15 * Math.sin(@tick * 0.05 + ph) + 0.6 * [@kick, 1.0].min

  def draw_glows(pix)
    off = (@scroll * @near.speed).floor
    tw = @near.tw
    ring = @kick_age < 10 ? @kick_vel * (1 - @kick_age / 10.0) : 0
    @glows.each do |g|
      x = (g.x - off) % tw
      x -= tw if x > tw - 12
      next if x < -12 || x > @pw + 12
      b = breathe(g.phase) + g.flick
      if g.kind == :mush
        draw_mushroom(pix, x, g, b, ring)
      else
        glow(pix, x, g.y, g.hue, b * 0.8, 2.4 * @s * (1 + g.flick))
        core = mix(g.hue, WHITE, (0.25 + g.flick * 0.7).clamp(0.0, 1.0))
        plot(pix, x, g.y, core, 1.0)
        [[1, 0], [-1, 0], [0, 1], [0, -1]].each { |dx, dy| plot(pix, x + dx, g.y + dy, g.hue, 0.5 + 0.3 * b) }
      end
      sparkle(pix, x, g.y - (g.kind == :mush ? g.size * 1.6 : 0), g.flick) if g.flick > 0.15
    end
  end

  def mushroom_sprite(size)
    key = (size * 4).round
    @mush_sprites[key] ||= begin
      rc = key / 4.0
      stem_h = (rc * 1.1).round.clamp(1, 8)
      cells = []
      (1..stem_h).each { |i| cells << [0, -i, :stem]; cells << [1, -i, :stem] if rc > 2.6 }
      cap_y = -stem_h - 1
      hh = (rc * 0.8).ceil
      (0..hh).each do |j|
        hw = rc * 1.25 * Math.sqrt([1 - (j.to_f / (hh + 0.6))**2, 0].max)
        (-hw.round..hw.round).each do |dx|
          kind = j.zero? ? :gill : ((dx * 3 + j * 5) % 7 == 0 && j < hh ? :spot : :cap)
          cells << [dx, cap_y - j, kind]
        end
      end
      [cells, cap_y - hh / 2.0]
    end
  end

  def draw_mushroom(pix, x, g, b, ring)
    cells, cy = mushroom_sprite(g.size)
    cx = x.round
    gy = g.y.round
    glow(pix, cx + 0.5, gy + cy, g.hue, b * 0.7, g.size * 3.2)
    cap = q(mix(mix(g.hue, SKY_TOP, 0.55), g.hue, b.clamp(0.0, 1.0)))
    gill = q(mix(g.hue, WHITE, (0.35 * b + g.flick).clamp(0.0, 1.0)))
    spot = q(mix(g.hue, WHITE, 0.7))
    stem = q(mix(STEM_DARK, STEM_LIGHT, (0.35 + 0.4 * b).clamp(0.0, 1.0)))
    cols = { cap: cap, gill: gill, spot: spot, stem: stem }
    cells.each do |dx, dy, kind|
      xx = cx + dx
      yy = gy + dy
      next if xx < 0 || xx >= @pw || yy < 0 || yy >= @ph
      pix[yy * @pw + xx] = cols[kind]
    end
    return if ring < 0.04
    rr = g.size * 1.4 + @kick_age * 1.7 * @s
    ry = rr * 0.45
    steps = (rr * 4).ceil
    steps.times do |i|
      a = 2 * Math::PI * i / steps
      plot(pix, cx + 0.5 + Math.cos(a) * rr, gy - 0.5 + Math.sin(a) * ry, g.hue, ring * 0.7)
    end
  end

  def sparkle(pix, x, y, k)
    plot(pix, x, y, WHITE, k)
    (1..2).each do |d|
      [[d, 0], [-d, 0], [0, d], [0, -d]].each { |dx, dy| plot(pix, x + dx, y + dy, WHITE, k * (0.8 - d * 0.25)) }
    end
  end

  def ghost_flicker(vel)
    off = (@scroll * @near.speed).floor
    seen = @glows.select { |g| ((g.x - off) % @near.tw).between?(4, @pw - 4) }
    target = (seen + @vines).sample(random: @rng)
    target.flick = [0.6 + vel, 1.0].min if target
  end

  # soft round glow, alpha falling off with distance (radius in pixels)
  def glow(pix, cx, cy, col, strength, rad)
    return if strength < 0.03
    x0 = (cx - rad).floor
    x1 = (cx + rad).ceil
    y0 = (cy - rad).floor
    y1 = (cy + rad).ceil
    (y0..y1).each do |y|
      next if y < 0 || y >= @ph
      dy = y + 0.5 - cy
      (x0..x1).each do |x|
        next if x < 0 || x >= @pw
        dx = x + 0.5 - cx
        d = Math.sqrt(dx * dx + dy * dy) / rad
        next if d >= 1
        k = y * @pw + x
        pix[k] = mix(pix[k], col, ((1 - d)**2 * 0.55 * strength).clamp(0.0, 0.9))
      end
    end
  end

  # --- flash sweep: per column band, how far the canopy is lit by the snare flash ---

  def update_flash_bands
    if @flash < 0.03
      @band_flash.fill(0)
      return
    end
    front = @flash_age * 16 * @s
    @nb.times do |b|
      x = (b << BAND) + (1 << (BAND - 1))
      d = ((x - @flash_x).abs - front) / (14 * @s)
      a = @flash * (Math.exp(-d * d) * 0.9 + 0.22)
      @band_flash[b] = (a * FLASH_LV).round.clamp(0, FLASH_LV)
    end
  end

  # --- layer blitting ---

  def draw_layer(pix, l, amp, shake_amp)
    off = (@scroll * l.speed).floor
    tw = l.tw
    tile = l.tile
    fp = l.fpals
    flat = @flash < 0.03
    pal0 = fp[0]
    bands = @band_flash
    pw = @pw
    span = [@gy - l.y0, 1].max.to_f
    (l.y0...l.y1).each do |y|
      row = tile[y]
      h = ((@gy - y) / span).clamp(0.0, 1.0)**1.5
      sw = (amp * @s * h * Math.sin(@tick * 0.04 + y * 0.05) +
            shake_amp * 2 * @s * @shake * h * Math.sin(@tick * 1.9 + y * 0.7)).round
      sx = (off - sw) % tw
      base = y * pw
      x = 0
      if flat
        while x < pw
          v = row[sx]
          pix[base + x] = pal0[v] if v != 0
          x += 1
          sx += 1
          sx = 0 if sx == tw
        end
      else
        while x < pw
          v = row[sx]
          pix[base + x] = fp[bands[x >> BAND]][v] if v != 0
          x += 1
          sx += 1
          sx = 0 if sx == tw
        end
      end
    end
  end

  def draw_fg(pix, l, anchor)
    tile = l.tile
    fp = l.fpals
    bands = @band_flash
    flat = @flash < 0.03
    pal0 = fp[0]
    pw = @pw
    dip = anchor == :bottom ? (@kick * 2.2 * @s).round.clamp(0, (4 * @s).ceil) : (@kick * 0.8 * @s).round
    lim = FG_M - 1
    y_end = [l.y1 + dip, @ph].min
    (l.y0...y_end).each do |y|
      sy = y - dip
      next if sy < 0
      span = l.spans[sy] or next
      h = anchor == :bottom ? ((@ph - y) / (@ph * 0.6)).clamp(0.0, 1.0) : (y / (@ph * 0.3)).clamp(0.0, 1.0)
      s = (h * (2.2 * @s * Math.sin(@tick * 0.035 + (anchor == :bottom ? 0 : 2)) +
                2.5 * @s * @shake * Math.sin(@tick * 1.7 + y * 0.6))).round.clamp(-lim, lim)
      row = tile[sy]
      xa = [span[0] - FG_M + s, 0].max
      xb = [span[1] - FG_M + s, pw - 1].min
      base = y * pw
      d = FG_M - s
      x = xa
      while x <= xb
        v = row[x + d]
        pix[base + x] = (flat ? pal0 : fp[bands[x >> BAND]])[v] if v != 0
        x += 1
      end
    end
  end

  # --- mist: two drifting fog bands (behind the palms and along the ground) ---

  def build_mist
    @mist_far = mist_band(@ph * 0.72, @ph * 0.12, 0.34, 0.018, 0.6)
    @mist_low = mist_band(@ph * 0.93, @ph * 0.09, 0.42, 0.03, 1.0)
  end

  def mist_band(cy, spread, alpha, speed, ripple)
    rows = []
    (0...@ph).each do |y|
      f = Math.exp(-(((y + 0.5 - cy) / spread)**2))
      rows << [y, f * alpha] if f * alpha > 0.03
    end
    { rows: rows, speed: speed, ripple: ripple }
  end

  def draw_mist(pix, m)
    @mist_cache.clear if @mist_cache.size > 3000
    t = @tick * m[:speed]
    pw = @pw
    sa = Array.new(pw) { |x| Math.sin(x * 0.055 / @s + t) }
    ca = Array.new(pw) { |x| Math.cos(x * 0.055 / @s + t) }
    s2 = Array.new(pw) { |x| Math.sin(x * 0.14 / @s - t * 1.7) }
    rip = nil
    if @kick_age < 12 && m[:ripple] > 0
      front = @kick_age * 9 * @s
      amp = @kick_vel * (1 - @kick_age / 12.0) * 0.5 * m[:ripple]
      cx = pw / 2.0
      rip = Array.new(pw) { |x| amp * [1 - (((x - cx).abs - front) / (6 * @s)).abs, 0].max }
    end
    cache = @mist_cache
    m[:rows].each do |y, f|
      sb = Math.sin(y * 0.25)
      cb = Math.cos(y * 0.25)
      base = y * pw
      x = 0
      while x < pw
        d = f * (0.62 + 0.25 * (sa[x] * cb + ca[x] * sb) + 0.18 * s2[x])
        d += rip[x] * f * 2 if rip
        lvl = (d * 10).round
        if lvl > 0
          lvl = 8 if lvl > 8
          c = pix[base + x]
          e = (cache[c] ||= Array.new(9))
          pix[base + x] = e[lvl] ||= q(mix(c, MIST, lvl / 10.0))
        end
        x += 1
      end
    end
  end

  # --- helpers ---

  def gradient(stops, t)
    i = stops.rindex { |s, _| s <= t } || 0
    i = stops.size - 2 if i >= stops.size - 1
    (t0, c0), (t1, c1) = stops[i], stops[i + 1]
    mix(c0, c1, ((t - t0) / (t1 - t0)).clamp(0.0, 1.0))
  end

  def plot(pix, x, y, col, a)
    xi = x.floor
    yi = y.floor
    return if xi < 0 || yi < 0 || xi >= @pw || yi >= @ph || a <= 0.02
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
