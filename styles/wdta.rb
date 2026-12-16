# "We don't talk anymore": a rainy night street seen from the side. Two apartment blocks face each other
# across the road; in one lit balcony window on each side a small silhouette stares down at a glowing phone.
# Typing bubbles drift out over the street toward the other window, but every one of them dissolves into
# sparkles halfway across: the message never arrives. Below, the wet road mirrors the windows, the neon and
# the streetlamp; a car swishes past now and then. Deep indigo night, amber windows, lilac / teal neon.
# /kick  = city windows, skyline lights and the neon heart pulse, the road reflections ripple (with a few
#          splash rings), both figures nod
# /snare = a typing bubble launches from one phone (alternating sides) and that screen flashes; the bubble
#          floats out over the street and breaks up into sparkles before it reaches the other window
# /hat   = raindrops glint, stars twinkle, a few windows flicker
# idle   = rain falls and splashes, clouds drift past the moon, someone looks up from their phone now and
#          then, rooftop beacons blink, the left neon sign and half of the heart sputter, cars pass
class WdtaStyle < VJ::Style
  SKY_TOP    = [0x07, 0x06, 0x1a].freeze
  SKY_MID    = [0x1a, 0x14, 0x42].freeze
  SKY_LOW    = [0x3e, 0x26, 0x66].freeze
  SKY_HOR    = [0x6e, 0x3e, 0x80].freeze
  STAR       = [0xf0, 0xe8, 0xff].freeze
  MOON       = [0xff, 0xf2, 0xd6].freeze
  MOON_DARK  = [0x2e, 0x26, 0x5a].freeze
  MOON_HALO  = [0xa8, 0x96, 0xe0].freeze
  CLOUD      = [0x24, 0x1c, 0x4a].freeze
  CLOUD_LIT  = [0x6e, 0x5e, 0xa4].freeze
  FAR_CITY   = [0x2c, 0x20, 0x52].freeze
  FAR_EDGE   = [0x44, 0x34, 0x74].freeze
  NEAR_CITY  = [0x17, 0x11, 0x30].freeze
  NEAR_EDGE  = [0x2e, 0x24, 0x52].freeze
  CITY_WARM  = [0xff, 0xc0, 0x70].freeze
  CITY_COOL  = [0x8a, 0xe0, 0xff].freeze
  FACADE     = [0x20, 0x18, 0x3a].freeze
  FACADE_LO  = [0x2a, 0x1e, 0x46].freeze
  FACADE_HI  = [0x3c, 0x2e, 0x62].freeze
  FACADE_DK  = [0x13, 0x0e, 0x24].freeze
  LEDGE      = [0x34, 0x2a, 0x56].freeze
  ROOF       = [0x12, 0x0d, 0x22].freeze
  ROOF_HI    = [0x4a, 0x3c, 0x76].freeze
  WIN_OFF    = [0x10, 0x0e, 0x24].freeze
  WIN_DIM    = [0x9a, 0x5e, 0x4a].freeze
  WIN_WARM   = [0xff, 0xb4, 0x5c].freeze
  WIN_TV     = [0x6a, 0x9e, 0xff].freeze
  WIN_LILAC  = [0xc8, 0x8a, 0xe8].freeze
  PULSE      = [0xff, 0xf0, 0xd0].freeze
  AC         = [0x7a, 0x74, 0x92].freeze
  AC_DK      = [0x48, 0x42, 0x62].freeze
  TANK       = [0x3a, 0x32, 0x5a].freeze
  TANK_HI    = [0x5e, 0x52, 0x8a].freeze
  BEACON     = [0xff, 0x3a, 0x5a].freeze
  FRAME      = [0x0e, 0x0a, 0x1a].freeze
  ROOM_DARK  = [0x70, 0x36, 0x40].freeze
  ROOM_LIT   = [0xff, 0xbe, 0x74].freeze
  SHADE      = [0xff, 0xe6, 0xb4].freeze
  BULB       = [0xff, 0xfa, 0xe8].freeze
  CORD       = [0x3a, 0x22, 0x2a].freeze
  CURTAIN    = [0x9a, 0x6a, 0xb8].freeze
  CURTAIN_DK = [0x6a, 0x42, 0x8a].freeze
  FRAME_ART  = [0x5a, 0x34, 0x3a].freeze
  RAIL       = [0x18, 0x12, 0x2a].freeze
  RAIL_HI    = [0x7a, 0x6a, 0xa0].freeze
  SLAB       = [0x34, 0x2a, 0x54].freeze
  SLAB_HI    = [0x6a, 0x5c, 0x94].freeze
  POT        = [0x9a, 0x52, 0x3e].freeze
  LEAF       = [0x2e, 0x6e, 0x58].freeze
  LEAF_HI    = [0x5a, 0xa8, 0x7a].freeze
  HAIR       = [0x0b, 0x07, 0x14].freeze
  BODY       = [0x15, 0x0f, 0x26].freeze
  SKIN       = [0x3c, 0x3a, 0x6a].freeze
  RIM        = [0x6e, 0x3a, 0x3a].freeze
  PHONE      = [0xb8, 0xec, 0xff].freeze
  PHONE_GLOW = [0x4a, 0xb8, 0xff].freeze
  WHITE      = [0xff, 0xff, 0xff].freeze
  TEAL       = [0x3a, 0xf4, 0xdc].freeze
  LILAC      = [0xc4, 0x8c, 0xff].freeze
  PINK       = [0xff, 0x5e, 0xb8].freeze
  NEON_OFF   = [0x3a, 0x28, 0x4c].freeze
  SIGN_BOX   = [0x14, 0x0c, 0x22].freeze
  SHUTTER    = [0x5a, 0x54, 0x72].freeze
  SHUTTER_DK = [0x3e, 0x38, 0x56].freeze
  DOOR_GLASS = [0xe8, 0xa0, 0x5a].freeze
  WALK       = [0x34, 0x2c, 0x4e].freeze
  WALK_LINE  = [0x26, 0x20, 0x3c].freeze
  CURB       = [0x66, 0x5a, 0x86].freeze
  ROAD_TOP   = [0x14, 0x10, 0x28].freeze
  ROAD_BOT   = [0x08, 0x06, 0x14].freeze
  LANE       = [0x6a, 0x60, 0x86].freeze
  POLE       = [0x22, 0x1e, 0x34].freeze
  POLE_HI    = [0x50, 0x48, 0x6e].freeze
  LAMP       = [0xff, 0xf0, 0xc0].freeze
  LAMP_LIGHT = [0xff, 0xc4, 0x7c].freeze
  RAIN       = [0x9c, 0xa4, 0xdc].freeze
  RAIN_LIT   = [0xff, 0xe8, 0xc4].freeze
  SPLASH     = [0xb8, 0xc0, 0xf0].freeze
  CAR_GLASS  = [0x4a, 0x58, 0x8a].freeze
  TIRE       = [0x0a, 0x08, 0x10].freeze
  HEADLIGHT  = [0xff, 0xf6, 0xd8].freeze
  TAILLIGHT  = [0xff, 0x2e, 0x4e].freeze
  CAR_COLORS = [[0x5e, 0x54, 0x92], [0x8e, 0x3c, 0x62], [0x3a, 0x6c, 0x8e], [0xa8, 0xa2, 0xbe]].map(&:freeze).freeze
  # per side: [fill, edge, dot, dot (active)]; left = teal, right = lilac
  BUBBLE = [
    [[0xe4, 0xff, 0xfa], [0x3a, 0xd8, 0xc4], [0x9a, 0xc8, 0xc4], [0x2a, 0x6a, 0x6a]],
    [[0xf6, 0xec, 0xff], [0xb0, 0x7c, 0xff], [0xc0, 0xa8, 0xdc], [0x5a, 0x3a, 0x8a]]
  ].map { |s| s.map(&:freeze).freeze }.freeze

  # sprites face right (toward the street for the left window); the right side is mirrored
  HEAD_SHORT = %w[.hhhh. hhhhhh hhhhss hhhsss hhhsss .hhss.].freeze
  HEAD_LONG  = %w[.hhhh. hhhhhh hhhhss hhhsss hhhsss hhhss. hhh... hh....].freeze
  BODY_ART   = %w[
    ...bb......
    .bbbbbbb...
    bbbbbbbbb..
    bbbbbbbbaa.
    bbbbbbb..ap
    bbbbbbb...p
    bbbbbbb....
    bbbbbbb....
    bbbbbbb....
    bbbbbbb....
  ].freeze
  BUBBLE_ART = %w[..ooooooo.. .offfffffo. offfffffffo offdfdfdffo offfffffffo .offfffffo. ..ofooooo.. ..oo.......].freeze
  HEART_ART  = %w[.pp...pp. p..p.p..p p...p...p p.......p .p.....p. ..p...p.. ...p.p... ....p....].freeze
  CAR_ART    = %w[
    .......cccccccc.........
    ......cGGGGcGGGGc.......
    ....cccccccccccccccc....
    .tcccccccccccccccccccch.
    .cccccccccccccccccccccc.
    ..cccwwwcccccccccwwwccc.
    .....ww..........ww.....
  ].freeze
  BODY_U = 11 # body sprite column / row inside the feature window (unscaled)
  BODY_V = 9
  RAIL_V = 16 # railing row
  FLIGHT = 52.0 # frames a bubble would need to reach the far phone; it is gone well before

  Star = Struct.new(:x, :y, :b, :tw)
  Drop = Struct.new(:x, :y, :vy, :len, :floor, :glint)
  Win = Struct.new(:px, :pal, :off, :lit, :flick)
  Bubble = Struct.new(:side, :age, :t, :dis, :x, :y, :thr)
  Spark = Struct.new(:x, :y, :vx, :vy, :life, :col)
  Ring = Struct.new(:x, :y, :r, :life)
  Car = Struct.new(:x, :dir, :v, :col)

  def initialize(*)
    @tick = 0
    @kick = 0.0
    @nod = 0.0
    @snares = 0
    @flash = [0.0, 0.0]
    @look = [0, 0]
    @bubbles = []
    @sparks = []
    @rings = []
    @car = nil
    @car_wait = 90
    @sign_off = 0
    @heart_off = 0
    super
  end

  def setup
    @pw, @ph = VJ.pixel_grid(w, h)
    @qcache = {}
    @sc = @ph >= 140 ? 2 : 1 # sprite scale
    @street = (@ph * 0.78).round                               # first sidewalk row
    @road = [@street + [(@ph * 0.05).round, 3].max, @ph - 4].min # first road row
    @lx1 = (@pw * 0.3).round                                   # left block ends here
    @rx0 = @pw - @lx1                                          # right block starts here
    @ltop = (@ph * 0.1).round
    @rtop = (@ph * 0.17).round
    @fww = 26 * @sc
    @fwh = 22 * @sc
    @fy = (@ph * 0.27).round
    @fwx = [[@lx1 - @fww - 3 * @sc, 1].max, [@rx0 + 3 * @sc, @pw - @fww - 1].min]
    @bg = Array.new(@pw * @ph)
    @sky = Array.new(@pw * @ph, false)
    @lamp_mask = Array.new(@pw * @ph, false)
    @windows = []
    @beacons = []
    build_sky
    build_moon
    build_skyline
    build_buildings
    build_feature_windows
    build_neon
    build_street
    build_lamp
    build_reflection
    build_clouds
    build_sprites
    build_rain
    @bubbles.clear
    @sparks.clear
    @rings.clear
    @car = nil
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'
      @kick = [@kick + 0.75 * vel, 1.0].min
      @nod = 1.0
      2.times { @rings << Ring.new(rand(@pw).to_f, rand(@road + 1...@ph).to_f, 0.5, 1.0) }
    when '/snare'
      side = @snares % 2
      @snares += 1
      @flash[side] = [vel, 1.0].min
      @look[side] = 0
      launch(side)
    when '/hat'
      @drops.each { |d| d.glint = 1.0 if rand < 0.3 * vel }
      (1 + 3 * vel).to_i.times { s = @stars.sample; s.tw = 1.0 if s }
      (1 + 2 * vel).to_i.times { w = @windows.sample; w.flick = rand(3..8) if w }
    end
  end

  def update
    @tick += 1
    @kick *= 0.86
    @nod *= 0.75
    @flash.map! { |f| f * 0.9 }
    2.times do |s|
      if @look[s] > 0 then @look[s] -= 1
      elsif rand < 1.0 / 260 then @look[s] = rand(40..90)
      end
    end
    @stars.each { |s| s.tw *= 0.85 }
    @windows.each { |w| w.flick -= 1 if w.flick > 0 }
    (w = @windows.sample) && w.flick = rand(4..10) if rand < 0.03
    @sign_off -= 1
    @sign_off = rand(2..6) if @sign_off < -40 && rand < 0.04
    @heart_off -= 1
    @heart_off = rand(3..12) if @heart_off < -60 && rand < 0.025
    update_rain
    update_bubbles
    @sparks.each do |s|
      s.x += s.vx
      s.y += s.vy
      s.vy += 0.015
      s.vx *= 0.97
      s.life *= 0.93
    end
    @sparks.reject! { |s| s.life < 0.06 }
    @rings.each { |r| r.r += 0.35 * @sc; r.life *= 0.86 }
    @rings.reject! { |r| r.life < 0.08 }
    update_car
  end

  def render
    pix = @bg.dup
    draw_stars(pix)
    draw_clouds(pix)
    draw_windows(pix)
    draw_beacons(pix)
    draw_neon(pix)
    2.times do |s|
      draw_room(pix, s)
      draw_figure(pix, s)
    end
    draw_road(pix)
    draw_car(pix) if @car
    @rings.each { |r| draw_ring(pix, r) }
    draw_rain(pix)
    @bubbles.each { |b| draw_bubble(pix, b) }
    @sparks.each { |s| draw_spark(pix, s) }
    VJ.pixels(pix, @pw, @ph)
  end

  private

  # --- sky: gradient with a lilac city glow near the street, stars drawn per frame ---

  def build_sky
    stops = [[0.0, SKY_TOP], [0.45, SKY_MID], [0.8, SKY_LOW], [1.0, SKY_HOR]]
    @street.times do |y|
      t = y.to_f / [@street - 1, 1].max
      i = stops.rindex { |s, _| s <= t } || 0
      i = stops.size - 2 if i >= stops.size - 1
      (t0, c0), (t1, c1) = stops[i], stops[i + 1]
      c = q(mix(c0, c1, ((t - t0) / (t1 - t0)).clamp(0.0, 1.0)))
      @pw.times { |x| @bg[y * @pw + x] = c; @sky[y * @pw + x] = true }
    end
    rng = Random.new(3)
    @stars = Array.new([@pw * @ph / 110, 20].max) do
      Star.new(rng.rand(@pw), rng.rand((@ph * 0.42).to_i), rng.rand(0.2..0.75), 0.0)
    end
  end

  def draw_stars(pix)
    @stars.each do |s|
      k = s.y * @pw + s.x
      next unless @sky[k]
      b = s.b * (0.75 + 0.25 * Math.sin(@tick * 0.05 + s.x * 1.7))
      plot(pix, s.x, s.y, STAR, b + s.tw * 0.5)
      next if s.tw < 0.15
      [[1, 0], [-1, 0], [0, 1], [0, -1]].each { |dx, dy| plot(pix, s.x + dx, s.y + dy, STAR, s.tw * 0.55) }
    end
  end

  # --- crescent moon with a soft halo, between the two blocks ---

  def build_moon
    mx = @pw * 0.5
    my = @ph * 0.12
    r = [@ph * 0.045, 2.6].max
    ((my - r * 2.8).floor..(my + r * 2.8).ceil).each do |y|
      next if y < 0 || y >= @street
      ((mx - r * 2.8).floor..(mx + r * 2.8).ceil).each do |x|
        next if x < 0 || x >= @pw
        k = y * @pw + x
        d = Math.hypot(x + 0.5 - mx, y + 0.5 - my)
        if d <= r
          shadow = Math.hypot(x + 0.5 - mx - r * 0.5, y + 0.5 - my + r * 0.25) < r * 0.88
          @bg[k] = q(shadow ? mix(@bg[k], MOON_DARK, 0.6) : (d > r - 1 ? mix(MOON, MOON_HALO, 0.3) : MOON))
        elsif d < r * 2.8
          @bg[k] = q(mix(@bg[k], MOON_HALO, ((r * 2.8 - d) / (r * 1.8)).clamp(0.0, 1.0)**2 * 0.3))
        end
      end
    end
  end

  # --- distant skyline in the gap: two silhouette layers with tiny lit windows ---

  def build_skyline
    rng = Random.new(5)
    [[FAR_CITY, FAR_EDGE, 0.16, 0.40, 0.22], [NEAR_CITY, NEAR_EDGE, 0.07, 0.22, 0.35]].each do |col, edge, hlo, hhi, lit|
      x = @lx1 - 6
      while x < @rx0 + 6
        bw = rng.rand(5..12) * @sc
        top = @street - (@ph * rng.rand(hlo..hhi)).round
        (x...x + bw).each do |xx|
          next if xx < 0 || xx >= @pw
          (top...@street).each do |y|
            k = y * @pw + xx
            @bg[k] = y == top || xx == x ? edge : col
            @sky[k] = false
          end
        end
        if rng.rand < 0.35 # antenna
          ax = x + bw / 2
          (top - 3 * @sc...top).each { |y| (k = y * @pw + ax; @bg[k] = edge; @sky[k] = false) if y >= 0 && ax < @pw }
        end
        (top + 2...@street - 1).step(2 * @sc) do |y|
          (x + 1...x + bw - 1).step(2) do |xx|
            next if xx >= @pw || xx < 0 || rng.rand > lit
            c = rng.rand < 0.8 ? CITY_WARM : CITY_COOL
            base = mix(col, c, lit > 0.3 ? 0.75 : 0.5)
            add_window([y * @pw + xx], base, col, rng)
          end
        end
        x += bw + rng.rand(0..2)
      end
    end
  end

  # registers a lit window: pal[level] = color at kick level 0..4, written to @bg at level 0
  def add_window(px, color, off, rng, lit = true)
    pal = Array.new(5) { |l| q(mix(color, PULSE, l * 0.11)) }
    w = Win.new(px, pal, q(off), lit, 0)
    px.each { |k| @bg[k] = lit ? pal[0] : w.off }
    @windows << w if lit || rng.rand < 0.4
  end

  def draw_windows(pix)
    lvl = (@kick * 4).round.clamp(0, 4)
    @windows.each do |w|
      next if lvl.zero? && w.flick <= 0
      on = w.lit ^ (w.flick > 0)
      c = on ? w.pal[lvl] : w.off
      w.px.each { |k| pix[k] = c }
    end
  end

  # --- the two apartment blocks ---

  def build_buildings
    rng = Random.new(9)
    @feat = [] # feature window rects (with margin) to keep small windows away
    2.times do |side|
      x0, x1 = side.zero? ? [0, @lx1] : [@rx0, @pw]
      top = side.zero? ? @ltop : @rtop
      inner = side.zero? ? x1 - 1 : x0 # column facing the street
      (top...@street).each do |y|
        t = (y - top).to_f / (@street - top)
        base = q(mix(FACADE, FACADE_LO, t))
        (x0...x1).each do |x|
          k = y * @pw + x
          @sky[k] = false
          d = (x - inner).abs
          @bg[k] = if d < @sc then FACADE_HI
                   elsif d < 2 * @sc then q(mix(base, FACADE_HI, 0.5))
                   elsif (x == x0 && side == 1) || (x == x1 - 1 && side.zero?) then FACADE_DK
                   else base
                   end
        end
      end
      # parapet, water tank, antenna with a beacon
      (x0...x1).each do |x|
        @bg[top * @pw + x] = ROOF_HI
        @bg[(top + 1) * @pw + x] = ROOF if top + 1 < @street
      end
      tw = 7 * @sc
      th = 4 * @sc
      tx = side.zero? ? x0 + (x1 - x0) / 4 : x1 - (x1 - x0) / 4 - tw
      (top - th...top).each do |y|
        next if y < 0
        (tx...tx + tw).each do |x|
          k = y * @pw + x
          @bg[k] = y == top - th ? TANK_HI : (x == tx || (y - top) % (2 * @sc) == 0 ? ROOF : TANK)
          @sky[k] = false
        end
      end
      (tx + 1...tx + tw - 1).step(3 * @sc) { |x| @bg[(top - 1) * @pw + x] = ROOF } if top >= 1
      ax = side.zero? ? x1 - 5 * @sc : x0 + 5 * @sc
      ah = 7 * @sc
      (top - ah...top).each { |y| (k = y * @pw + ax; @bg[k] = TANK; @sky[k] = false) if y >= 0 }
      @beacons << [ax, top - ah - 1, side * 23]
      # floors: ledges and window grid
      floor_h = 9 * @sc
      fx = @fwx[side]
      @feat << [fx - 3 * @sc, @fy - 3 * @sc, fx + @fww + 3 * @sc, @fy + @fwh + 2 * @sc]
      y = top + 3 * @sc
      shop = side == 1 ? @street - 9 * @sc : @street
      while y + floor_h <= @street
        (x0...x1).each { |x| @bg[y * @pw + x] = LEDGE }
        wy = y + 2 * @sc
        wh = 4 * @sc
        ww = 3 * @sc
        (x0 + 3 * @sc..x1 - ww - 3 * @sc).step(6 * @sc) do |wx|
          next if wy + wh + 2 * @sc > shop
          next if @feat.any? { |a, b, c, d| wx + ww > a && wx < c && wy + wh > b && wy < d }
          next if side.zero? && wx + ww > @lx1 - 9 * @sc && wy + wh > @fy + @fwh # neon sign zone
          next if side == 1 && wx < @rx0 + 14 * @sc && wy + wh > @fy + @fwh       # heart sign zone
          r = rng.rand
          col = if r < 0.42 then nil
                elsif r < 0.72 then WIN_DIM
                elsif r < 0.9 then WIN_WARM
                elsif r < 0.96 then WIN_TV
                else WIN_LILAC
                end
          px = []
          (wy...wy + wh).each { |yy| (wx...wx + ww).each { |xx| px << yy * @pw + xx } }
          add_window(px, col || WIN_WARM, WIN_OFF, rng, !col.nil?)
          px.first(ww).each { |k| @bg[k] = q(mix(@bg[k], FRAME, 0.35)) } if col # top of the frame shades the pane
          if rng.rand < 0.3 # AC unit under the window
            (wy + wh + @sc...wy + wh + 3 * @sc).each do |yy|
              (wx...wx + ww).each { |xx| @bg[yy * @pw + xx] = yy == wy + wh + 2 * @sc ? AC_DK : AC }
            end
          end
        end
        y += floor_h
      end
      build_ground_floor(side, x0, x1)
    end
  end

  def build_ground_floor(side, x0, x1)
    if side.zero? # lobby door with warm glass
      dw = 5 * @sc
      dh = 8 * @sc
      dx = x0 + (x1 - x0) / 3
      (@street - dh...@street).each do |y|
        (dx - @sc...dx + dw + @sc).each do |x|
          inside = x >= dx && x < dx + dw && y >= @street - dh + @sc
          @bg[y * @pw + x] = inside ? (x == dx + dw / 2 ? q(mix(DOOR_GLASS, FRAME, 0.5)) : DOOR_GLASS) : FRAME
        end
      end
      (@street - dh - 2 * @sc...@street - dh).each { |y| (dx - 2 * @sc...dx + dw + 2 * @sc).each { |x| @bg[y * @pw + x] = LEDGE } }
    else # closed shop: roller shutter
      top = @street - 7 * @sc
      (top...@street).each do |y|
        (x0 + 3 * @sc...x1 - 2 * @sc).each do |x|
          @bg[y * @pw + x] = (y - top) % (2 * @sc) < @sc ? SHUTTER : SHUTTER_DK
        end
      end
      @strip = (x0 + 3 * @sc...x1 - 2 * @sc).map { |x| (top - 2 * @sc) * @pw + x }
    end
  end

  def draw_beacons(pix)
    @beacons.each do |x, y, ph|
      next if y < 1
      on = ((@tick + ph) % 50) < 7
      plot(pix, x, y, BEACON, on ? 1.0 : 0.35)
      next unless on
      [[1, 0], [-1, 0], [0, -1]].each { |dx, dy| plot(pix, x + dx, y + dy, BEACON, 0.35) }
    end
  end

  # --- the two feature windows: lamp-lit room, curtain, balcony railing and a plant in front ---
  # local coords (u, v): u grows toward the street; the right window is mirrored

  def gx(side, u) = side.zero? ? @fwx[0] + u : @fwx[1] + @fww - 1 - u

  def build_feature_windows
    s = @sc
    @room = [[], []]  # [k, pal]
    @front = [[], []] # [k, color]: railing, slab and plant, drawn over the figure
    lu = 6.5 * s
    lv = 5.0 * s
    2.times do |side|
      pals = {}
      (0...@fwh).each do |v|
        y = @fy + v
        (-s...@fww + 3 * s).each do |u|
          x = gx(side, u)
          next if x < 0 || x >= @pw
          k = y * @pw + x
          if v >= @fwh - 2 * s # balcony slab, sticks out a little toward the street
            @front[side] << [k, v == @fwh - 2 * s ? SLAB_HI : SLAB]
            next
          end
          next if u < 0 || u >= @fww
          if u < s || u >= @fww - s || v < s
            @bg[k] = FRAME
            next
          end
          d = (Math.hypot(u - lu, (v - lv) * 1.3) / (@fww * 0.85)).clamp(0.0, 1.0)
          c = mix(ROOM_LIT, ROOM_DARK, d**0.8)
          if u < 4 * s # curtain, folds
            c = mix(((u / s) % 2).zero? ? CURTAIN_DK : CURTAIN, ROOM_LIT, 0.18 * (1 - d))
          elsif u >= 19 * s && u < 23 * s && v >= 3 * s && v < 6 * s # a small framed picture
            c = u == 19 * s || u >= 23 * s - s || v == 3 * s || v >= 6 * s - s ? FRAME_ART : mix(c, CURTAIN, 0.35)
          end
          c = q(c)
          pal = pals[c] ||= [c, q(mix(c, SHADE, 0.1)), q(mix(c, SHADE, 0.2))]
          @bg[k] = c
          @room[side] << [k, pal]
        end
      end
      # pendant lamp
      cu = 6 * s
      (s...3 * s).each { |v| s.times { |i| set_bg(gx(side, cu + i), @fy + v, CORD) } }
      (3 * s...5 * s).each do |v|
        inset = v < 4 * s ? s : 0
        (4 * s + inset...9 * s - inset).each { |u| set_bg(gx(side, u), @fy + v, v >= 5 * s - s && u > 5 * s && u < 8 * s ? BULB : SHADE) }
      end
      # railing: top rail, bars every other column
      rail = RAIL_V * s
      (-s...@fww + 3 * s).each do |u|
        x = gx(side, u)
        next if x < 0 || x >= @pw
        s.times { |i| @front[side] << [(@fy + rail + i) * @pw + x, i.zero? ? RAIL_HI : RAIL] }
        next unless ((u / s) % 2).zero?
        (rail + s...@fwh - 2 * s).each { |v| @front[side] << [(@fy + v) * @pw + x, RAIL] }
      end
      # potted plant on the inner side of the balcony
      ((RAIL_V + 1) * s...@fwh - 2 * s).each do |v|
        (2 * s...5 * s).each { |u| @front[side] << [(@fy + v) * @pw + gx(side, u), v == (RAIL_V + 1) * s ? q(mix(POT, WHITE, 0.2)) : POT] }
      end
      [[3, 12], [2, 13], [4, 13], [1, 14], [3, 14], [5, 14], [2, 15], [3, 15], [4, 15], [6, 13], [0, 13], [5, 12], [1, 12]].each do |pu, pv|
        s.times do |i|
          s.times do |j|
            @front[side] << [(@fy + pv * s + j) * @pw + gx(side, pu * s + i), (pu + pv).even? ? LEAF_HI : LEAF]
          end
        end
      end
      @front[side].select! { |k, _| k >= 0 && k < @pw * @ph }
      # warm spill on the facade around the window
      (-4 * s...@fwh + 3 * s).each do |v|
        (-4 * s...@fww + 4 * s).each do |u|
          next if v >= 0 && v < @fwh && u >= 0 && u < @fww
          x = gx(side, u)
          y = @fy + v
          next if x < 0 || x >= @pw || y < 0 || y >= @street || @sky[y * @pw + x]
          du = u < 0 ? -u : (u >= @fww ? u - @fww + 1 : 0)
          dv = v < 0 ? -v : (v >= @fwh ? v - @fwh + 1 : 0)
          a = (1 - Math.hypot(du, dv) / (4.5 * s)).clamp(0.0, 1.0)**2 * 0.22
          @bg[y * @pw + x] = q(mix(@bg[y * @pw + x], ROOM_LIT, a)) if a > 0.01
        end
      end
    end
  end

  def set_bg(x, y, c)
    return if x < 0 || x >= @pw || y < 0 || y >= @ph
    @bg[y * @pw + x] = c
  end

  def draw_room(pix, side)
    lvl = (@kick * 2.2).round.clamp(0, 2)
    return if lvl.zero?
    @room[side].each { |k, pal| pix[k] = pal[lvl] }
  end

  # --- figures: backlit silhouettes; the phone's blue light catches the face ---

  def build_sprites
    @body_px = BODY_ART
    @heads = [HEAD_SHORT, HEAD_LONG]
    @glow = [] # [dx, dy, dist]
    r = 9 * @sc
    (-r..r).each { |dy| (-r..r).each { |dx| d = Math.hypot(dx, dy * 1.1); @glow << [dx, dy, d / r] if d < r } }
    @phone_uv = [(BODY_U + 10) * @sc, (BODY_V + 4) * @sc] # top of the phone, local coords
    @bubble_px = [] # [col, row, kind] unscaled, facing right
    BUBBLE_ART.each_with_index do |row, j|
      row.each_char.with_index { |ch, i| @bubble_px << [i, j, ch] unless ch == '.' }
    end
    @dots = @bubble_px.select { |_, _, ch| ch == 'd' }.map { |i, _, _| i }.sort
    @bw = BUBBLE_ART[0].size
    @bh = BUBBLE_ART.size
  end

  def draw_figure(pix, side)
    up = @look[side] > 0
    nod = @nod > 0.45 ? 1 : 0
    hu = BODY_U + (up ? 1 : 2)
    hv = BODY_V - (up ? 6 : 5) + nod
    blit_art(pix, side, @body_px, BODY_U, BODY_V)
    blit_art(pix, side, @heads[side], hu, hv)
    # glow from the screen, then the screen itself
    pu, pv = @phone_uv
    px = gx(side, pu)
    py = @fy + pv
    f = @flash[side]
    str = (up ? 0.22 : 0.42) + 0.06 * Math.sin(@tick * 0.09 + side * 2) + 0.45 * f
    reach = 0.55 + 0.45 * f
    @glow.each do |dx, dy, d|
      next if d > reach
      x = px + dx
      y = py + dy
      next if x < 0 || x >= @pw || y < @fy + @sc || y >= @fy + @fwh - 2 * @sc
      next if side.zero? ? x >= @fwx[0] + @fww - @sc : x < @fwx[1] + @sc
      a = (1 - d / reach)**2 * str
      k = y * @pw + x
      pix[k] = q(mix(pix[k], PHONE_GLOW, a)) if a > 0.03
    end
    screen = q(mix(PHONE, WHITE, f))
    (2 * @sc).times { |j| @sc.times { |i| (x = gx(side, pu + i); pix[(py + j) * @pw + x] = screen) } }
    @front[side].each { |k, c| pix[k] = c }
  end

  # draws a character-art sprite at local (u, v) in the side's feature window, scaled by @sc
  def blit_art(pix, side, art, u0, v0)
    s = @sc
    art.each_with_index do |row, j|
      row.each_char.with_index do |ch, i|
        next if ch == '.' || ch == 'p'
        c = case ch
            when 'h' then HAIR
            when 's' then SKIN
            else (i.zero? || row[i - 1] == '.') ? RIM : BODY # warm rim light on the back
            end
        s.times do |a|
          x = gx(side, (u0 + i) * s + a)
          s.times { |b| pix[(@fy + (v0 + j) * s + b) * @pw + x] = c }
        end
      end
    end
  end

  # --- typing bubbles: launch from a phone, drift toward the other window, dissolve halfway ---

  def phone_pos(side)
    pu, pv = @phone_uv
    [gx(side, pu).to_f, (@fy + pv).to_f]
  end

  def launch(side)
    @bubbles.shift if @bubbles.size > 3
    thr = Array.new(@bubble_px.size) { rand }
    b = Bubble.new(side, 0, 0.0, 0.0, 0.0, 0.0, thr)
    place_bubble(b)
    @bubbles << b
  end

  def place_bubble(b)
    dir = b.side.zero? ? 1 : -1
    sx, sy = phone_pos(b.side)
    tx, ty = phone_pos(1 - b.side)
    sx += dir * 2 * @sc
    sy -= 2 * @sc
    s = (b.age / FLIGHT).clamp(0.0, 1.0)
    b.t = 0.66 * (1 - (1 - s)**2)
    arc = @ph * 0.08
    b.x = sx + (tx - sx) * b.t
    b.y = sy + (ty - sy) * b.t - arc * Math.sin(Math::PI * b.t) + Math.sin(b.age * 0.25) * 0.6
  end

  def update_bubbles
    @bubbles.each do |b|
      b.age += 1
      place_bubble(b)
      prev = b.dis
      b.dis = ((b.t - 0.34) / 0.24).clamp(0.0, 1.0)
      next if b.dis <= prev
      edge = BUBBLE[b.side][1]
      fill = BUBBLE[b.side][0]
      ox, oy = bubble_origin(b)
      @bubble_px.each_with_index do |(i, j, ch), n|
        next unless b.thr[n] > prev && b.thr[n] <= b.dis && rand < 0.55
        x = ox + bx(b, i) * @sc
        y = oy + j * @sc
        dir = b.side.zero? ? 1 : -1
        @sparks << Spark.new(x, y, dir * rand(0.1..0.6), rand(-0.6..0.05), rand(0.8..1.0),
                             rand < 0.3 ? WHITE : (ch == 'o' ? edge : fill))
      end
    end
    @bubbles.reject! { |b| b.dis >= 1.0 }
  end

  def bx(b, i) = b.side.zero? ? i : @bw - 1 - i

  # sprite origin so the tail tip sits on the bubble position
  def bubble_origin(b)
    tip = b.side.zero? ? 2 : @bw - 3
    [(b.x - tip * @sc).round, (b.y - (@bh - 1) * @sc).round]
  end

  def draw_bubble(pix, b)
    fill, edge, dot, dot_on = BUBBLE[b.side]
    ox, oy = bubble_origin(b)
    a = [b.age / 5.0, 1.0].min * (1 - b.dis * 0.5)
    active = @dots[(@tick / 6) % 3]
    @bubble_px.each_with_index do |(i, j, ch), n|
      next if b.thr[n] <= b.dis
      c = case ch
          when 'o' then edge
          when 'd' then i == active ? dot_on : dot
          else fill
          end
      x0 = ox + bx(b, i) * @sc
      y0 = oy + j * @sc
      @sc.times { |p| @sc.times { |r| plot(pix, x0 + p, y0 + r, c, a) } }
    end
  end

  def draw_spark(pix, s)
    plot(pix, s.x, s.y, s.life > 0.7 ? WHITE : s.col, s.life * 1.3)
    return if s.life < 0.55
    [[1, 0], [-1, 0], [0, 1], [0, -1]].each { |dx, dy| plot(pix, s.x + dx, s.y + dy, s.col, (s.life - 0.5) * 0.8) }
  end

  # --- neon: a vertical sign on the left block, a heart (half of it sputters) and a strip on the right ---

  def build_neon
    s = @sc
    @neon = [] # [k, on color, group] group 0 = sign, 1 = heart left, 2 = heart right, 3 = strip
    top = @fy + @fwh + 3 * s
    hgt = [14 * s, @street - 3 * s - top].min
    if hgt >= 7 * s
      x0 = @lx1 - 7 * s
      (top...top + hgt).each do |y|
        (x0...x0 + 5 * s).each do |x|
          edge = y < top + s || y >= top + hgt - s || x < x0 + s || x >= x0 + 4 * s
          if edge then @neon << [y * @pw + x, LILAC, 0]
          else @bg[y * @pw + x] = SIGN_BOX
          end
        end
      end
      # abstract glyphs: a ring, a wave, a dot pair
      gx0 = x0 + 2 * s
      [[0, 2], [-1, 3], [1, 3], [0, 4], [0, 6], [-1, 7], [1, 8], [-1, 10], [1, 10]].each do |du, dv|
        y = top + dv * s
        next if y >= top + hgt - s
        s.times { |i| s.times { |j| @neon << [(y + j) * @pw + gx0 + du * s + i, TEAL, 0] } }
      end
    end
    hx = @rx0 + 4 * s
    hy = @fy + @fwh + 3 * s
    if hy + 8 * s < @street - 8 * s
      HEART_ART.each_with_index do |row, j|
        row.each_char.with_index do |ch, i|
          next if ch == '.'
          s.times { |a| s.times { |b| @neon << [(hy + j * s + b) * @pw + hx + i * s + a, PINK, i > 4 ? 2 : 1] } }
        end
      end
    end
    @strip&.each { |k| @neon << [k, TEAL, 3] }
    # halo colors baked into the background, tubes too (so the road reflects them)
    on = {}
    @neon.each { |k, c, _| on[k] = c }
    @halo = [] # [k, glow color, group]
    r = 3 * s
    seen = {}
    @neon.each do |k, c, g|
      y0 = k / @pw
      x0 = k % @pw
      (-r..r).each do |dy|
        (-r..r).each do |dx|
          x = x0 + dx
          y = y0 + dy
          next if x < 0 || x >= @pw || y < 0 || y >= @street
          kk = y * @pw + x
          next if on[kk] || seen[kk]
          d = Math.hypot(dx, dy)
          next if d > r
          seen[kk] = true
          a = (1 - d / (r + 1))**2 * 0.45
          @halo << [kk, q(mix(@bg[kk], c, a)), @bg[kk], g]
        end
      end
    end
    @halo.each { |kk, c, _, _| @bg[kk] = c }
    @neon.map! { |k, c, g| [k, c, q(mix(c, WHITE, 0.45)), q(mix(NEON_OFF, c, 0.2)), g] }
    @neon.each { |k, c, _, _, _| @bg[k] = c }
  end

  def draw_neon(pix)
    off = [@sign_off > 0, false, @heart_off > 0, false]
    hot = @kick > 0.5
    return unless off.any? || hot
    @halo.each { |k, _, raw, g| pix[k] = raw if off[g] }
    @neon.each do |k, c, bright, dark, g|
      pix[k] = if off[g] then dark
               elsif hot && g >= 1 then bright
               else c
               end
    end
  end

  # --- street: sidewalk, curb, streetlamp with a cone of light ---

  def build_street
    (@street...@road).each do |y|
      @pw.times do |x|
        c = if y == @street then CURB
            elsif y == @road - 1 then q(mix(CURB, WALK_LINE, 0.5))
            elsif ((x + (y - @street) * 2) % (8 * @sc)).zero? then WALK_LINE
            else WALK
            end
        @bg[y * @pw + x] = c
      end
    end
    (@road...@ph).each { |y| @pw.times { |x| @bg[y * @pw + x] = ROAD_TOP } }
  end

  def build_lamp
    s = @sc
    lx = (@pw * 0.58).round
    ly = (@ph * 0.5).round
    hx = lx - 5 * s # lamp head hangs from an arm reaching left
    (ly...@street + 1).each do |y|
      s.times { |i| set_bg(lx + i, y, i.zero? && s > 1 ? POLE_HI : POLE) }
      set_bg(lx + s, y, POLE_HI) if s == 1 && (y % 3).zero?
    end
    (hx..lx).each { |x| set_bg(x, ly, POLE); set_bg(x, ly - 1, POLE_HI) if s > 1 }
    hy = ly + 1
    (hx - 2 * s..hx + 2 * s).each { |x| set_bg(x, hy, POLE) }
    (hx - s..hx + s).each { |x| s.times { |j| set_bg(x, hy + 1 + j, LAMP) } }
    hy += 1 + s
    # cone and pool of light; drops inside glow warm
    bottom = @road + 2
    (hy...bottom).each do |y|
      t = (y - hy).to_f / (bottom - hy)
      hw = 1.5 * s + (y - hy) * 0.5
      ((hx - hw).floor..(hx + hw).ceil).each do |x|
        next if x < 0 || x >= @pw
        e = 1 - (x + 0.5 - hx).abs / hw
        next if e <= 0
        a = e**1.2 * (0.32 - 0.16 * t)
        a += 0.18 * e if y >= @street && y < @road # bright pool on the sidewalk
        k = y * @pw + x
        @lamp_mask[k] = true
        @bg[k] = q(mix(@bg[k], LAMP_LIGHT, a)) if y < @road
      end
    end
    r = 5 * s
    (-r..r).each do |dy|
      (-r..r).each do |dx|
        d = Math.hypot(dx, dy)
        next if d > r || d < 1.5 * s
        x = hx + dx
        y = hy - s + dy
        next if x < 0 || x >= @pw || y < 0 || y >= @ph
        @bg[y * @pw + x] = q(mix(@bg[y * @pw + x], LAMP_LIGHT, (1 - d / r)**2 * 0.5))
      end
    end
  end

  # --- wet road: a stretched, rippling mirror of the street above it ---

  def build_reflection
    rows = @ph - @road
    lane = @road + (rows * 0.55).round
    @refl = Array.new(3) do |lvl|
      str = [0.4, 0.48, 0.56][lvl]
      Array.new(rows) do |d|
        y = @road + d
        t = d.to_f / [rows - 1, 1].max
        base = mix(ROAD_TOP, ROAD_BOT, t)
        sy = (@street - 1 - (d * 1.8).floor).clamp(1, @ph - 1)
        fade = 1 - t * 0.45
        Array.new(@pw) do |x|
          # brightest of a few source rows: lights smear into vertical streaks, like on wet asphalt
          src = (0..3).map { |i| @bg[[sy - i, 0].max * @pw + x] }.max_by { |c| c[0] * 0.3 + c[1] * 0.59 + c[2] * 0.11 }
          lum = (0.3 * src[0] + 0.59 * src[1] + 0.11 * src[2]) / 255.0
          a = ((str * 0.5 + lum**1.2 * str * 1.9) * fade).clamp(0.0, 0.85)
          c = mix(base, src, a)
          c = mix(c, LANE, 0.45) if y == lane && (x % (14 * @sc)) < 7 * @sc
          q(c)
        end
      end
    end
  end

  def draw_road(pix)
    lvl = (@kick * 2.4).round.clamp(0, 2)
    rows = @refl[lvl]
    amp = 0.5 + 2.6 * @kick
    rows.each_with_index do |row, d|
      off = (Math.sin((@road + d) * 0.9 + @tick * 0.12) * amp * (0.4 + d * 0.06)).round
      pix[(@road + d) * @pw, @pw] = off.zero? ? row : row.rotate(off)
    end
  end

  def draw_ring(pix, r)
    n = (r.r * 5).ceil + 4
    n.times do |i|
      t = i * 2 * Math::PI / n
      plot(pix, r.x + Math.cos(t) * r.r, r.y + Math.sin(t) * r.r * 0.3, SPLASH, r.life * 0.5)
    end
  end

  # --- rain ---

  def build_rain
    @drops = Array.new([@pw * @ph / 75, 30].max) { new_drop(rand(-@ph..@ph).to_f) }
  end

  def new_drop(y)
    Drop.new(rand(-@ph * 0.2..@pw).to_f, y, rand(2.6..3.6) * (@ph / 90.0), rand(3..4) * @sc, rand(@street..@ph - 1), 0.0)
  end

  def update_rain
    @drops.each do |d|
      d.y += d.vy
      d.x += d.vy * 0.2
      d.glint *= 0.82
      next if d.y < d.floor
      @rings << Ring.new(d.x, d.floor.to_f, 0.3, 0.8) if d.floor >= @road && rand < 0.1 && @rings.size < 40
      nd = new_drop(-rand(0.0..10.0))
      d.x, d.y, d.vy, d.floor = nd.x, nd.y, nd.vy, nd.floor
    end
  end

  def draw_rain(pix)
    @drops.each do |d|
      a = 0.16 + d.glint * 0.5
      d.len.times do |i|
        x = (d.x - i * 0.2).to_i
        y = (d.y - i).to_i
        next if x < 0 || y < 0 || x >= @pw || y >= @ph
        k = y * @pw + x
        lit = @lamp_mask[k]
        aa = (lit ? a + 0.35 : a) * (1 - i.to_f / d.len * 0.6)
        pix[k] = q(mix(pix[k], d.glint > 0.5 && i.zero? ? WHITE : (lit ? RAIN_LIT : RAIN), aa > 1 ? 1.0 : aa))
      end
    end
  end

  # --- clouds drifting across the sky (behind the buildings) ---

  def build_clouds
    rng = Random.new(17)
    @clouds = Array.new(4) do |n|
      cw = (rng.rand(0.18..0.32) * @pw).round
      ch = [(cw * 0.14).round, 3].max
      px = []
      blobs = Array.new(4) { [rng.rand(0.15..0.85) * cw, rng.rand(0.3..0.7) * ch, rng.rand(0.25..0.45) * cw] }
      (0...ch).each do |y|
        (0...cw).each do |x|
          v = blobs.map { |bx, by, r| 1 - Math.hypot((x - bx) / r, (y - by) / (ch * 0.5)) }.max
          next if v <= 0
          px << [x, y, (v * 1.6).clamp(0.0, 1.0) * 0.65, y < ch * 0.35]
        end
      end
      { px: px, w: cw, x0: rng.rand * @pw, y: (@ph * (0.04 + n * 0.07)).round, v: rng.rand(0.04..0.1) }
    end
  end

  def draw_clouds(pix)
    @clouds.each do |c|
      span = @pw + c[:w]
      x0 = ((c[:x0] + @tick * c[:v]) % span - c[:w]).round
      c[:px].each do |dx, dy, a, top|
        x = x0 + dx
        y = c[:y] + dy
        next if x < 0 || x >= @pw || y >= @ph
        k = y * @pw + x
        next unless @sky[k]
        pix[k] = q(mix(pix[k], top ? CLOUD_LIT : CLOUD, top ? a * 0.7 : a))
      end
    end
  end

  # --- a car swishes past now and then, headlights and their streaks on the wet road ---

  def update_car
    if @car
      @car.x += @car.dir * @car.v
      @car = nil if @car.x < -40 * @sc || @car.x > @pw + 40 * @sc
    else
      @car_wait -= 1
      if @car_wait <= 0
        dir = rand < 0.5 ? 1 : -1
        @car = Car.new(dir > 0 ? -30.0 * @sc : @pw + 30.0 * @sc, dir, rand(1.6..2.6) * @sc, CAR_COLORS.sample)
        @car_wait = rand(150..360)
      end
    end
  end

  def draw_car(pix)
    s = @sc
    cw = CAR_ART[0].size
    gy = @road + ((@ph - @road) * 0.45).round # wheels touch this row
    top = gy - (CAR_ART.size - 1) * s
    dir = @car.dir
    x0 = @car.x.round
    body = @car.col
    hi = q(mix(body, WHITE, 0.25))
    lights = []
    CAR_ART.each_with_index do |row, j|
      row.each_char.with_index do |ch, i|
        next if ch == '.'
        c = case ch
            when 'c' then j.zero? || j == 2 ? hi : body
            when 'G' then CAR_GLASS
            when 'w' then TIRE
            when 't' then TAILLIGHT
            else HEADLIGHT
            end
        u = dir > 0 ? i : cw - 1 - i
        s.times do |a|
          s.times do |b|
            x = x0 + u * s + a
            y = top + j * s + b
            next if x < 0 || x >= @pw || y < 0 || y >= @ph
            pix[y * @pw + x] = c
          end
        end
        lights << [x0 + u * s, top + j * s, c] if ch == 't' || ch == 'h'
      end
    end
    lights.each do |lx, ly, c|
      # streak in the wet road below the light
      (gy + 1...@ph).each do |y|
        a = 0.6 * (1 - (y - gy).to_f / (@ph - gy))
        (s + 1).times { |i| plot(pix, lx + i + Math.sin(y * 1.3 + @tick * 0.3).round, y, c, a) }
      end
      next unless c.equal?(HEADLIGHT)
      # beam ahead
      (1..18 * s).each do |dx|
        t = dx / (18.0 * s)
        hw = (0.5 + t * 2.5 * s).ceil
        (-hw..hw).each { |dy| plot(pix, lx + dir * dx, ly + dy + (t * 2 * s).round, HEADLIGHT, (1 - t) * 0.45 * (1 - dy.abs.to_f / (hw + 1))) }
      end
    end
  end

  # --- helpers ---

  def plot(pix, x, y, col, a)
    xi = x.to_i
    yi = y.to_i
    return if x < 0 || y < 0 || xi >= @pw || yi >= @ph || a <= 0.02
    k = yi * @pw + xi
    pix[k] = q(mix(pix[k], col, a > 1 ? 1.0 : a))
  end

  # quantize so the static layers reuse a small set of color arrays (keeps VJ.pixels' per-frame cache small)
  def q(c)
    key = ((c[0].to_i >> 2) << 16) | ((c[1].to_i >> 2) << 8) | (c[2].to_i >> 2)
    @qcache[key] ||= [c[0].to_i & ~3, c[1].to_i & ~3, c[2].to_i & ~3].freeze
  end

  def mix(a, b, k) = [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k]
end
