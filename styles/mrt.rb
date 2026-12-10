# Taipei MRT ride, side view: a silver metro train with a line-colored stripe runs through a dark tunnel,
# under an in-car style route map (line badge, station name, 12 stations, transfer mark at Taipei Main).
# Passengers sit behind the lit windows; tube lights streak past above the train; rails and sleepers below.
# /kick    = speed surge while running (tube lights streak longer and brighter), the train bumps, passengers nod
# /snare   = door lamps blink, the current station on the map rings
# /hat     = sparks fly off the wheels
# /station = pull into the next station: the train brakes, stops at a tiled platform (hanging sign with the
#            station name), opens its doors, closes them and leaves
# /line n  = 0 Tamsui-Xinyi (R, red), 1 Bannan (BL, blue); a line change is a transfer at Taipei Main
# idle     = the train cruises; without /station events it pulls into the next station every 16 kicks
# Made for songs/maze_in_tpe_main_station (it sends /station every 4 bars and /line per section).
class MrtStyle < VJ::Style
  LINES = [
    { code: 'R', color: [0xe3, 0x00, 0x2c],
      stations: ['TAMSUI', 'BEITOU', 'SHILIN', 'JIANTAN', 'YUANSHAN', 'ZHONGSHAN', 'TAIPEI MAIN',
                 'NTU HOSPITAL', 'DAAN PARK', 'DAAN', 'XINYI ANHE', 'TAIPEI 101'] },
    { code: 'BL', color: [0x00, 0x70, 0xbd],
      stations: ['DINGPU', 'TUCHENG', 'FUZHONG', 'BANQIAO', 'LONGSHAN TEMPLE', 'XIMEN', 'TAIPEI MAIN',
                 'SHANDAO TEMPLE', 'ZHONGXIAO FUXING', 'CITY HALL', 'KUNYANG', 'NANGANG'] }
  ].freeze
  HUB = 6 # Taipei Main, on both lines

  # 3x5 pixel font, 5 rows of 3 bits each
  FONT = {
    'A' => %w[010 101 111 101 101], 'B' => %w[110 101 110 101 110], 'C' => %w[011 100 100 100 011],
    'D' => %w[110 101 101 101 110], 'E' => %w[111 100 110 100 111], 'F' => %w[111 100 110 100 100],
    'G' => %w[011 100 101 101 011], 'H' => %w[101 101 111 101 101], 'I' => %w[111 010 010 010 111],
    'J' => %w[001 001 001 101 010], 'K' => %w[101 101 110 101 101], 'L' => %w[100 100 100 100 111],
    'M' => %w[101 111 111 101 101], 'N' => %w[110 101 101 101 101], 'O' => %w[010 101 101 101 010],
    'P' => %w[110 101 110 100 100], 'Q' => %w[010 101 101 110 011], 'R' => %w[110 101 110 101 101],
    'S' => %w[011 100 010 001 110], 'T' => %w[111 010 010 010 010], 'U' => %w[101 101 101 101 111],
    'V' => %w[101 101 101 101 010], 'W' => %w[101 101 111 111 101], 'X' => %w[101 101 010 101 101],
    'Y' => %w[101 101 010 010 010], 'Z' => %w[111 001 010 100 111], '0' => %w[111 101 101 101 111],
    '1' => %w[010 110 010 010 111], ' ' => %w[000 000 000 000 000]
  }.freeze

  BLACK      = [0, 0, 0].freeze
  WHITE      = [255, 255, 255].freeze
  MAP_TOP    = [0x1c, 0x22, 0x2e].freeze
  MAP_BOT    = [0x0c, 0x0f, 0x16].freeze
  PASSED     = [0x5a, 0x60, 0x6c].freeze
  MARKER     = [0xff, 0xd8, 0x3a].freeze
  TUN_TOP    = [0x0a, 0x0c, 0x12].freeze
  TUN_BOT    = [0x1c, 0x20, 0x2a].freeze
  CABLE      = [0x05, 0x06, 0x09].freeze
  TUBE       = [0xc8, 0xf0, 0xff].freeze
  TILE       = [0xe6, 0xe0, 0xd2].freeze
  GROUT      = [0xb4, 0xae, 0xa2].freeze
  PILLAR     = [0x8a, 0x90, 0x9a].freeze
  CEIL       = [0x3a, 0x3e, 0x46].freeze
  LED        = [0xff, 0xfa, 0xe8].freeze
  SIGN_ROD   = [0x50, 0x54, 0x5c].freeze
  SIGN_TEXT  = [0x10, 0x1c, 0x30].freeze
  ROOF       = [0x8e, 0x96, 0xa2].freeze
  BODY_HI    = [0xe8, 0xec, 0xf0].freeze
  BODY_LO    = [0xa8, 0xb0, 0xba].freeze
  SKIRT      = [0x44, 0x48, 0x50].freeze
  CAR_END    = [0x76, 0x7e, 0x88].freeze
  CONNECT    = [0x16, 0x18, 0x1c].freeze
  FRAME      = [0x2a, 0x2e, 0x36].freeze
  INT_HI     = [0xff, 0xf6, 0xda].freeze
  INT_LO     = [0xe6, 0xd2, 0xa6].freeze
  HANDRAIL   = [0x9a, 0xa4, 0xae].freeze
  FLOOR      = [0x7a, 0x74, 0x6c].freeze
  DOOR       = [0xc6, 0xcc, 0xd4].freeze
  SEAM       = [0x2a, 0x2e, 0x36].freeze
  LAMP_ON    = [0xff, 0x6a, 0x1a].freeze
  LAMP_OFF   = [0x5a, 0x2a, 0x1a].freeze
  HAIR       = [0x22, 0x1c, 0x1a].freeze
  SKIN       = [0xe2, 0xb8, 0x96].freeze
  SHIRTS     = [[0x3a, 0x5a, 0x9a], [0xe8, 0xe4, 0xdc], [0x2a, 0x2a, 0x30], [0xd0, 0x6a, 0x4a],
                [0x6a, 0x9a, 0x6a], [0xe0, 0xb0, 0x40]].map(&:freeze).freeze
  BED        = [0x12, 0x12, 0x14].freeze
  PLAT_FLOOR = [0x9a, 0x96, 0x8e].freeze
  EDGE       = [0xff, 0xd0, 0x20].freeze
  RAIL_HI    = [0xd8, 0xdc, 0xe0].freeze
  RAIL       = [0x5a, 0x5e, 0x64].freeze
  SLEEPER    = [0x4a, 0x44, 0x3e].freeze
  BALLAST    = [0x22, 0x20, 0x1e].freeze
  BOGIE      = [0x1a, 0x1c, 0x20].freeze
  WHEEL      = [0x30, 0x32, 0x38].freeze
  WHEEL_HUB  = [0xa0, 0xa6, 0xae].freeze
  SPARK      = [0xff, 0x9a, 0x2a].freeze
  SPARK_HOT  = [0xff, 0xf4, 0xc0].freeze

  CRUISE = 3.5   # pixels per frame
  ACCEL  = 0.04  # braking / pulling away, pixels per frame^2
  DWELL  = 44    # frames stopped at a platform
  AUTO_KICKS = 16

  Spark = Struct.new(:x, :y, :vx, :vy, :life)

  def initialize(*)
    @tick = 0
    @dist = 0.0
    @speed = CRUISE
    @kick = 0.0
    @door = 0.0
    @ding = 0.0
    @bump = 0.0
    @line = 0
    @station = 2
    @mpos = 2.0
    @col = LINES[0][:color].map(&:to_f)
    @kicks = 0
    @got_station = false
    @plats = []          # [world x where the platform starts, length]
    @state = :run
    @stop = 0.0
    @dwell = 0
    @open = 0.0
    @sparks = []
    super
  end

  def setup
    @pw, @ph = VJ.pixel_grid(w, h)
    @pix = Array.new(@pw * @ph, BLACK)
    @map_h = [(@ph * 0.24).round, 12].max
    h2 = @ph - @map_h
    @t_top = @map_h + (h2 * 0.30).round
    @t_bot = @map_h + (h2 * 0.80).round
    @th = @t_bot - @t_top
    @rail_y = @ph - 3
    @car_len = [(@pw * 0.62).round, 60].max
    @car_gap = 3
    @car_off = (@car_len * 0.3).round
    @plen = (@pw * 1.2).round
    build_rows
    build_car
    @people = nil
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'
      @kick = [@kick + 0.6 * vel, 1.2].min
      @bump = 1.0
      @kicks += 1
      advance if !@got_station && (@kicks % AUTO_KICKS).zero?
    when '/snare'
      @door = 1.0
      @ding = 1.0
    when '/hat'
      spawn_sparks((1 + 3 * vel).to_i)
    when '/station'
      @got_station = true
      advance
    when '/line'
      n = (args[0] || 0).to_i.clamp(0, 1)
      transfer(n) if n != @line
    end
  end

  def update
    @tick += 1
    @kick *= 0.88
    @door *= 0.94
    @ding *= 0.93
    @bump *= 0.75
    target = LINES[@line][:color]
    @col = @col.each_with_index.map { |c, i| c + (target[i] - c) * 0.08 }
    move
    @sparks.each do |s|
      s.x += s.vx - @speed * 0.4
      s.y += s.vy
      s.vy += 0.18
      s.life *= 0.86
    end
    @sparks.reject! { |s| s.life < 0.05 || s.y >= @ph || s.x < 0 }
    @plats.reject! { |st, len, *| st + len < @dist - 10 }
  end

  def render
    pix = @pix
    @lc = @col.map(&:round)
    @light = mix(TUBE, WHITE, [@kick, 1.0].min * 0.7)
    @glow = mix(TUN_TOP, TUBE, 0.25 + 0.3 * [@kick, 1.0].min)
    @streak = (10 + (@speed + 4 * @kick) * 3).round
    @off = @bump > 0.5 ? 1 : 0
    draw_map(pix)
    draw_scene(pix)
    draw_bogies(pix)
    draw_signs(pix)
    @sparks.each do |s|
      x = s.x.round
      y = s.y.round
      pix[y * @pw + x] = s.life > 0.5 ? SPARK_HOT : SPARK if x >= 0 && x < @pw && y >= @t_top && y < @ph
    end
    VJ.pixels(pix, @pw, @ph)
  end

  private

  # ---- motion -------------------------------------------------------------

  def advance
    @station = (@station + 1) % 12
    @mpos -= 12 if @mpos > @station + 1
    arrive
  end

  def transfer(n)
    @line = n
    @station = HUB
    @mpos = HUB - 0.6
    arrive
  end

  # a platform enters from the right edge; brake so its middle stops at the middle of the screen
  def arrive
    start = @dist + @pw
    line = LINES[@line]
    @plats << [start, @plen, line[:stations][@station], line[:code]]
    @stop = start + @plen / 2.0 - @pw / 2.0
    @state = :brake
  end

  def move
    case @state
    when :run
      @speed = [@speed + ACCEL, CRUISE].min
      @dist += @speed + 4 * @kick
      @mpos = [@mpos + 1.0 / 400, @station + 0.6].min
    when :brake
      @open = [@open - 0.2, 0.0].max
      d = @stop - @dist
      if d <= 0.3
        @dist = @stop
        @speed = 0.0
        @state = :dwell
        @dwell = 0
      else
        @speed = [[@speed + ACCEL, CRUISE].min, Math.sqrt(2 * ACCEL * d)].min
        @dist += [@speed, d].min
      end
      @mpos += (@station - @mpos) * 0.04
    when :dwell
      @dwell += 1
      @mpos = @station.to_f
      if @dwell < DWELL - 12
        @open = [@open + 0.1, 1.0].min
      else
        @open = [@open - 0.1, 0.0].max
        @state = :run if @dwell >= DWELL && @open <= 0
      end
    end
  end

  def spawn_sparks(n)
    n.times do
      car = rand(0..(@pw / (@car_len + @car_gap)))
      bx = car * (@car_len + @car_gap) - @car_off + @car_len * [0.18, 0.82].sample + rand(-3..3)
      bx = rand(@pw) if bx < 0 || bx >= @pw
      @sparks << Spark.new(bx.to_f, (@rail_y - 1).to_f, rand(-2.5..1.0), rand(-2.2..-0.6), 1.0)
    end
  end

  # ---- precomputed geometry -----------------------------------------------

  def build_rows
    band = @t_top - @map_h
    @tun_rows = Array.new(@ph) { |y| mix(TUN_TOP, TUN_BOT, ((y - @map_h).to_f / [band, 1].max).clamp(0, 1)) }
    @tube_y = @map_h + (band * 0.35).round
    @cable_y = [@map_h + (band * 0.7).round, @t_top - 2].min
    @map_rows = Array.new(@map_h) { |y| mix(MAP_TOP, MAP_BOT, y.to_f / @map_h) }
    @body_rows = Array.new(@th) { |r| mix(BODY_HI, BODY_LO, r.to_f / @th) }
    @wy0 = (@th * 0.2).round
    @wy1 = (@th * 0.56).round
    @sy0 = @wy1 + [(@th * 0.06).round, 1].max
    @sy1 = @sy0 + [(@th * 0.09).round, 2].max
    @int_rows = Array.new(@th) { |r| mix(INT_HI, INT_LO, ((r - @wy0).to_f / [@wy1 - @wy0, 1].max).clamp(0, 1)) }
    @hr = [@th * 0.08, 1.6].max
  end

  # per column of one car: [kind, index, local x]; kind 0 body, 1 window, 2 door, 3 car end
  def build_car
    cl = @car_len
    @dw = [(@th * 0.24).round, 6].max
    @dw += 1 if @dw.odd?
    doors = [0.25, 0.75].map { |f| (cl * f - @dw / 2.0).round }
    @cols = Array.new(cl) { [0, 0, 0] }
    cl.times { |x| @cols[x] = [3, 0, 0] if x < 2 || x >= cl - 2 }
    doors.each_with_index { |d, i| @dw.times { |k| @cols[d + k] = [2, i, k] if d + k < cl } }
    # one wide window between each pair of doors (and between the end doors and the car ends)
    bounds = [2] + doors.flat_map { |d| [d, d + @dw] } + [cl - 2]
    @wins = []
    bounds.each_slice(2) do |a, b|
      x0 = a + 3
      ww = b - 3 - x0
      next if ww < 6
      ww.times { |k| @cols[x0 + k] = [1, @wins.size, k] }
      @wins << ww
    end
  end

  # passengers seen through window win of car: [[x in window, shirt, nods?], ...], fixed per window
  def people(car, win)
    @people ||= {}
    @people[[car, win]] ||= begin
      ww = @wins[win]
      hsh = ((car * 31 + win) * 2_654_435_761) & 0xffffffff
      slots = [(ww / (@hr * 3.4)).floor, 1].max
      Array.new(slots) do |i|
        hh = (hsh >> (i * 3)) * 2_246_822_519 & 0xffffffff
        next nil if (hh % 4).zero?
        x = ((i + 0.5) * ww / slots + (hh >> 7) % 3 - 1).round
        [x, SHIRTS[(hh >> 11) % SHIRTS.size], (hh >> 15) & 1]
      end.compact
    end
  end

  # ---- drawing ------------------------------------------------------------

  def draw_map(pix)
    pw = @pw
    lc = @lc
    @map_h.times { |y| c = @map_rows[y]; base = y * pw; pw.times { |x| pix[base + x] = c } }
    pw.times { |x| pix[(@map_h - 1) * pw + x] = lc }

    line = LINES[@line]
    bs = [[@map_h - 6, 28].min, 6].max
    bx = 3
    by = (@map_h - 1 - bs) / 2
    bs.times do |j|
      bs.times do |i|
        corner = (i.zero? || i == bs - 1) && (j.zero? || j == bs - 1)
        pix[(by + j) * pw + bx + i] = lc unless corner
      end
    end
    code = line[:code]
    cs = [[(bs - 4) / (code.size * 4 - 1), (bs - 4) / 5].min, 1].max
    text(pix, code, bx + (bs - (code.size * 4 - 1) * cs) / 2, by + (bs - 5 * cs) / 2, cs, WHITE)

    x0 = bx + bs + 6
    x1 = pw - 6
    return if x1 - x0 < 24
    name = line[:stations][@station]
    ns = [[(x1 - x0) / (name.size * 4 - 1), (@map_h * 0.4 / 5).floor].min, 1].max
    text(pix, name, x0, 2, ns, WHITE)

    ly = @map_h - 6
    sx = ->(i) { (x0 + (x1 - x0) * i / 11.0).round }
    (x0..x1).each do |x|
      c = x < sx.(@station) ? PASSED : lc
      (-1..1).each { |d| put(pix, x, ly + d, c) }
    end
    hx = sx.(HUB)
    other = LINES[1 - @line][:color]
    (ly - 4..ly + 4).each { |y| (-1..1).each { |d| put(pix, hx + d, y, other) } }
    12.times do |i|
      c = i < @station ? PASSED : WHITE
      disc(pix, sx.(i), ly, 1.6, c)
      put(pix, sx.(i), ly, i == HUB ? BLACK : c)
    end
    cx = sx.(@station)
    disc(pix, cx, ly, 2.6, WHITE)
    disc(pix, cx, ly, 1.2, lc)
    if @ding > 0.05
      r = 3.5 + (1 - @ding) * 6
      ring(pix, cx, ly, r, mix(lc, WHITE, @ding))
    end
    m = @mpos.clamp(0, 11)
    mx = (x0 + (x1 - x0) * m / 11.0).round
    if (@tick / 8).even? || @state == :dwell
      (-1..1).each { |d| put(pix, mx + d, ly - 3, MARKER); put(pix, mx + d, ly - 4, MARKER) }
    end
  end

  def draw_scene(pix)
    pw = @pw
    dist = @dist.round
    off = @off
    top = @t_top - off
    bot = @t_bot - off
    period = @car_len + @car_gap
    plats = @plats.map { |st, len, *| [st.round, (st + len).round] }
    nod = @kick > 0.5 ? 1 : 0
    lamp = (@open > 0 || @door > 0.3) && (@tick / 4).even? ? LAMP_ON : LAMP_OFF

    (@map_h...@ph).each do |y|
      base = y * pw
      r = y - top
      pw.times do |x|
        wx = x + dist
        c = nil
        if r >= 0 && y < bot
          q = (x + @car_off) % period
          c = q < @car_len ? car_pixel(q, r, (x + @car_off) / period, nod, lamp) : (r >= 4 && r < @th - 4 ? CONNECT : nil)
        end
        unless c
          plat = plats.any? { |a, b| wx >= a && wx < b }
          c = y < top ? upper(y, wx, plat) : lower(y, wx, plat)
        end
        pix[base + x] = c
      end
    end
  end

  def upper(y, wx, plat)
    if plat
      return CEIL if y < @map_h + 2
      return (wx % 24 < 18 ? LED : CEIL) if y == @map_h + 2
      return PILLAR if wx % 80 < 7
      return GROUT if (wx % 10).zero? || ((y - @map_h) % 6).zero?
      TILE
    else
      return CABLE if y == @cable_y
      if (y - @tube_y).abs <= 1
        lit = wx % 48 < @streak
        return lit ? (y == @tube_y ? @light : @glow) : @tun_rows[y]
      end
      @tun_rows[y]
    end
  end

  def lower(y, wx, plat)
    return RAIL_HI if y == @rail_y
    return RAIL if y == @rail_y + 1
    return (wx % 12 < 5 ? SLEEPER : BALLAST) if y > @rail_y + 1
    if plat
      return EDGE if y == @rail_y - 4
      return PLAT_FLOOR if y < @rail_y - 4
    end
    BED
  end

  def car_pixel(q, r, car, nod, lamp)
    th = @th
    kind, idx, k = @cols[q]
    if r < 2
      return nil if r.zero? && (q.zero? || q == @car_len - 1)
      return kind == 2 && r == 1 && (k - @dw / 2).between?(-1, 0) ? lamp : ROOF
    end
    return SKIRT if r >= th - 3
    case kind
    when 3
      CAR_END
    when 2
      # two leaves slide apart from the center; dk = distance from the center seam
      half = @dw / 2
      gap = (@open * (half - 1)).round
      dk = k < half ? half - 1 - k : k - half
      return (r >= th - 5 ? FLOOR : @int_rows[r.clamp(@wy0, @wy1 - 1)]) if dk < gap
      return FRAME if k.zero? || k == @dw - 1
      return SEAM if dk == gap
      return @int_rows[r] if r > @wy0 && r < @wy1 + (th * 0.1).round && dk > gap + 1 && dk < half - 1
      r >= @sy0 && r < @sy1 ? @lc : DOOR
    when 1
      if r >= @wy0 && r <= @wy1
        return FRAME if r == @wy0 || r == @wy1 || k.zero? || k == @wins[idx] - 1
        return HANDRAIL if r == @wy0 + 2
        person(r, car, idx, k, nod) || @int_rows[r]
      elsif r >= @sy0 && r < @sy1
        @lc
      else
        @body_rows[r]
      end
    else
      r >= @sy0 && r < @sy1 ? @lc : @body_rows[r]
    end
  end

  def person(r, car, win, k, nod)
    people(car, win).each do |px, shirt, bob|
      dx = k - px
      next if dx.abs > @hr * 2
      return shirt if r >= @wy1 - @th * 0.08 && dx.abs <= @hr * 1.9
      dy = r - (@wy1 - @th * 0.18 - (bob == 1 ? nod : 0))
      next unless dx * dx + dy * dy <= @hr * @hr
      return dy < -@hr * 0.15 ? HAIR : SKIN
    end
    nil
  end

  def draw_bogies(pix)
    period = @car_len + @car_gap
    top = @t_bot - @off
    wr = [((@rail_y - top) * 0.42), 1.5].max
    wy = @rail_y - wr
    ang = @dist / wr
    bw = [(@th * 0.7).round, 8].max
    (-1..(@pw / period + 1)).each do |car|
      [0.18, 0.82].each do |f|
        cx = car * period - @car_off + (@car_len * f).round
        next if cx < -bw || cx > @pw + bw
        (-bw / 2..bw / 2).each { |d| put(pix, cx + d, top, BOGIE); put(pix, cx + d, top + 1, BOGIE) }
        [-0.28, 0.28].each do |s|
          wx = cx + bw * s
          disc(pix, wx, wy, wr, WHEEL)
          put(pix, (wx + Math.cos(ang) * wr * 0.55).round, (wy + Math.sin(ang) * wr * 0.55).round, WHEEL_HUB)
        end
      end
    end
  end

  # hanging station-name boards, centered on where the train stops
  def draw_signs(pix)
    band = @t_top - @off - @map_h
    return if band < 13
    sy = @map_h + 4
    @plats.each do |st, len, name, code|
      lcol = LINES.find { |l| l[:code] == code }[:color]
      tw = name.size * 4 - 1
      sw = tw + 12
      sx = (st + len / 2.0 - sw / 2.0 - @dist).round
      next if sx > @pw || sx + sw < 0
      put(pix, sx + 2, sy - 1, SIGN_ROD)
      put(pix, sx + sw - 3, sy - 1, SIGN_ROD)
      9.times { |j| sw.times { |k| put(pix, sx + k, sy + j, k < 6 ? lcol : WHITE) } }
      text(pix, code[0], sx + 2, sy + 2, 1, WHITE)
      text(pix, name, sx + 9, sy + 2, 1, SIGN_TEXT)
    end
  end

  # ---- primitives ---------------------------------------------------------

  def text(pix, str, x, y, s, c)
    str.each_char.with_index do |ch, n|
      g = FONT[ch] or next
      5.times do |j|
        3.times do |i|
          next unless g[j][i] == '1'
          s.times { |b| s.times { |a| put(pix, x + (n * 4 + i) * s + a, y + j * s + b, c) } }
        end
      end
    end
  end

  def put(pix, x, y, c)
    pix[y * @pw + x] = c if x >= 0 && x < @pw && y >= 0 && y < @ph
  end

  def disc(pix, cx, cy, r, c)
    (-r.ceil..r.ceil).each do |dy|
      (-r.ceil..r.ceil).each do |dx|
        put(pix, (cx + dx).round, (cy + dy).round, c) if dx * dx + dy * dy <= r * r
      end
    end
  end

  def ring(pix, cx, cy, r, c)
    (-r.ceil - 1..r.ceil + 1).each do |dy|
      (-r.ceil - 1..r.ceil + 1).each do |dx|
        d = Math.sqrt(dx * dx + dy * dy)
        put(pix, cx + dx, cy + dy, c) if (d - r).abs < 0.6 && cy + dy < @map_h - 1
      end
    end
  end

  def mix(a, b, k) = [0, 1, 2].map { |i| (a[i] + (b[i] - a[i]) * k).round }
end
