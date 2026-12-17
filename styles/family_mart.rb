# Taiwanese convenience store at night, kawaii pixel art: a corner store on the ground floor of an apartment
# block (iron window grills, AC units, rooftop water tanks), green / white / blue stripes on the fascia,
# glowing glass front: drink fridges, a shelf of snacks, a counter with a cashier and a steaming oden pot,
# an automatic sliding door. Neighbouring shops have their roller shutters down; scooters ride past.
# /kick  = snacks on the shelf hop (alternating halves), ceiling lights and the sidewalk glow pulse,
#          the cashier and the cat bob
# /snare = a shine sweeps across the glass, the fascia stripes flash
# /hat   = little sparkles pop around the fascia
# /chime = the automatic door slides open, music notes float out, a customer walks out with a bag
# idle   = scooters pass, the cat's tail swishes, stars twinkle, oden steam rises;
#          without /chime events a customer comes out every 16 kicks
# Made for songs/the_new_and_the_past_family (the :fm_chime loop sends /chime).
class FamilyMartStyle < VJ::Style
  FONT = {
    'O' => %w[010 101 101 101 010], 'P' => %w[110 101 110 100 100], 'E' => %w[111 100 110 100 111],
    'N' => %w[110 101 101 101 101], '2' => %w[111 001 111 100 111], '4' => %w[101 101 111 001 001],
    'H' => %w[101 101 111 101 101], ' ' => %w[000 000 000 000 000]
  }.freeze
  NOTE = %w[0110 0101 0100 1100 1100].freeze # eighth note sprite

  SKY_TOP   = [0x0c, 0x0e, 0x2e].freeze
  SKY_BOT   = [0x30, 0x2a, 0x5e].freeze
  STAR      = [0xff, 0xf2, 0xc8].freeze
  BLDG      = [0x4a, 0x42, 0x4e].freeze
  BLDG_LINE = [0x3c, 0x35, 0x40].freeze
  ROOF      = [0x24, 0x20, 0x2c].freeze
  TANK      = [0x6a, 0x70, 0x7e].freeze
  WIN_OFF   = [0x1c, 0x1e, 0x2c].freeze
  WIN_WARM  = [0xff, 0xd6, 0x8a].freeze
  WIN_COOL  = [0xb8, 0xe0, 0xff].freeze
  GRILL     = [0x2a, 0x26, 0x2e].freeze
  AC        = [0xc4, 0xc2, 0xb8].freeze
  AC_DARK   = [0x7a, 0x78, 0x72].freeze
  SHUTTER   = [0x7c, 0x80, 0x88].freeze
  SHUTTER_D = [0x5c, 0x60, 0x68].freeze
  GREEN     = [0x00, 0xa6, 0x5a].freeze
  BLUE      = [0x00, 0x6c, 0xc0].freeze
  GREEN_HI  = [0x7a, 0xff, 0xb4].freeze
  BLUE_HI   = [0x7a, 0xc8, 0xff].freeze
  WHITE     = [0xff, 0xff, 0xff].freeze
  FRAME     = [0x58, 0x5e, 0x66].freeze
  CEIL      = [0xd6, 0xec, 0xe0].freeze
  LIGHT     = [0xf4, 0xff, 0xf6].freeze
  WALL      = [0xea, 0xf6, 0xee].freeze
  FLOOR     = [0xe4, 0xdc, 0xcc].freeze
  FRIDGE    = [0x9a, 0xa6, 0xb0].freeze
  COLD      = [0xd8, 0xf0, 0xff].freeze
  SHELF     = [0xb8, 0xbe, 0xc4].freeze
  COUNTER   = [0xf6, 0xf4, 0xee].freeze
  REGISTER  = [0x34, 0x38, 0x40].freeze
  SCREEN    = [0x8a, 0xf0, 0xc8].freeze
  POT       = [0x8a, 0x6a, 0x4a].freeze
  STEAM     = [0xff, 0xff, 0xff].freeze
  SKIN      = [0xf2, 0xc6, 0xa0].freeze
  HAIR      = [0x2a, 0x20, 0x1c].freeze
  SHINE     = [0xff, 0xff, 0xff].freeze
  MAT       = [0x2e, 0x6a, 0x4a].freeze
  TILE      = [0x6a, 0x64, 0x70].freeze
  TILE_LINE = [0x58, 0x52, 0x5e].freeze
  SPILL     = [0xf6, 0xf0, 0xd0].freeze
  CURB      = [0xa4, 0xa2, 0xa8].freeze
  ROAD      = [0x1e, 0x1c, 0x24].freeze
  LANE      = [0xd8, 0xd0, 0x9c].freeze
  TIRE      = [0x14, 0x12, 0x16].freeze
  BEAM      = [0x6a, 0x64, 0x40].freeze
  HEADLIGHT = [0xff, 0xf6, 0xc0].freeze
  BAG       = [0xfa, 0xfa, 0xf4].freeze
  CAT       = [0xf2, 0xa2, 0x4a].freeze
  CAT_DARK  = [0xc0, 0x6a, 0x28].freeze
  CAT_EYE   = [0x1a, 0x1a, 0x1a].freeze
  PINK      = [0xff, 0x8a, 0xb8].freeze
  PASTELS   = [[0xff, 0x8a, 0xb8], [0x8a, 0xf0, 0xc8], [0xff, 0xe0, 0x6a], [0x8a, 0xc8, 0xff],
               [0xc8, 0xa0, 0xff]].map(&:freeze).freeze
  GOODS     = [[0xff, 0x5a, 0x5a], [0xff, 0xc8, 0x3a], [0x4a, 0xc8, 0x6a], [0x4a, 0x9a, 0xff],
               [0xff, 0x8a, 0xc8], [0xff, 0xff, 0xff], [0xa8, 0x6a, 0xff], [0xff, 0x8a, 0x3a]].map(&:freeze).freeze
  SHIRTS    = [[0xff, 0x9a, 0xb0], [0x7a, 0xb8, 0xff], [0xff, 0xd8, 0x6a], [0x9a, 0xe0, 0xa8],
               [0xf0, 0xf0, 0xf0], [0x3a, 0x3a, 0x4a]].map(&:freeze).freeze
  SCOOTERS  = [[0xff, 0xff, 0xff], [0xff, 0x8a, 0xa8], [0x8a, 0xd8, 0xff], [0xff, 0xd0, 0x5a],
               [0x9a, 0xe8, 0xb0]].map(&:freeze).freeze

  AUTO_KICKS = 16

  Customer = Struct.new(:x, :dir, :shirt, :step)
  Scooter = Struct.new(:x, :dir, :color, :speed, :helmet)
  Note = Struct.new(:x, :y, :vx, :color, :life, :phase)
  Sparkle = Struct.new(:x, :y, :life, :color)

  def initialize(*)
    @tick = 0
    @kick = 0.0
    @kicks = 0
    @flash = 0.0
    @shine = nil
    @door_t = 0
    @open = 0.0
    @got_chime = false
    @customers = []
    @scooters = []
    @notes = []
    @sparkles = []
    @steam = []
    @next_scooter = 40
    super
  end

  def setup
    @pw, @ph = VJ.pixel_grid(w, h)
    @u = [(@ph / 60.0).floor, 1].max
    @sky_h = [(@ph * 0.07).round, 2].max
    @ground = (@ph * 0.74).round
    @curb = [(@ph * 0.86).round, @ground + 3].max
    @x0 = (@pw * 0.16).round
    @x1 = (@pw * 0.84).round
    @st = (@ph * 0.30).round
    @fh = [(@ph * 0.11).round, 6].max
    @gy0 = @st + @fh
    @gy1 = @ground - 1
    @gh = @gy1 - @gy0
    @dw = [(@pw * 0.13).round, 10].max
    @dw += 1 if @dw.odd?
    @dx0 = (@pw / 2 - @dw / 2)
    @dx1 = @dx0 + @dw - 1
    @feet = @ground + ((@curb - @ground) * 0.6).round
    @lane = [@curb + 5, @ph - 3].min  # far lane (riding left), wheels touch this row + 1
    @lane2 = @ph - 3                   # near lane (riding right)
    build_static
    @stars = Array.new([@pw / 12, 3].max) { [rand(@pw), rand(@sky_h), rand(0.0..6.28)] }
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'
      @kick = [@kick + 0.7 * vel, 1.2].min
      @kicks += 1
      chime if !@got_chime && (@kicks % AUTO_KICKS).zero?
    when '/snare'
      @flash = 1.0
      @shine = @x0.to_f - @gh
    when '/hat'
      (1 + 2 * vel).to_i.times do
        @sparkles << Sparkle.new(rand(@x0 - 4..@x1 + 4), rand(@st - 6..@st + @fh + 2), 1.0, PASTELS.sample)
      end
    when '/chime'
      @got_chime = true
      chime
    end
  end

  def update
    @tick += 1
    @kick *= 0.86
    @flash *= 0.88
    @shine += 6 if @shine
    @shine = nil if @shine && @shine > @x1 + 2
    @door_t -= 1
    @open = @door_t > 0 ? [@open + 0.15, 1.0].min : [@open - 0.08, 0.0].max
    @customers.each do |c|
      c.x += c.dir * 0.7
      c.step += 1
    end
    @customers.reject! { |c| c.x < -10 || c.x > @pw + 10 }
    @notes.each do |n|
      n.y -= 0.5
      n.x += n.vx + Math.sin(@tick * 0.15 + n.phase) * 0.3
      n.life *= 0.975
    end
    @notes.reject! { |n| n.life < 0.15 || n.y < -6 }
    @sparkles.each { |s| s.life *= 0.85 }
    @sparkles.reject! { |s| s.life < 0.1 }
    @steam << [@pot_x + rand(0..2), @pot_y - 1.0, 1.0] if (@tick % 9).zero? && @pot_x
    @steam.each { |s| s[1] -= 0.25; s[0] += Math.sin(@tick * 0.1 + s[1]) * 0.15; s[2] *= 0.95 }
    @steam.reject! { |s| s[2] < 0.3 || s[1] < @gy0 + 2 }
    @next_scooter -= 1
    if @next_scooter <= 0
      dir = [-1, 1].sample
      @scooters << Scooter.new(dir == 1 ? -16.0 : @pw + 16.0, dir, SCOOTERS.sample, rand(1.6..3.2), PASTELS.sample)
      @next_scooter = rand(60..200)
    end
    @scooters.each { |s| s.x += s.dir * s.speed }
    @scooters.reject! { |s| s.x < -20 || s.x > @pw + 20 }
  end

  def render
    pix = @static.dup
    @pix = pix
    draw_stars
    draw_glow
    draw_goods
    draw_cashier
    draw_steam
    draw_door
    draw_shine if @shine
    draw_fascia if @flash > 0.2
    @customers.each { |c| draw_customer(c) }
    draw_cat
    @scooters.each { |s| draw_scooter(s) }
    @notes.each { |n| draw_note(n) }
    @sparkles.each { |s| draw_sparkle(s) }
    VJ.pixels(pix, @pw, @ph)
  end

  private

  def chime
    @door_t = 40
    6.times do
      @notes << Note.new(@pw / 2.0 + rand(-@dw / 2..@dw / 2), (@gy0 + @gh * 0.5) + rand(-3..3), rand(-0.6..0.6),
                         PASTELS.sample, 1.0, rand(0.0..6.28))
    end
    @customers << Customer.new(@pw / 2.0, [-1, 1].sample, SHIRTS.sample, 0)
  end

  # ---- static layer -------------------------------------------------------

  def build_static
    pw = @pw
    @static = Array.new(pw * @ph, ROAD)
    @pix = @static
    rng = Random.new(11)
    # sky, then the apartment block
    @ph.times do |y|
      c = y < @sky_h ? mix(SKY_TOP, SKY_BOT, y.to_f / @sky_h) : (y < @ground ? BLDG : ROAD)
      pw.times { |x| @static[y * pw + x] = c }
    end
    pw.times { |x| put(x, @sky_h, ROOF) }
    [[pw * 0.22, 1], [pw * 0.7, 0]].each do |tx, legs|
      tw = [(pw * 0.06).round, 5].max
      th = [(@sky_h * 0.8).round, 3].max
      rect(tx.round, @sky_h - th, tw, th, TANK)
      put(tx.round + 1, @sky_h - th - 1, TANK) if legs == 1
    end
    floor_h = [(@ph * 0.1).round, 7].max
    (@sky_h + 1...@st - 1).step(floor_h) do |fy|
      pw.times { |x| put(x, fy, BLDG_LINE) }
      wy = fy + (floor_h * 0.25).round
      wh = [(floor_h * 0.5).round, 2].max
      next if wy + wh >= @st - 1
      x = 3
      while x + 8 < pw
        ww = [(pw * 0.05).round, 5].max
        lit = rng.rand < 0.45
        col = lit ? (rng.rand < 0.7 ? WIN_WARM : WIN_COOL) : WIN_OFF
        rect(x, wy, ww, wh, col)
        (0...ww).step(2) { |k| (wy...wy + wh).each { |yy| put(x + k, yy, GRILL) } } if rng.rand < 0.6
        rect(x + ww + 1, wy + wh - 2, 3, 2, AC) if rng.rand < 0.4
        put(x + ww + 2, wy + wh - 1, AC_DARK)
        x += ww + 6 + rng.rand(0..3)
      end
    end
    # neighbouring shops with roller shutters down
    [[0, @x0 - 2], [@x1 + 2, pw - 1]].each do |a, b|
      (@gy0 + 2...@ground).each do |y|
        (a..b).each { |x| put(x, y, (y - @gy0).odd? ? SHUTTER : SHUTTER_D) }
      end
    end
    build_store
    build_ground
  end

  def build_store
    x0 = @x0
    x1 = @x1
    rect(x0 - 1, @st - 1, x1 - x0 + 3, @ground - @st + 1, FRAME)
    draw_fascia
    # interior
    (@gy0...@gy1).each { |y| (x0..x1).each { |x| put(x, y, WALL) } }
    (x0..x1).each { |x| put(x, @gy0, CEIL) }
    @lights = []
    (x0 + 2..x1 - 2).each { |x| @lights << x if (x - x0) % 12 < 8 }
    fl = [@gy1 - (@gh * 0.14).round, @gy0 + 4].max
    (fl...@gy1).each { |y| (x0..x1).each { |x| put(x, y, FLOOR) } }
    # fridges on the left back wall
    fy0 = @gy0 + 3
    fy1 = @gy0 + 3 + (@gh * 0.5).round
    fx1 = @dx0 - 3
    (x0 + 2..fx1).each do |x|
      door = (x - x0 - 2) % 8
      (fy0..fy1).each do |y|
        c = door.zero? || y == fy0 || y == fy1 ? FRIDGE : COLD
        put(x, y, c)
      end
    end
    shelves = 3
    shelves.times do |i|
      sy = fy0 + 2 + i * ((fy1 - fy0 - 2) / shelves)
      (x0 + 3..fx1 - 1).each do |x|
        next if ((x - x0 - 2) % 8).zero?
        put(x, sy + 3, FRIDGE)
        put(x, sy + 1, GOODS[(x * 7 + i * 3) % GOODS.size]) if x.odd?
        put(x, sy + 2, GOODS[(x * 7 + i * 3) % GOODS.size]) if x.odd?
      end
    end
    # snack shelf in front of the fridges (goods drawn per frame so they can hop)
    @shelf_top = @gy1 - (@gh * 0.36).round
    sx0 = x0 + 4
    sx1 = @dx0 - 5
    @goods = []
    rng = Random.new(5)
    [@shelf_top, @shelf_top + ((fl - @shelf_top) / 2.0).round].uniq.each_with_index do |sy, row|
      (sx0..sx1).each { |x| put(x, sy + 3, SHELF) }
      x = sx0
      while x + 2 <= sx1
        gw = rng.rand(1..2)
        @goods << [x, sy, gw, rng.rand(2..3), GOODS[rng.rand(GOODS.size)], (x / 6 + row) % 2]
        x += gw + 1
      end
    end
    (@shelf_top + 3...fl).each { |y| put(sx0, y, SHELF); put(sx1, y, SHELF) }
    # counter on the right with a cigarette rack behind it
    cx0 = @dx1 + 5
    cx1 = x1 - 2
    @counter_top = @gy1 - (@gh * 0.34).round
    ry0 = @gy0 + 3
    ry1 = @gy0 + 3 + (@gh * 0.28).round
    (ry0..ry1).each do |y|
      r = (y - ry0) % 4
      (cx0 + 2..cx1 - 2).each do |x|
        c = r == 3 || (x - cx0) % 3 == 2 ? SHELF : GOODS[((x - cx0) / 3 + (y - ry0) / 4 * 3) % GOODS.size]
        put(x, y, c)
      end
    end
    (@counter_top...@gy1).each do |y|
      r = y - @counter_top
      c = r == 2 ? GREEN : (r == 3 ? BLUE : COUNTER)
      (cx0..cx1).each { |x| put(x, y, c) }
    end
    rect(cx0 + 2, @counter_top - 3, 4, 3, REGISTER)
    rect(cx0 + 3, @counter_top - 3, 2, 1, SCREEN)
    @pot_x = cx1 - 6
    @pot_y = @counter_top - 2
    rect(@pot_x, @pot_y, 5, 2, POT)
    @cashier_x = cx0 + ((cx1 - cx0) * 0.28).round + 3
    # mullions and the door frame
    [x0 + (@dx0 - x0) / 2, @dx1 + (x1 - @dx1) / 2].each { |mx| (@gy0...@gy1).each { |y| put(mx, y, FRAME) } }
    (@gy0...@gy1).each { |y| put(@dx0 - 1, y, FRAME); put(@dx1 + 1, y, FRAME) }
    (x0 - 1..x1 + 1).each { |x| put(x, @gy1, FRAME) }
    (@dx0..@dx1).each { |x| put(x, @gy1, MAT) }
  end

  def build_ground
    @spill = []
    (@ground...@curb).each do |y|
      (0...@pw).each do |x|
        base = (x % 6).zero? || ((y - @ground) % 3).zero? ? TILE_LINE : TILE
        d = [(@x0 - x), (x - @x1), 0].max
        k = (1.0 - (y - @ground).to_f / (@curb - @ground)) * 0.55 * Math.exp(-d / 8.0)
        put(x, y, mix(base, SPILL, k))
        @spill << [y * @pw + x, mix(base, SPILL, [k * 1.6, 0.9].min)] if k > 0.05
      end
    end
    (0...@pw).each { |x| put(x, @curb, CURB); put(x, @curb + 1, mix(CURB, ROAD, 0.5)) }
    ((@curb + 2 + @ph) / 2).then do |ly|
      (0...@pw).each { |x| put(x, ly, LANE) if x % 14 < 7 }
    end
  end

  # ---- dynamic layers -----------------------------------------------------

  def draw_fascia
    hot = @flash > 0.2
    g = hot ? mix(GREEN, GREEN_HI, @flash) : GREEN
    b = hot ? mix(BLUE, BLUE_HI, @flash) : BLUE
    gh = [(@fh * 0.22).round, 1].max
    bh = gh
    @fh.times do |r|
      c = r < gh ? g : (r >= @fh - bh ? b : WHITE)
      (@x0..@x1).each { |x| put(x, @st + r, c) }
    end
    tw = 8 * 4 - 1
    ty = @st + gh + ((@fh - gh - bh - 5) / 2.0).round
    text('OPEN 24H', @x1 - tw - 3, ty, g) if @fh - gh - bh >= 5
    # a little round badge with a heart on the left
    cy = @st + @fh / 2
    cx = @x0 + @fh / 2 + 1
    r = @fh / 2.0 - 0.5
    disc(cx, cy, r, WHITE)
    disc(cx, cy, r - 1, g)
    heart(cx, cy, WHITE)
  end

  def draw_stars
    @stars.each do |x, y, ph|
      b = 0.5 + 0.5 * Math.sin(@tick * 0.08 + ph)
      put(x, y, STAR) if b > 0.6
    end
  end

  def draw_glow
    k = [@kick, 1.0].min
    c = k > 0.4 ? WHITE : LIGHT
    @lights.each { |x| put(x, @gy0 + 1, c) }
    @spill.each { |i, col| @pix[i] = col } if k > 0.45
  end

  def draw_goods
    hop = @kick > 0.45 ? @u : 0
    side = @kicks % 2
    @goods.each do |x, y, gw, gh, col, group|
      dy = group == side ? hop : 0
      gw.times { |i| gh.times { |j| put(x + i, y + 3 - gh + j - dy, col) } }
    end
  end

  def draw_cashier
    bob = @kick > 0.5 ? 1 : 0
    ct = @counter_top
    x = @cashier_x
    (ct - 3...ct).each { |y| (x - 3..x + 3).each { |xx| put(xx, y, (y == ct - 3 ? GREEN : BLUE)) } }
    hy = ct - 6 - bob
    disc(x, hy, 2.2, SKIN)
    (x - 2..x + 2).each { |xx| put(xx, hy - 2, HAIR) }
    put(x - 3, hy - 1, HAIR)
    put(x + 3, hy - 1, HAIR)
    put(x - 1, hy, HAIR)
    put(x + 1, hy, HAIR)
    put(x - 2, hy + 1, PINK)
    put(x + 2, hy + 1, PINK)
  end

  def draw_steam
    @steam.each { |sx, sy, life| put(sx.round, sy.round, life > 0.6 ? STEAM : CEIL) }
  end

  # two leaves slide apart from the middle
  def draw_door
    half = @dw / 2
    shift = (@open * (half - 1)).round
    mid = @dx0 + half
    [[@dx0, mid - shift - 1], [mid + shift, @dx1]].each do |a, b|
      next if b < a
      (@gy0...@gy1).each { |y| put(a, y, FRAME); put(b, y, FRAME) }
      (a..b).each { |x| put(x, @gy0 + 1, FRAME); put(x, @gy1 - 1, FRAME) }
    end
    return if shift.positive?
    (@gy0 + 2...@gy0 + 2 + [@gh / 5, 2].max).each { |y| (@dx0 + 1...@dx1).each { |x| put(x, y, GREEN) if (x + y).even? } }
  end

  def draw_shine
    (@gy0 + 1...@gy1).each do |y|
      d = (@gy1 - y)
      [0, 1, 3].each { |o| x = (@shine + d + o).round; put(x, y, SHINE) if x >= @x0 && x <= @x1 }
    end
  end

  def draw_customer(c)
    x = c.x.round
    fy = @feet
    hgt = 9 * @u
    swing = (c.step / 6).even? ? 1 : -1
    put(x - swing, fy, HAIR)
    put(x + swing, fy, HAIR)
    put(x - swing, fy - 1, HAIR)
    put(x + swing, fy - 1, HAIR)
    (fy - 5 * @u...fy - 1).each { |y| (x - 1..x + 1).each { |xx| put(xx, y, c.shirt) } }
    hy = fy - hgt + 2
    disc(x, hy, 1.6 * @u, SKIN)
    (x - 1..x + 1).each { |xx| put(xx, hy - 2, HAIR) }
    put(x - c.dir, hy - 1, HAIR)
    bx = x + c.dir * 2
    rect(bx, fy - 4, 2, 2, BAG)
    put(bx, fy - 5, BAG)
  end

  def draw_cat
    x = @x1 - 6
    y = @feet
    bob = @kick > 0.5 ? 1 : 0
    rect(x - 2, y - 3, 5, 3, CAT)
    put(x - 2, y - 2, CAT_DARK)
    put(x + 2, y - 2, CAT_DARK)
    hy = y - 5 - bob
    rect(x - 2, hy, 5, 3, CAT)
    put(x - 2, hy - 1, CAT)
    put(x + 2, hy - 1, CAT)
    put(x - 1, hy + 1, CAT_EYE)
    put(x + 1, hy + 1, CAT_EYE)
    put(x, hy + 2, PINK)
    tail = Math.sin(@tick * 0.12) > 0 ? 1 : 0
    put(x + 3, y - 1, CAT_DARK)
    put(x + 4, y - 2 - tail, CAT_DARK)
    put(x + 4 + tail, y - 3 - tail, CAT)
  end

  # side view facing right, mirrored when riding left; dx offsets are flipped by dir
  def draw_scooter(s)
    x = s.x.round
    y = s.dir == 1 ? @lane2 : @lane
    d = s.dir
    pt = ->(dx, dy, c) { put(x + dx * d, y + dy, c) }
    (6..16).each { |k| pt.(k, -6 + (k > 11 ? 1 : 0), BEAM) }
    disc(x - 4 * d, y - 1, 1.6, TIRE)
    disc(x + 4 * d, y - 1, 1.6, TIRE)
    (-6..4).each { |k| pt.(k, -3, s.color) }
    (-6..-2).each { |k| pt.(k, -4, s.color) }
    (-6..-2).each { |k| pt.(k, -5, ROOF) }
    (-4..-1).each { |k| pt.(3, k - 3, s.color) }
    (2..4).each { |k| pt.(k, -8, ROOF) }
    pt.(5, -6, HEADLIGHT)
    pt.(4, -6, HEADLIGHT)
    shirt = SHIRTS[(s.speed * 10).to_i % SHIRTS.size]
    (-10..-6).each { |k| pt.(-4, k, shirt); pt.(-3, k, shirt) }
    (-2..1).each { |k| pt.(k, -9, shirt) }
    pt.(2, -9, SKIN)
    (-2..0).each { |k| pt.(k, -5, HAIR) }
    pt.(1, -4, HAIR)
    disc(x - 3 * d, y - 12, 1.8, s.helmet)
    pt.(-2, -12, SKIN)
  end

  def draw_note(n)
    return if n.life < 0.3 && (@tick / 2).odd?
    NOTE.each_with_index do |row, j|
      row.each_char.with_index { |b, i| put(n.x.round + i, n.y.round + j, n.color) if b == '1' }
    end
  end

  def draw_sparkle(s)
    put(s.x, s.y, WHITE)
    r = s.life > 0.5 ? 2 : 1
    (1..r).each { |k| put(s.x + k, s.y, s.color); put(s.x - k, s.y, s.color); put(s.x, s.y + k, s.color); put(s.x, s.y - k, s.color) }
  end

  # ---- primitives ---------------------------------------------------------

  def heart(cx, cy, c)
    [[-1, -1], [1, -1], [-2, 0], [-1, 0], [0, 0], [1, 0], [2, 0], [-1, 1], [0, 1], [1, 1], [0, 2]].each do |dx, dy|
      put(cx + dx, cy + dy - 1, c)
    end
  end

  def text(str, x, y, c)
    str.each_char.with_index do |ch, n|
      g = FONT[ch] or next
      5.times { |j| 3.times { |i| put(x + n * 4 + i, y + j, c) if g[j][i] == '1' } }
    end
  end

  def put(x, y, c)
    @pix[y * @pw + x] = c if x >= 0 && x < @pw && y >= 0 && y < @ph
  end

  def rect(x, y, rw, rh, c)
    rh.times { |j| rw.times { |i| put(x + i, y + j, c) } }
  end

  def disc(cx, cy, r, c)
    (-r.ceil..r.ceil).each do |dy|
      (-r.ceil..r.ceil).each { |dx| put((cx + dx).round, (cy + dy).round, c) if dx * dx + dy * dy <= r * r }
    end
  end

  def mix(a, b, k) = [0, 1, 2].map { |i| (a[i] + (b[i] - a[i]) * k).round }
end
