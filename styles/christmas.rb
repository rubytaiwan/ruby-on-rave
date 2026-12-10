# Christmas Eve in a cozy living room: a German Shepherd puppy in a Santa hat sits on the rug on the left, a small black
# cat with a red collar and a bell sits on the right, and they bat a ball of red yarn back and forth across the
# room, a loose strand of yarn trailing behind it. The Christmas tree glows in the middle of the back wall with a
# pile of wrapped presents under it. Made for songs/lofi_pop.
# /snare = whoever has the yarn ball bats it across the rug; it rolls and hops over to the other one, who reaches
#          out to stop it and is delighted (the dog squints and wags, the cat closes its eyes happily). Both of
#          them watch the ball the whole way.
# /kick  = the dog nods along with its tongue out and wags its tail, the cat bobs its head and its bell glints,
#          the tree and the fairy lights glow brighter
# /hat   = lights on the tree twinkle, a star sparkles outside
# Idle: breathing, blinking, tails wagging and swaying, snow falling past the window, the fairy lights chasing.
#
# The look aims for a soft, filmic lofi still rather than flat pixel art: the wall, window, wreath and tree are
# thrown out of focus (box-blurred once per resize) and the lights are drawn as round bokeh discs, while the
# animals, the presents, the rug and the yarn stay sharp. Everything sharp is drawn with signed distance
# functions so edges are anti-aliased; the warm key light comes from the tree in the middle, so each animal is
# lit on the side facing the other. The animals are drawn like stickers with a soft crayon line. A vignette and a
# fixed film grain sit over everything.
class ChristmasStyle < VJ::Style
  WHITE   = [255, 255, 255].freeze
  OUT     = [0x3a, 0x24, 0x1e].freeze # dark line art for the presents
  RED     = [0xc8, 0x2c, 0x34].freeze
  FLUFF   = [0xf8, 0xf3, 0xec].freeze
  HAT     = [0xe2, 0x44, 0x4a].freeze
  EYE     = [0x16, 0x12, 0x12].freeze
  WARM    = [0xff, 0xa8, 0x50].freeze
  COOL    = [0x70, 0x92, 0xe0].freeze # moonlight through the window
  # the German Shepherd: tan with a black saddle, black muzzle and dark ears
  TAN     = [0xc8, 0x8a, 0x4c].freeze
  TAN_L   = [0xe8, 0xc4, 0x90].freeze
  DARKF   = [0x2c, 0x24, 0x22].freeze
  EAR_IN  = [0xd8, 0xa8, 0x8c].freeze
  IRIS    = [0x6a, 0x3c, 0x1c].freeze
  NOSE    = [0x14, 0x10, 0x10].freeze
  TONGUE  = [0xee, 0x7a, 0x86].freeze
  DOG_L   = [0x2a, 0x1e, 0x18].freeze # its crayon line
  # the black cat
  CAT     = [0x24, 0x22, 0x2a].freeze
  CAT_L   = [0x0a, 0x09, 0x0c].freeze
  CAT_EYE = [0xcc, 0xe0, 0x4c].freeze
  PINK    = [0xe6, 0x96, 0x9e].freeze
  WHISK   = [0xb8, 0xb4, 0xbc].freeze
  YARN    = [0xd6, 0x34, 0x3e].freeze

  WALL_T  = [0x22, 0x15, 0x18].freeze
  WALL_B  = [0x46, 0x2a, 0x22].freeze
  SKY_T   = [0x08, 0x0e, 0x24].freeze
  SKY_B   = [0x2e, 0x3a, 0x66].freeze
  MOON    = [0xf6, 0xea, 0xc0].freeze
  CITY    = [0x14, 0x18, 0x2e].freeze
  SNOW    = [0xe8, 0xee, 0xff].freeze
  LIT_WIN = [0xf8, 0xc4, 0x66].freeze
  FRAME   = [0x2a, 0x1a, 0x14].freeze
  WOOD    = [0x7a, 0x4a, 0x2c].freeze
  WOOD_D  = [0x42, 0x26, 0x16].freeze
  PINE    = [0x3c, 0x7c, 0x4c].freeze
  PINE_D  = [0x16, 0x38, 0x24].freeze
  GOLD    = [0xf0, 0xbe, 0x48].freeze
  STAR    = [0xff, 0xf4, 0xd0].freeze
  RUG     = [[0xe8, 0xdc, 0xc4], [0xc8, 0xb4, 0x92], [0xe8, 0xdc, 0xc4], [0x8e, 0xa0, 0x80]].freeze # cream, oat, sage
  BULBS   = [[0xff, 0xc8, 0x60], [0xff, 0x5a, 0x50], [0x70, 0xe0, 0x80], [0x6a, 0xa8, 0xff], [0xff, 0x96, 0xd0]].freeze
  # presents under the tree: [x offset, width, height, paper, ribbon, y offset] (in units of s)
  PRESENTS = [
    [-6.2, 3.2, 2.8, [0xb8, 0x2a, 0x32], [0xf0, 0xc8, 0x58], 0.0],
    [-2.3, 3.6, 4.0, [0x2c, 0x6c, 0x4a], [0xe8, 0x40, 0x44], 0.0],
    [1.9, 3.0, 3.2, [0xf0, 0xe4, 0xcc], [0xd0, 0x30, 0x38], 0.0],
    [5.6, 2.8, 2.3, [0x34, 0x58, 0x9a], [0xf0, 0xc8, 0x58], 0.0],
    [-4.0, 2.4, 1.8, [0xf0, 0xbe, 0x48], [0xc8, 0x2c, 0x34], 1.1],
    [3.6, 2.2, 1.7, [0xb0, 0x5a, 0x9a], [0xf6, 0xf0, 0xe4], 1.0]
  ].freeze

  # key light: the tree in the middle of the room (x toward the middle, y down, z toward the viewer)
  LX, LY, LZ = [0.6, 0.15, 0.78].then { |v| n = Math.sqrt(v.sum { |a| a * a }); v.map { |a| a / n } }

  LEVELS = 14 # quantized glow levels (each one caches a background)
  BAT    = 3  # frames from the start of a bat until the ball leaves the paw
  ROLL   = 32 # frames the ball takes to cross the room
  CATCH  = 8  # frames the receiver's paw keeps reaching after the ball arrives

  def initialize(*)
    @tick = 0
    @nod = 0.0
    @pulse = 0.0
    @wag = 0.0
    @happy = 0.0
    @cat_happy = 0.0
    @roll = nil
    @ball_side = :dog
    @ball_rot = 0.0
    @blink_at = 60
    @cat_blink_at = 100
    @snow = []
    super
  end

  def setup
    @pw, @ph = VJ.pixel_grid(w, h)
    @s = [@ph / 36.0, @pw / 64.0].min
    s = @s
    @floor = (@ph - 9.5 * s).round # where the wall meets the floor
    @fy = @floor + 5.0 * s          # the line the animals and the ball sit on
    @ox = @pw * 0.5
    @clip = @ph
    @o = [0.34 * s, 1.0].max # line-art thickness in pixels

    @as = s * 1.6         # the animals are drawn bigger than the room, so their faces read
    @dx = @ox - 21.5 * s  # the dog, far left
    @catx = @ox + 24 * s  # the cat, far right
    @br = 1.9 * s         # yarn ball radius
    @bdog = @dx + 5.3 * @as
    @bcat = @catx - 4.4 * @as
    @by = @fy - @br + 0.15 * s
    @bx = @ball_side == :dog ? @bdog : @bcat

    @wx0 = (@ox - 16.5 * s).round
    @wx1 = (@ox - 8.0 * s).round
    @wy0 = [@floor - 24 * s, 1.0].max.round
    @wy1 = (@floor - 14.5 * s).round
    @tx = @ox
    @ty = @floor - 21 * s
    @wreath = [@ox + 13 * s, @floor - 16 * s]

    rng = Random.new(7)
    @grain = Array.new(@pw * @ph) { rng.rand }
    @noise = Array.new(64 * 64) { rng.rand }
    @moon = [@wx1 - 2.4 * s, @wy0 + 2.4 * s, 1.2 * s]
    @city = []
    x = @wx0
    while x < @wx1
      bw = rng.rand(1.4..2.8) * s
      bh = rng.rand(1.3..3.4) * s
      lits = Array.new(5) { [rng.rand, rng.rand, rng.rand < 0.5] }
      @city << [x, x + bw, @wy1 - bh, lits]
      x += bw + rng.rand(0.0..0.5) * s
    end
    @stars = []
    40.times do
      sx = rng.rand(@wx0 + 1.0..@wx1 - 1.0)
      sy = rng.rand(@wy0 + 1.0..@wy0 + (@wy1 - @wy0) * 0.45)
      next if Math.hypot(sx - @moon[0], sy - @moon[1]) < @moon[2] + 1.5 * s
      @stars << [sx, sy, rng.rand * 6.28, 0.0]
      break if @stars.size >= 5
    end
    @snow = Array.new([((@wx1 - @wx0) * (@wy1 - @wy0) / 35.0).round, 10].max) do
      [rng.rand(@wx0.to_f..@wx1.to_f), rng.rand(@wy0.to_f..@wy1.to_f), rng.rand(0.12..0.4), rng.rand * 6.28]
    end

    # lights on the tree: [x, y, color, phase, boost] (kept above the presents)
    @tree_lights = []
    3.times do |tier|
      top = @ty + tier * 5.5 * s
      7.times do |k|
        t = (k + 0.5) / 7.0
        yy = top + (2.0 + 5.2 * t) * s
        next if yy > @floor - 5.5 * s
        half = tier_half(tier, yy) * 0.85
        xx = @tx - half + 2 * half * ((k * 0.37 + tier * 0.21) % 1.0)
        @tree_lights << [xx, yy, BULBS[(k + tier * 2) % BULBS.size], rng.rand * 6.28, 0.0]
      end
    end

    # fairy-light garland: three swags across the top of the wall
    @swags = 3
    @garland = []
    @swags.times do |k|
      5.times do |j|
        t = (j + 0.5) / 5.0
        @garland << [(k + t) * @pw / @swags.to_f, garland_y(t) + 0.6 * s, BULBS[(k * 5 + j) % BULBS.size], k * 5 + j, rng.rand(0.75..1.3)]
      end
    end

    # a loose strand of yarn lying on the rug behind the ball
    @trail = Array.new(24) { |i| [@bx - (i + 1) * 0.45 * s * (@ball_side == :dog ? 1 : -1), @fy - 0.2 * s + Math.sin(i * 0.7) * 0.35 * s] }.reverse

    @glowmap = Array.new(@pw * @ph) do |i|
      dx = (i % @pw + 0.5 - @tx) / (24 * s)
      dy = (i / @pw + 0.5 - (@floor - 7 * s)) / (16 * s)
      Math.exp(-(dx * dx + dy * dy) * 2.0)
    end
    @base = build_base
    @cache = {}
    @layers = {}
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'
      @nod = [@nod + 0.7 * vel, 1.2].min
      @pulse = [@pulse + 0.5 * vel, 1.0].min
      @wag = [@wag + 0.5 * vel, 1.0].min
    when '/snare'
      # a snare during the catch hands the ball straight back
      finish_roll if @roll && @roll >= BAT + ROLL
      @roll ||= 0
    when '/hat'
      @tree_lights.sample(3 + (vel > 1 ? 2 : 0)).each { |l| l[4] = [vel, 1.0].min }
      st = @stars.sample
      st[3] = [vel, 1.0].min if st
    end
  end

  def update
    @tick += 1
    @nod *= 0.82
    @pulse *= 0.9
    @wag *= 0.96
    @happy *= 0.96
    @cat_happy *= 0.96
    roll_ball
    @blink_at = @tick + rand(70..160) if @tick > @blink_at + 4
    @cat_blink_at = @tick + rand(90..200) if @tick > @cat_blink_at + 4
    @stars.each { |st| st[3] *= 0.9 }
    @tree_lights.each { |l| l[4] *= 0.9 }
    @snow.each do |f|
      f[1] += f[2]
      f[0] += 0.12 * Math.sin(@tick * 0.05 + f[3])
      if f[1] > @wy1
        f[1] = @wy0.to_f
        f[0] = rand(@wx0.to_f..@wx1.to_f)
      end
    end
  end

  def render
    flicker = 0.03 * Math.sin(@tick * 0.21) + 0.02 * Math.sin(@tick * 0.57)
    level = ((0.65 + flicker + 0.35 * @pulse) * LEVELS).round
    pix = (@cache[level] ||= lit_background(level.to_f / LEVELS)).dup
    window_life(pix)
    garland(pix)
    tree_lights(pix)
    yarn_trail(pix)
    shadow(pix, @bx, @fy + 0.1 * @s, @br * 1.2, 0.45 * @s, 0.45)
    dog(pix)
    cat(pix)
    yarn_ball(pix)
    VJ.pixels(pix, @pw, @ph)
  end

  private

  def garland_y(t) = 1.2 * @s + 2.6 * @s * Math.sin(Math::PI * t)

  # half width of tree tier `tier` at pixel row y
  def tier_half(tier, y)
    top = @ty + tier * 5.5 * @s
    t = ((y - top) / (8.0 * @s)).clamp(0.0, 1.0)
    t * (3.6 + 2.2 * tier) * @s
  end

  # ---------- the yarn ball game ----------

  # How far each animal's paw is reaching for the ball right now (0..1): the one batting it at the start of a
  # roll, the one catching it at the end.
  def reach(side)
    return 0.0 unless @roll
    f = @roll
    from = @ball_side
    if side == from && f <= 2 * BAT + 2
      Math.sin(Math::PI * f / (2 * BAT + 2).to_f)
    elsif side != from && f >= BAT + ROLL - 10
      Math.sin(Math::PI * ((f - (BAT + ROLL - 10)) / (10.0 + CATCH)).clamp(0.0, 1.0))
    else
      0.0
    end
  end

  def roll_ball
    return unless @roll
    @roll += 1
    from = @ball_side == :dog ? @bdog : @bcat
    to = @ball_side == :dog ? @bcat : @bdog
    t = ((@roll - BAT).to_f / ROLL).clamp(0.0, 1.0)
    e = 1 - (1 - t)**2.2
    nx = from + (to - from) * e
    @ball_rot += (nx - @bx) / @br
    @bx = nx
    @hop = Math.sin(Math::PI * e * 3).abs * (1 - e) * 1.1 * @s
    if t > 0 && t < 1
      @trail << [@bx - (to <=> from) * @br * 0.8, @fy - 0.2 * @s + (rand - 0.5) * 0.5 * @s]
      trim_trail
    end
    if @roll == BAT + ROLL # it arrives
      if @ball_side == :dog
        @cat_happy = 1.0
      else
        @happy = 1.0
        @wag = 1.0
      end
    end
    finish_roll if @roll >= BAT + ROLL + CATCH
  end

  def finish_roll
    @ball_side = @ball_side == :dog ? :cat : :dog
    @bx = @ball_side == :dog ? @bdog : @bcat
    @roll = nil
    @hop = 0.0
  end

  def trim_trail
    len = 0.0
    (@trail.size - 1).downto(1) do |i|
      len += Math.hypot(@trail[i][0] - @trail[i - 1][0], @trail[i][1] - @trail[i - 1][1])
      next unless len > 14 * @s
      @trail = @trail[i..]
      break
    end
  end

  def yarn_trail(pix)
    pts = @trail + [[@bx, @fy - 0.3 * @s]]
    c = scale(YARN, 0.85)
    pts.each_cons(2) do |(x0, y0), (x1, y1)|
      n = [Math.hypot(x1 - x0, y1 - y0) * 2, 1].max.ceil
      n.times do |k|
        t = k.to_f / n
        splat(pix, x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, c, 0.85)
      end
    end
  end

  # the yarn ball: strands wound two ways that turn as it rolls, shaded as a sphere lit from the tree
  def yarn_ball(pix)
    s = @s
    r = @br
    cx = @bx
    cy = @by - (@hop || 0.0)
    rot = @roll ? @ball_rot : @ball_rot + 0.08 * Math.sin(@tick * 0.1) # it wobbles a little at rest
    ca = Math.cos(rot)
    sa = Math.sin(rot)
    ((cy - r - 2).floor..(cy + r + 2).ceil).each do |y|
      ((cx - r - 2).floor..(cx + r + 2).ceil).each do |x|
        next if x < 0 || x >= @pw || y < 0 || y >= @ph
        u = (x + 0.5 - cx) / r
        v = (y + 0.5 - cy) / r
        d = (Math.hypot(u, v) - 1) * r
        next if d > 1
        ru = u * ca - v * sa
        rv = u * sa + v * ca
        a = Math.sin(ru * 7.5)
        b = Math.sin((ru * 0.5 + rv * 0.87) * 7.5)
        strand = [a, b].max
        k = 0.82 + 0.16 * strand
        nz = Math.sqrt([1 - u * u - v * v, 0.0].max)
        lit = 0.6 + 0.5 * ((ox_side(cx) * u * 0.5 - v * 0.4 + nz * 0.75).clamp(0.0, 1.0))
        c = scale(YARN, k * lit)
        c = mix(c, WHITE, 0.25 * cov(Math.hypot(u + 0.35, v + 0.4) * r - 0.3 * s)) # sheen
        i = y * @pw + x
        pix[i] = mix(mix(pix[i], scale(YARN, 0.35), cov(d)), c, cov(d + 0.8))
      end
    end
  end

  # +1 if x is left of the middle (so light from the tree comes from its right), -1 otherwise
  def ox_side(x) = x < @ox ? 1 : -1

  # ---------- static scene (built once per resize) ----------

  def build_base
    s = @s
    pix = Array.new(@pw * @ph)
    wcx = (@wx0 + @wx1) / 2.0
    wcy = (@wy0 + @wy1) / 2.0

    # warm plaster wall with a soft mottled texture and a little cool moonlight around the window
    @ph.times do |y|
      row = mix(WALL_T, WALL_B, (y.to_f / @ph)**0.8)
      @pw.times do |x|
        n = vnoise(x / (6.0 * s), y / (6.0 * s)) * 0.6 + vnoise(x / (2.0 * s), y / (2.0 * s)) * 0.4
        c = scale(row, 0.9 + 0.2 * n)
        spill = Math.exp(-(((x - wcx) / (11 * s))**2 + ((y - wcy) / (10 * s))**2))
        pix[y * @pw + x] = add(c, COOL, 0.1 * spill)
      end
    end

    # window: night sky, moon with a halo, snowy city, dark frame with a snowy sill
    (@wy0..@wy1).each do |y|
      sky = mix(SKY_T, SKY_B, ((y - @wy0).to_f / [@wy1 - @wy0, 1].max)**1.3)
      (@wx0..@wx1).each { |x| put(pix, x, y, sky) }
    end
    mx, my, mr = @moon
    (@wy0..@wy1).each do |y|
      (@wx0..@wx1).each do |x|
        d = Math.hypot(x + 0.5 - mx, y + 0.5 - my)
        i = y * @pw + x
        pix[i] = add(pix[i], MOON, 0.35 * Math.exp(-((d / (3.5 * mr))**2)))
        a = cov(d - mr)
        pix[i] = mix(pix[i], scale(MOON, 0.94 + vnoise(x / (0.6 * s), y / (0.6 * s)) * 0.12), a) if a > 0
      end
    end
    @city.each do |x0, x1, top, lits|
      x1 = [x1, @wx1].min
      rect(pix, x0, top, x1, @wy1, CITY)
      rect(pix, x0, top, x1, top + [0.4 * s, 1].max, mix(SNOW, SKY_B, 0.25))
      lits.each do |fx, fy, on|
        next unless on
        lx = x0 + 0.3 * s + fx * (x1 - x0 - 0.8 * s)
        ly = top + 0.7 * s + fy * (@wy1 - top - 1.1 * s)
        rect(pix, lx, ly, lx + [0.4 * s, 1].max, ly + [0.4 * s, 1].max, LIT_WIN)
      end
    end
    f = [0.6 * s, 1].max
    rect(pix, @wx0 - f, @wy0 - f, @wx1 + f, @wy0, FRAME)
    rect(pix, @wx0 - f, @wy1, @wx1 + f, @wy1 + f * 1.6, FRAME)
    rect(pix, @wx0 - f * 1.3, @wy1 - [0.3 * s, 1].max, @wx1 + f * 1.3, @wy1 + 0.2, mix(SNOW, COOL, 0.2))
    rect(pix, @wx0 - f, @wy0, @wx0, @wy1, FRAME)
    rect(pix, @wx1, @wy0, @wx1 + f, @wy1, FRAME)
    rect(pix, wcx - f / 2, @wy0, wcx + f / 2, @wy1, FRAME)
    rect(pix, @wx0, wcy - f / 2, @wx1, wcy + f / 2, FRAME)

    # wreath with berries and a red bow
    wx, wy = @wreath
    ((wy - 3 * s).floor..(wy + 3 * s).ceil).each do |y|
      ((wx - 3 * s).floor..(wx + 3 * s).ceil).each do |x|
        d = Math.hypot(x + 0.5 - wx, y + 0.5 - wy)
        next if (d - 1.8 * s).abs > 0.8 * s
        put(pix, x, y, mix(PINE_D, PINE, vnoise(x / (0.4 * s), y / (0.4 * s))))
      end
    end
    8.times do |k|
      a = k * Math::PI / 4 + 0.3
      dot(pix, wx + Math.cos(a) * 1.8 * s, wy + Math.sin(a) * 1.8 * s, 0.3 * s + 0.3, k.even? ? RED : GOLD)
    end
    dot(pix, wx - 0.6 * s, wy + 2.0 * s, 0.6 * s, RED)
    dot(pix, wx + 0.6 * s, wy + 2.0 * s, 0.6 * s, RED)

    # the garland wire
    @pw.times do |x|
      t = (x * @swags.to_f / @pw) % 1.0
      put(pix, x, garland_y(t), [0x12, 0x18, 0x12])
    end

    # Christmas tree in the middle: needle texture, ornaments
    (@floor - 3 * s).floor.upto(@floor + 1) { |y| ((@tx - 0.9 * s).floor..(@tx + 0.9 * s).ceil).each { |x| put(pix, x, y, [0x3a, 0x24, 0x16]) } }
    3.times do |tier|
      top = @ty + tier * 5.5 * s
      (top.floor..(top + 8 * s).ceil).each do |y|
        half = tier_half(tier, y)
        ((@tx - half).floor..(@tx + half).ceil).each do |x|
          rel = (x + 0.5 - @tx) / [half, 0.5].max
          next if rel.abs > 1
          n = vnoise(x / (0.5 * s), y / (0.35 * s))
          c = mix(PINE_D, PINE, n * (0.75 - 0.2 * rel.abs) + 0.12)
          put(pix, x, y, scale(c, 1.05 - 0.25 * (y - top) / (8 * s)))
        end
      end
    end
    rng = Random.new(3)
    16.times do
      tier = rng.rand(3)
      yy = @ty + tier * 5.5 * s + rng.rand(2.5..7.5) * s
      half = tier_half(tier, yy) * 0.8
      xx = @tx + rng.rand(-half..half)
      c = [RED, GOLD, [0xd0, 0xd4, 0xe4]][rng.rand(3)]
      dot(pix, xx, yy, 0.6 * s + 0.3, scale(c, 0.85))
      put(pix, xx - 0.2 * s, yy - 0.2 * s, mix(c, WHITE, 0.6))
    end

    # everything on the wall is out of focus
    blur(pix, 0, @floor, [(0.45 * s).round, 1].max)

    # wooden floor: long boards, warm, darker toward the viewer
    (@floor...@ph).each do |y|
      depth = (y - @floor).to_f / [@ph - @floor, 1].max
      board = ((y - @floor) / (1.2 * s * (1 + depth))).floor
      @pw.times do |x|
        g = vnoise(x / (9.0 * s) + board * 7.3, y / (0.35 * s))
        c = mix(WOOD_D, WOOD, 0.45 + 0.5 * g)
        c = scale(c, (1.05 - 0.35 * depth) * (0.92 + 0.08 * ((board * 37) % 5) / 4.0))
        c = scale(c, 0.8) if ((y - @floor) % (1.2 * s * (1 + depth))) < 0.6 # gaps between boards
        c = scale(c, 0.6) if y < @floor + [0.4 * s, 1].max # skirting shadow
        pix[y * @pw + x] = c
      end
    end
    rug(pix)

    # presents under the tree, with soft shadows
    pb = @floor + 1.2 * s
    k = 1.25 # presents are drawn a bit bigger than the numbers in PRESENTS
    PRESENTS.each { |px, w, _, _, _, yo| shadow(pix, @ox + px * k * s + 0.3 * s, pb + yo * k * s + 0.2 * s, (w * k / 2 + 0.7) * s, 0.6 * s, 0.5) }
    shadow(pix, @dx, @fy + 0.1 * @as, 6.5 * @as, 1.0 * @as, 0.5)
    shadow(pix, @catx + 0.5 * @as, @fy + 0.2 * @as, 4.5 * @as, 0.8 * @as, 0.5)
    cv = {}
    PRESENTS.each { |px, w, hgt, paper, ribbon, yo| present(cv, @ox + px * k * s, pb + yo * k * s, w * k * s, hgt * k * s, paper, ribbon) }
    composite(pix, flatten(cv))

    # vignette and film grain
    @ph.times do |y|
      @pw.times do |x|
        i = y * @pw + x
        dx = (x + 0.5) / @pw - 0.5
        dy = (y + 0.5) / @ph - 0.5
        v = 1.0 - 0.7 * (dx * dx * 1.1 + dy * dy * 1.5)
        pix[i] = scale(pix[i], v.clamp(0.45, 1.0) * (1 + (@grain[i] - 0.5) * 0.07))
      end
    end
    pix
  end

  # a big round knitted rug: red, cream and green rings with a knit texture
  def rug(pix)
    s = @s
    cx = @ox
    cy = @fy - 0.6 * s
    rx = 29 * s
    ry = 4.3 * s
    ((cy - ry - 1).floor..(cy + ry + 1).ceil).each do |y|
      next if y < @floor || y >= @ph
      ((cx - rx - 1).floor..(cx + rx + 1).ceil).each do |x|
        next if x < 0 || x >= @pw
        q = Math.hypot((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry)
        a = cov((q - 1) * ry)
        next if a <= 0
        c = scale(RUG[(q * 5).floor % RUG.size], 0.82)
        knit = Math.sin((x + 0.5) / (0.35 * s)) * Math.sin((y + 0.5) / (0.3 * s))
        c = scale(c, (0.86 + 0.08 * knit) * (0.95 + 0.1 * vnoise(x / s, y / s)))
        i = y * @pw + x
        pix[i] = mix(pix[i], c, a)
      end
    end
  end

  # a wrapped box seen slightly from above: front face, top face, a ribbon both ways and a bow
  def present(cv, cx, base, w, hgt, paper, ribbon)
    s = @s
    top = base - hgt
    lid = 0.7 * s
    paint(cv, cx - w, top - lid - 2 * s, cx + w, base + 1) do |px, py|
      dx = px - cx
      front = [dx.abs - w / 2, top - py, py - base].max
      shear = (top - py) * 0.45
      topf = [(dx - shear).abs - w / 2, (top - lid) - py, py - top].max
      d = [front, topf].min
      on_top = topf < front
      c = on_top ? scale(paper, 1.18) : scale(paper, 0.95 + 0.12 * (ox_side(cx) * dx / w))
      band = on_top ? (dx - shear).abs < 0.28 * s || (py - (top - lid / 2)).abs < 0.18 * s : dx.abs < 0.28 * s
      c = scale(ribbon, on_top ? 1.1 : 1.0) if band
      [d, c]
    end
    [-1, 1].each do |side|
      bx = cx + 0.15 * s + side * 0.7 * s
      by = top - lid / 2 - 0.55 * s
      paint(cv, bx - s, by - s, bx + s, by + s) do |px, py|
        [sd_ell(px - bx, py - by, 0.75 * s, 0.48 * s), scale(ribbon, 1.05 - 0.15 * (py - by) / s)]
      end
    end
  end

  def lit_background(k)
    @base.each_with_index.map do |c, i|
      g = @glowmap[i] * k * 0.45
      g < 0.01 ? c : [c[0] + WARM[0] * g, c[1] + WARM[1] * g * 0.8, c[2] + WARM[2] * g * 0.5]
    end
  end

  # ---------- moving lights ----------

  def window_life(pix)
    @stars.each do |sx, sy, ph, boost|
      a = 0.35 + 0.25 * Math.sin(@tick * 0.07 + ph) + boost
      glow(pix, sx, sy, 0.5 * @s + 1.2 * boost * @s, STAR, a.clamp(0.0, 1.0) * 0.8)
    end
    @snow.each do |x, y, sp, _|
      next if x < @wx0 || x >= @wx1 || y < @wy0 || y >= @wy1
      splat(pix, x, y, SNOW, 0.35 + sp)
      glow(pix, x, y, 0.5 * @s, SNOW, 0.25) if sp > 0.3
    end
  end

  def tree_lights(pix)
    @tree_lights.each do |x, y, c, ph, boost|
      b = (0.45 + 0.3 * Math.sin(@tick * 0.06 + ph) + boost + 0.3 * @pulse).clamp(0.0, 1.0)
      bokeh(pix, x, y, (0.8 + 0.3 * boost) * @s, c, 0.25 + 0.55 * b)
    end
    sx = @tx
    sy = @ty - 0.4 * @s
    glow(pix, sx, sy, 4.0 * @s, GOLD, 0.45 + 0.35 * @pulse)
    bokeh(pix, sx, sy, 1.1 * @s, mix(GOLD, WHITE, 0.4), 0.8)
  end

  def garland(pix)
    @garland.each do |x, y, c, i, size|
      chase = 0.5 + 0.5 * Math.sin(@tick * 0.08 - i * 0.7)
      b = (0.3 + 0.45 * chase + 0.6 * @pulse).clamp(0.0, 1.0)
      glow(pix, x, y, 2.6 * @s, c, b * 0.3)
      bokeh(pix, x, y, size * @s, c, (0.2 + 0.6 * b) / size)
    end
  end

  # ---------- the animals ----------
  # Every part is cached as a layer per (quantized) pose, since painting the signed-distance shapes is the slow
  # part; most frames only composite cached layers.

  def layer(key)
    @layers.clear if @layers.size > 500
    @layers[key] ||= yield
  end

  # where an animal at x should look: -1..1 toward the ball (quantized)
  def look_at_ball(x) = (((@bx - x) / (14 * @s)).clamp(-1.0, 1.0) * 4).round / 4.0

  def dog(pix)
    s = @as
    nod = (@nod * 6).round / 6.0
    breath = Math.sin(@tick * 0.05).round
    blinking = @tick >= @blink_at && @tick < @blink_at + 4
    happy = @happy > 0.35
    tongue = @nod > 0.3 || @happy > 0.6
    hy = @fy - 11.7 * s + nod * 0.6 * s + breath * 0.1 * s
    look = look_at_ball(@dx)
    wag = ((0.15 + 0.35 * @wag) * Math.sin(@tick * (0.15 + 0.3 * @wag)) * 20).round / 20.0
    push = (reach(:dog) * 8).round / 8.0
    composite(pix, layer([:dog_tail, wag]) { dog_tail(wag) })
    composite(pix, layer([:dog, nod, breath, blinking, happy, tongue]) { dog_layer(hy, blinking, happy, tongue) })
    unless blinking || happy # pupils follow the ball (drawn per frame so the head layer stays cached)
      [-1, 1].each do |side|
        ex = @dx + side * 1.75 * s
        ey = hy - 0.4 * s
        fill_ell(pix, ex + look * 0.25 * s, ey + 0.08 * s, 0.26 * s, 0.26 * s, EYE)
        fill_ell(pix, ex - 0.12 * s, ey - 0.2 * s, 0.13 * s + 0.1, 0.13 * s + 0.1, WHITE, 0.85)
      end
    end
    composite(pix, layer([:dog_paws, push]) { dog_paws(push) })
    composite(pix, layer([:hat, nod, breath]) { santa_hat(@dx, hy, nod) })
  end

  # a bushy tail curling out on the left, dark on top, sweeping across the floor
  def dog_tail(wag)
    s = @as
    bx = @dx - 4.6 * s
    by = @fy - 1.4 * s
    a = -2.75 + wag
    ex = bx + Math.cos(a) * 4.6 * s
    ey = by + Math.sin(a) * 4.6 * s
    cv = {}
    paint(cv, [bx, ex].min - 3 * s, [by, ey].min - 3 * s, [bx, ex].max + 3 * s, by + 2 * s, crayon: true) do |px, py|
      d, t = sd_taper(px, py, bx, by, ex, ey, 1.3 * s, 0.95 * s)
      d += (vnoise(px / (0.4 * s), py / (0.4 * s)) - 0.5) * 0.5 * s
      next if d > 1.5
      [d, soft_shade(mix(TAN, DARKF, (0.35 + 0.55 * t).clamp(0.0, 1.0)), -0.4, -0.3, 1)]
    end
    flatten(cv)
  end

  # A German Shepherd puppy sitting on the rug facing us, drawn like the cat: big upright ears (dark outside,
  # pinkish inside), a tan face with crisp markings (black snout, a dark stripe up the forehead, tan eyebrow
  # spots, pale cheeks), brown eyes, a pear-shaped body with a pale tan chest, the black saddle wrapping round
  # its shoulders like a cape, and two round haunches. The tongue comes out when it is excited.
  def dog_layer(hy, blinking, happy, tongue)
    s = @as
    hx = @dx
    eye_y = hy - 0.4 * s
    eye_dx = 1.75 * s
    stroke = [0.17 * s, 0.55].max
    line = [0.11 * s, 0.6].max
    cv = {}
    paint(cv, hx - 8 * s, hy - 8 * s, hx + 8 * s, @fy + 1, crayon: true) do |px, py|
      sx = px - hx
      ax = sx.abs
      core = smin(sd_ell(ax, py - hy, 4.2 * s, 3.6 * s), sd_ell(ax, py - (hy + 2.1 * s), 2.3 * s, 1.9 * s), 0.8 * s)
      ear, = sd_taper(ax, py, 2.5 * s, hy - 2.2 * s, 3.7 * s, hy - 6.9 * s, 1.75 * s, 0.3 * s)
      head = smin(core, ear, 0.5 * s)
      chest = sd_ell(ax, py - (@fy - 5.4 * s), 4.3 * s, 4.2 * s)
      hips = sd_ell(ax - 2.6 * s, py - (@fy - 2.2 * s), 2.9 * s, 2.3 * s)
      body = smin(chest, hips, 1.2 * s)
      d = smin(head, body, 1.0 * s)
      tg = tongue ? sd_ell(sx - 0.2 * s, py - (hy + 3.3 * s), 0.65 * s, 0.95 * s) : 9e9
      d = [d, tg].min
      next if d > 1.5

      c = TAN
      if head > 0.3 * s # the body
        c = mix(c, TAN_L, cov(sd_ell(ax, py - (@fy - 5.0 * s), 2.3 * s, 3.4 * s) / (0.6 * s)) * 0.75) # pale chest
        cape = ((ax - 1.9 * s) / (1.0 * s)).clamp(0.0, 1.0) * ((@fy - 3.2 * s - py) / (1.4 * s)).clamp(0.0, 1.0)
        c = mix(c, DARKF, cape * 0.9) # the black saddle round the shoulders
        # the front edge of each haunch
        c = mix(c, DOG_L, 0.8 * cov(hips.abs - line)) if py > @fy - 3.4 * s && ax > 0.9 * s && ax < 2.6 * s && hips > -0.5 * s
      end
      # dark ears with pinkish-tan insides
      c = mix(c, DARKF, ((core - ear) / s).clamp(0.0, 1.0) * 0.85)
      inner, = sd_taper(ax, py, 2.65 * s, hy - 2.9 * s, 3.6 * s, hy - 6.2 * s, 0.85 * s, 0.1 * s)
      c = mix(c, EAR_IN, cov(inner / 1.2) * 0.85)
      # crisp face markings: pale cheeks, black snout, a dark stripe up the forehead, tan eyebrow spots
      if core < 1
        c = mix(c, TAN_L, cov(sd_ell(ax - 2.6 * s, py - (hy + 1.6 * s), 1.5 * s, 1.2 * s)) * 0.6)
        stripe, = sd_taper(sx, py, 0, hy + 1.0 * s, 0, hy - 3.0 * s, 0.85 * s, 0.3 * s)
        c = mix(c, DARKF, cov(stripe) * 0.8)
        c = mix(c, DARKF, cov(sd_ell(ax, py - (hy + 2.0 * s), 2.0 * s, 1.5 * s)) * 0.93)
        c = mix(c, TAN_L, cov(sd_ell(ax - 1.4 * s, py - (hy - 1.5 * s), 0.5 * s, 0.38 * s)) * 0.85)
      end
      c = soft_shade(c, sx / (6 * s), (py - hy) / (6 * s), 1)
      c = scale(c, 1 + (@grain[py.floor * @pw + px.floor] - 0.5) * 0.06)
      # eyes: dark rims and brown irises (the pupils are drawn per frame); ^ ^ when happy
      if happy || blinking
        arc = (Math.hypot(ax - eye_dx, py - (eye_y + (happy ? 0.45 : -0.4) * s)) - 0.6 * s).abs - stroke
        c = mix(c, EYE, cov(arc)) if happy ? py < eye_y + 0.1 * s : py > eye_y - 0.1 * s
      else
        e = sd_ell(ax - eye_dx, py - eye_y, 0.72 * s, 0.6 * s)
        if e < 1
          ex = hx + (sx < 0 ? -eye_dx : eye_dx)
          c = mix(c, EYE, cov(e))
          c = mix(c, IRIS, cov(sd_ell(px - ex, py - eye_y, 0.5 * s, 0.42 * s)))
        end
      end
      # tongue, nose, and a pale ω mouth on the black snout
      if tg < 1
        c = mix(c, TONGUE, cov(tg))
        c = mix(c, scale(TONGUE, 0.75), cov((sx - 0.2 * s).abs - 0.07 * s - 0.25)) if tg < -0.3 * s
      end
      mr = 0.5 * s
      my = hy + 1.75 * s
      c = mix(c, mix(TAN, DARKF, 0.35), cov((Math.hypot(ax - mr, py - my) - mr).abs - stroke * 0.8)) if py > my && tg > 0
      nose = sd_ell(sx, py - (hy + 1.2 * s), 0.95 * s, 0.62 * s)
      c = mix(c, NOSE, cov(nose))
      c = mix(c, mix(NOSE, WHITE, 0.55), cov(sd_ell(sx + 0.3 * s, py - hy - 1.0 * s, 0.3 * s, 0.13 * s) - 0.2)) if nose < 0
      [d, c]
    end
    flatten(cv)
  end

  # the two front paws; the one nearer the middle reaches out along the rug toward the ball
  def dog_paws(push)
    s = @as
    cv = {}
    [-1, 1].each do |side|
      ex = @dx + side * 1.65 * s + (side > 0 ? push * 2.4 * s : 0)
      ey = @fy - 0.6 * s - (side > 0 ? Math.sin(Math::PI * push) * 0.5 * s : 0)
      reaching = side > 0 && push > 0.05
      paint(cv, ex - 3.5 * s, @fy - 5 * s, ex + 2 * s, @fy + s, crayon: true) do |px, py|
        d = sd_ell(px - ex, py - ey, 1.4 * s, 0.9 * s)
        if reaching # the leg stretches out from the chest
          leg, = sd_taper(px, py, @dx + 1.65 * s, @fy - 3.4 * s, ex, ey, 1.0 * s, 0.9 * s)
          d = smin(d, leg, 0.4 * s)
        end
        next if d > 1.5
        c = soft_shade(mix(TAN, TAN_L, 0.45), (px - ex) / (2 * s), (py - ey) / (2 * s), 1)
        [-0.42, 0.42].each { |t| c = mix(c, scale(TAN, 0.65), 0.7 * cov((px - ex - t * s).abs - 0.09 * s)) if py > ey + 0.05 * s && (px - ex).abs < 1.1 * s }
        [d, c]
      end
    end
    flatten(cv)
  end

  # a Santa hat between the tall ears, its tip flopping over to the right with a pompom that bounces on the beat
  def santa_hat(hx, hy, nod)
    s = @as
    cv = {}
    b0 = [hx - 2.3 * s, hy - 2.9 * s]
    b1 = [hx + 2.4 * s, hy - 3.25 * s]
    elbow = [hx + 3.4 * s, hy - 5.9 * s]
    tip = [hx + 4.6 * s, hy - 3.4 * s + nod * 0.7 * s]
    paint(cv, hx - 3.5 * s, hy - 8 * s, tip[0] + 2 * s, tip[1] + 2 * s, crayon: true) do |px, py|
      dome = sd_ell(px - hx, py - (hy - 4.6 * s), 2.45 * s, 1.85 * s)
      dome = [dome, py - (b0[1] + (b1[1] - b0[1]) * (px - b0[0]) / (b1[0] - b0[0]))].max # nothing below the brim
      t1, = sd_taper(px, py, hx + 0.9 * s, hy - 5.9 * s, elbow[0], elbow[1], 1.15 * s, 0.75 * s)
      t2, = sd_taper(px, py, elbow[0], elbow[1], tip[0], tip[1], 0.75 * s, 0.42 * s)
      d = smin(smin(dome, t1, 0.7 * s), t2, 0.4 * s)
      next if d > 1.5
      nap = vnoise(px / (0.5 * s), py / (0.5 * s))
      [d, scale(soft_shade(HAT, (px - hx) / (4 * s), (py - hy + 4 * s) / (4 * s), 1), 0.94 + 0.1 * nap)]
    end
    paint(cv, b0[0] - 2 * s, b1[1] - 2 * s, b1[0] + 2 * s, b0[1] + 2 * s, crayon: true) do |px, py|
      d, t = sd_taper(px, py, b0[0], b0[1], b1[0], b1[1], 0.85 * s, 0.85 * s)
      d += (vnoise(px / (0.35 * s), py / (0.35 * s)) - 0.5) * 0.45 * s
      next if d > 1.5
      [d, scale(soft_shade(FLUFF, t - 0.5, -0.3, 1), 0.93 + 0.1 * vnoise(px / (0.3 * s), py / (0.3 * s)))]
    end
    fluff(cv, tip[0], tip[1] + 0.5 * s, 0.95 * s, 0.9 * s)
    flatten(cv)
  end

  # a fuzzy white ball: the edge wobbles with noise so it reads as fur, not a hard ellipse
  def fluff(cv, cx, cy, rx, ry)
    s = @as
    paint(cv, cx - rx - 2, cy - ry - 2, cx + rx + 2, cy + ry + 2, crayon: true) do |px, py|
      fuzz = (vnoise(px / (0.35 * s), py / (0.35 * s)) - 0.5) * 0.6 * s
      d = sd_ell(px - cx, py - cy, rx, ry) + fuzz
      [d, scale(soft_shade(FLUFF, (px - cx) / rx, (py - cy) / ry, 1), 0.94 + 0.1 * vnoise(px / (0.3 * s), py / (0.3 * s)))]
    end
  end

  def cat(pix)
    s = @as
    bob = (@nod * 6).round / 6.0
    breath = Math.sin(@tick * 0.05 + 1.3).round
    blinking = @tick >= @cat_blink_at && @tick < @cat_blink_at + 4
    happy = @cat_happy > 0.35
    hy = @fy - 8.6 * s + bob * 0.45 * s + breath * 0.08 * s
    look = look_at_ball(@catx)
    sway = (Math.sin(@tick * 0.045) * 10).round / 10.0
    r = (reach(:cat) * 8).round / 8.0
    composite(pix, layer([:cat_tail, sway]) { cat_tail(sway) })
    composite(pix, layer([:cat, bob, breath, blinking, happy, r > 0]) { cat_layer(hy, blinking, happy, r > 0) })
    unless blinking || happy # slit pupils follow the ball
      [-1, 1].each do |side|
        ex = @catx + side * 1.25 * s
        ey = hy + 0.1 * s
        fill_ell(pix, ex + look * 0.3 * s, ey + 0.05 * s, 0.24 * s, 0.72 * s, EYE)
        fill_ell(pix, ex + 0.25 * s, ey - 0.35 * s, 0.15 * s + 0.1, 0.15 * s + 0.1, WHITE, 0.9)
      end
    end
    composite(pix, layer([:cat_arm, r, bob, breath]) { cat_arm(hy, r) }) if r > 0
    glow(pix, @catx, hy + 3.0 * s, 1.6 * s, GOLD, 0.2 + 0.5 * @pulse) # the bell glints on the beat
  end

  # a long tail curling up on the right of the cat, the tip swaying
  def cat_tail(sway)
    s = @as
    cx = @catx
    p0 = [cx + 2.0 * s, @fy - 0.6 * s]
    p1 = [cx + 4.4 * s, @fy - 2.2 * s]
    p2 = [cx + 4.3 * s + sway * 1.2 * s, @fy - 6.4 * s]
    cv = {}
    paint(cv, cx, p2[1] - 2 * s, cx + 7 * s, @fy + s, crayon: true, line: CAT_L) do |px, py|
      a, = sd_taper(px, py, p0[0], p0[1], p1[0], p1[1], 0.75 * s, 0.6 * s)
      b, t = sd_taper(px, py, p1[0], p1[1], p2[0], p2[1], 0.6 * s, 0.5 * s)
      d = smin(a, b, 0.6 * s)
      next if d > 1.5
      [d, cat_shade(CAT, 0.6, -0.2 - 0.3 * t, 0.6)]
    end
    flatten(cv)
  end

  # A small black cat sitting on the rug: round head with pointed ears, big yellow-green eyes with slit pupils
  # following the ball, a tiny pink nose, white whiskers, a red collar with a gold bell. Its fur is near black,
  # so it reads by its rim lights: warm from the tree on its left, cool on its right.
  def cat_layer(hy, blinking, happy, reaching)
    s = @as
    cx = @catx
    eye_dx = 1.25 * s
    eye_y = hy + 0.1 * s
    cv = {}
    paint(cv, cx - 4 * s, hy - 5 * s, cx + 4 * s, @fy + s, crayon: true, line: CAT_L) do |px, py|
      sx = px - cx
      ax = sx.abs
      head = sd_ell(sx, py - hy, 3.1 * s, 2.6 * s)
      ear, = sd_taper(ax, py, 1.85 * s, hy - 1.4 * s, 2.55 * s, hy - 4.3 * s, 1.05 * s, 0.15 * s)
      head = smin(head, ear, 0.4 * s)
      body = sd_ell(sx, py - (@fy - 3.2 * s), 3.1 * s, 3.5 * s)
      d = smin(head, body, 0.8 * s)
      next if d > 1.5

      w = (0.5 + 0.5 * (body - head) / (0.8 * s)).clamp(0.0, 1.0)
      nx = sx / (3.0 * s)
      ny = (py - hy) / (2.6 * s) * w + (py - @fy + 3.2 * s) / (3.5 * s) * (1 - w)
      inner, = sd_taper(ax, py, 1.95 * s, hy - 1.8 * s, 2.5 * s, hy - 3.8 * s, 0.55 * s, 0.05 * s)
      c = mix(CAT, PINK, cov(inner / 1.2) * 0.35)
      c = cat_shade(c, nx, ny, 1.0)
      # red collar with a gold bell
      cy = hy + 2.25 * s + 0.35 * s * (sx / (2.6 * s))**2
      c = mix(c, soft_shade(RED, -nx, 0, 1), cov((py - cy).abs - 0.38 * s)) if (py - cy).abs < 0.5 * s && ax < 2.8 * s
      bell = Math.hypot(sx, py - (hy + 3.0 * s)) - 0.6 * s
      if bell < 1
        c = mix(c, scale(GOLD, 0.95 + 0.25 * (-sx - (py - hy - 3.0 * s)) / s), cov(bell))
        c = mix(c, scale(GOLD, 0.45), cov((py - (hy + 3.25 * s)).abs - 0.06 * s - 0.2)) if bell < -0.2 * s
        c = mix(c, WHITE, 0.8 * cov(Math.hypot(sx + 0.22 * s, py - hy - 2.75 * s) - 0.12 * s - 0.1))
      end
      # big round eyes with slit pupils on the ball; closed and smiling when happy
      if happy || blinking
        arc = (Math.hypot(ax - eye_dx, py - (eye_y + (happy ? 0.5 : -0.4) * s)) - 0.65 * s).abs - [0.12 * s, 0.45].max
        c = mix(c, WHISK, 0.85 * cov(arc)) if happy ? py < eye_y + 0.15 * s : py > eye_y - 0.05 * s
      else
        e = sd_ell(ax - eye_dx, py - eye_y, 0.85 * s, 0.9 * s)
        if e < 1
          iris = mix(CAT_EYE, scale(CAT_EYE, 0.7), ((eye_y - py) / s + 0.5).clamp(0.0, 1.0))
          c = mix(c, iris, cov(e))
        end
      end
      # tiny pink nose and an ω mouth
      c = mix(c, PINK, cov(sd_ell(sx, py - (hy + 1.0 * s), 0.38 * s, 0.25 * s)))
      mr = 0.36 * s
      my = hy + 1.25 * s
      c = mix(c, WHISK, 0.8 * cov((Math.hypot(ax - mr, py - my) - mr).abs - [0.1 * s, 0.4].max)) if py > my
      [d, c]
    end
    # whiskers, sticking out past the face
    [-1, 1].each do |side|
      [[1.0, 0.65], [1.35, 1.55]].each do |y0, y1|
        ax0 = cx + side * 1.5 * s
        ax1 = cx + side * 4.1 * s
        paint(cv, [ax0, ax1].min - 1, hy, [ax0, ax1].max + 1, hy + 2.5 * s, outline: false) do |px, py|
          d, = sd_taper(px, py, ax0, hy + y0 * s, ax1, hy + y1 * s, 0.25, 0.15)
          [d, WHISK]
        end
      end
    end
    # front paws (the left one is out batting the ball while reaching)
    [-1, 1].each do |side|
      next if side < 0 && reaching
      px0 = cx + side * 1.05 * s
      py0 = @fy - 0.3 * s
      paint(cv, px0 - 1.5 * s, py0 - s, px0 + 1.5 * s, py0 + s, crayon: true, line: CAT_L) do |px, py|
        [sd_ell(px - px0, py - py0, 0.95 * s, 0.6 * s), cat_shade(CAT, (px - px0) / s, -0.5, 1.0)]
      end
    end
    flatten(cv)
  end

  # the cat's left paw reaching out along the rug to bat (or stop) the ball
  def cat_arm(hy, r)
    s = @as
    sx = @catx - 1.3 * s
    sy = hy + 3.0 * s
    rest = [@catx - 1.05 * s, @fy - 0.3 * s]
    target = [@bcat + @br + 0.5 * s, @fy - 1.2 * s]
    ex = rest[0] + (target[0] - rest[0]) * r
    ey = rest[1] + (target[1] - rest[1]) * r - Math.sin(Math::PI * r) * 0.8 * s
    cv = {}
    paint(cv, [sx, ex].min - 2 * s, [sy, ey].min - 2 * s, [sx, ex].max + 2 * s, [sy, ey].max + 2 * s, crayon: true, line: CAT_L) do |px, py|
      arm, = sd_taper(px, py, sx, sy, ex, ey, 0.85 * s, 0.75 * s)
      paw = Math.hypot(px - ex, py - ey) - 0.9 * s
      d = smin(arm, paw, 0.4 * s)
      next if d > 1.5
      c = cat_shade(CAT, (px - ex) / s * 0.5, (py - ey) / s * 0.5, 1.0)
      c = mix(c, PINK, 0.8 * cov(Math.hypot(px - ex + 0.1 * s, py - ey + 0.1 * s) - 0.36 * s)) if r > 0.5 # toe bean
      [d, c]
    end
    flatten(cv)
  end

  # near-black fur: mostly flat, with a soft sheen on top and rim lights on the edges (warm toward the tree)
  def cat_shade(c, nx, ny, k)
    q = (nx * nx + ny * ny).clamp(0.0, 1.0)
    rim = q**2.5 * k
    warm = nx < 0 ? rim * -nx * 0.5 : 0.0
    cool = nx > 0 ? rim * nx * 0.35 : 0.0
    sheen = ny < -0.3 && nx > -0.2 ? (-ny - 0.3) * 0.12 : 0.0
    [c[0] + WARM[0] * warm + COOL[0] * cool + 160 * sheen, c[1] + WARM[1] * warm * 0.8 + COOL[1] * cool + 160 * sheen,
     c[2] + WARM[2] * warm * 0.5 + COOL[2] * cool + 170 * sheen]
  end

  # ---------- shading ----------

  # soft "clay" shading for a surface whose normal is (nx, ny, sqrt(1 - nx^2 - ny^2))
  def clay(c, nx, ny, ao)
    q = nx * nx + ny * ny
    if q > 0.97
      f = Math.sqrt(0.97 / q)
      nx *= f
      ny *= f
      q = 0.97
    end
    nz = Math.sqrt(1 - q)
    l = nx * LX + ny * LY + nz * LZ
    l = 0.0 if l < 0
    k = (0.62 + 0.48 * l) * (1 - ao)
    rim = (1 - nz)**2 * (nx < 0 ? -nx : 0) * 0.35
    [c[0] * k + WARM[0] * l * 0.05 + COOL[0] * rim, c[1] * k + WARM[1] * l * 0.05 + COOL[1] * rim,
     c[2] * k + WARM[2] * l * 0.05 + COOL[2] * rim]
  end

  # a vertical cylinder seen from the front; u = -1..1 across it
  def shade_cyl(c, u, gloss)
    u = u.clamp(-1.0, 1.0)
    mix(clay(c, u, 0.0, 0), WHITE, Math.exp(-((u - 0.45) / 0.15)**2) * gloss)
  end

  # ---------- drawing helpers (pixel coordinates) ----------

  # Paint one shape into a sparse RGBA canvas (hash: pixel index => [r, g, b, a]). The block gets the pixel
  # center and returns [signed distance in pixels, fill color] or nil; the shape gets an anti-aliased line-art
  # outline @o pixels thick unless outline: false. crayon: true draws that line in soft brown with a slightly
  # wobbly edge and an uneven, grainy density, like the crayon line of a hand-drawn sticker.
  def paint(cv, x0, y0, x1, y1, outline: true, crayon: false, line: DOG_L)
    o = crayon ? @o * 1.15 : @o
    ([y0.floor, 0].max..[y1.ceil, @clip - 1].min).each do |y|
      ([x0.floor, 0].max..[x1.ceil, @pw - 1].min).each do |x|
        r = yield(x + 0.5, y + 0.5)
        next unless r
        d, c = r
        next if d > 1.5
        i = y * @pw + x
        if crayon
          dl = d + (vnoise(x / (0.9 * @s), y / (0.9 * @s)) - 0.5) * 0.9
          over(cv, i, line, cov(dl) * (0.78 + 0.22 * @grain[i]))
          over(cv, i, c, cov(d + o))
        elsif outline
          over(cv, i, OUT, cov(d) * 0.92)
          over(cv, i, c, cov(d + o))
        else
          over(cv, i, c, cov(d))
        end
      end
    end
  end

  # gentle shading for the sticker-like animals: mostly flat, warmer and brighter toward the light; lx = +1 when
  # the light (the tree) is to the right of the shape, -1 when it is to the left
  def soft_shade(c, nx, ny, lx = 1)
    nx *= lx
    l = (0.5 + 0.5 * (nx * LX + ny * LY)).clamp(0.0, 1.0)
    k = 0.84 + 0.24 * l
    rim = nx < -0.75 ? (-nx - 0.75) * 0.5 : 0.0
    [c[0] * k + WARM[0] * l * 0.04 + COOL[0] * rim, c[1] * k + WARM[1] * l * 0.04 + COOL[1] * rim,
     c[2] * k + WARM[2] * l * 0.04 + COOL[2] * rim]
  end

  # distance to a capsule whose radius tapers from r0 at (ax, ay) to r1 at (bx, by); also returns t along it
  def sd_taper(px, py, ax, ay, bx, by, r0, r1)
    dx = bx - ax
    dy = by - ay
    t = (((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy)).clamp(0.0, 1.0)
    [Math.hypot(px - ax - t * dx, py - ay - t * dy) - (r0 + (r1 - r0) * t), t]
  end

  def over(cv, i, c, a)
    return if a <= 0.004
    e = cv[i]
    if e.nil?
      cv[i] = [c[0], c[1], c[2], a]
    elsif a >= 1
      cv[i] = [c[0], c[1], c[2], 1.0]
    else
      na = a + e[3] * (1 - a)
      f = a / na
      cv[i] = [e[0] + (c[0] - e[0]) * f, e[1] + (c[1] - e[1]) * f, e[2] + (c[2] - e[2]) * f, na]
    end
  end

  def flatten(cv) = cv.map { |i, (r, g, b, a)| [i, [r, g, b], a] }

  def composite(pix, layer)
    layer.each { |i, c, a| pix[i] = a >= 0.999 ? c : mix(pix[i], c, a) }
  end

  # a round out-of-focus light: a flat disc with a slightly brighter rim, added on top
  def bokeh(pix, cx, cy, r, c, k)
    ((cy - r - 1).floor..(cy + r + 1).ceil).each do |y|
      next if y < 0 || y >= @ph
      ((cx - r - 1).floor..(cx + r + 1).ceil).each do |x|
        next if x < 0 || x >= @pw
        d = Math.hypot(x + 0.5 - cx, y + 0.5 - cy)
        a = cov(d - r)
        next if a <= 0
        g = a * k * (0.55 + 0.35 * (d / r)**4)
        p = pix[y * @pw + x]
        pix[y * @pw + x] = [p[0] + c[0] * g, p[1] + c[1] * g, p[2] + c[2] * g]
      end
    end
  end

  # soft additive glow around (cx, cy)
  def glow(pix, cx, cy, r, c, k)
    return if k < 0.02
    ((cy - r).floor..(cy + r).ceil).each do |y|
      next if y < 0 || y >= @ph
      ((cx - r).floor..(cx + r).ceil).each do |x|
        next if x < 0 || x >= @pw
        d = Math.hypot(x + 0.5 - cx, y + 0.5 - cy) / r
        next if d >= 1
        g = k * (1 - d)**2
        p = pix[y * @pw + x]
        pix[y * @pw + x] = [p[0] + c[0] * g, p[1] + c[1] * g, p[2] + c[2] * g]
      end
    end
  end

  # blend a sub-pixel dot over its four neighbors (bilinear)
  def splat(pix, x, y, c, a)
    x -= 0.5
    y -= 0.5
    xi = x.floor
    yi = y.floor
    fx = x - xi
    fy = y - yi
    [[xi, yi, (1 - fx) * (1 - fy)], [xi + 1, yi, fx * (1 - fy)], [xi, yi + 1, (1 - fx) * fy], [xi + 1, yi + 1, fx * fy]].each do |px, py, wt|
      next if px < 0 || px >= @pw || py < 0 || py >= @ph
      pix[py * @pw + px] = mix(pix[py * @pw + px], c, a * wt)
    end
  end

  # an anti-aliased filled ellipse, blended straight into the frame
  def fill_ell(pix, cx, cy, rx, ry, c, k = 1.0)
    ((cy - ry - 1).floor..(cy + ry + 1).ceil).each do |y|
      next if y < 0 || y >= @ph
      ((cx - rx - 1).floor..(cx + rx + 1).ceil).each do |x|
        next if x < 0 || x >= @pw
        a = cov(sd_ell(x + 0.5 - cx, y + 0.5 - cy, rx, ry)) * k
        pix[y * @pw + x] = mix(pix[y * @pw + x], c, a) if a > 0
      end
    end
  end

  def shadow(pix, cx, cy, rx, ry, k)
    ((cy - ry).floor..(cy + ry).ceil).each do |y|
      ((cx - rx).floor..(cx + rx).ceil).each do |x|
        next if x < 0 || x >= @pw || y < 0 || y >= @ph
        q = Math.hypot((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry)
        next if q >= 1
        pix[y * @pw + x] = scale(pix[y * @pw + x], 1 - k * (1 - q * q))
      end
    end
  end

  def dot(pix, cx, cy, r, c)
    ((cy - r - 1).floor..(cy + r + 1).ceil).each do |y|
      ((cx - r - 1).floor..(cx + r + 1).ceil).each do |x|
        next if x < 0 || x >= @pw || y < 0 || y >= @ph
        a = cov(Math.hypot(x + 0.5 - cx, y + 0.5 - cy) - r)
        pix[y * @pw + x] = mix(pix[y * @pw + x], c, a) if a > 0
      end
    end
  end

  # separable box blur (two passes ~ gaussian) of rows y0...y1
  def blur(pix, y0, y1, r)
    2.times do
      (y0...y1).each do |y|
        row = pix[y * @pw, @pw]
        @pw.times do |x|
          a = [x - r, 0].max
          b = [x + r, @pw - 1].min
          sr = sg = sb = 0.0
          (a..b).each { |k| c = row[k]; sr += c[0]; sg += c[1]; sb += c[2] }
          n = b - a + 1
          pix[y * @pw + x] = [sr / n, sg / n, sb / n]
        end
      end
      @pw.times do |x|
        col = (y0...y1).map { |y| pix[y * @pw + x] }
        col.each_index do |j|
          a = [j - r, 0].max
          b = [j + r, col.size - 1].min
          sr = sg = sb = 0.0
          (a..b).each { |k| c = col[k]; sr += c[0]; sg += c[1]; sb += c[2] }
          n = b - a + 1
          pix[(y0 + j) * @pw + x] = [sr / n, sg / n, sb / n]
        end
      end
    end
  end

  # smooth value noise in [0, 1], tiling every 64 units
  def vnoise(x, y)
    xi = x.floor
    yi = y.floor
    fx = x - xi
    fy = y - yi
    fx = fx * fx * (3 - 2 * fx)
    fy = fy * fy * (3 - 2 * fy)
    x0 = xi & 63
    x1 = (xi + 1) & 63
    y0 = (yi & 63) * 64
    y1 = ((yi + 1) & 63) * 64
    t = @noise[y0 + x0] + (@noise[y0 + x1] - @noise[y0 + x0]) * fx
    b = @noise[y1 + x0] + (@noise[y1 + x1] - @noise[y1 + x0]) * fx
    t + (b - t) * fy
  end

  def put(pix, x, y, c)
    x = x.floor
    y = y.floor
    return if x < 0 || x >= @pw || y < 0 || y >= @clip
    pix[y * @pw + x] = c
  end

  def pix_at(pix, x, y)
    x = x.floor.clamp(0, @pw - 1)
    y = y.floor.clamp(0, @ph - 1)
    pix[y * @pw + x]
  end

  def rect(pix, x0, y0, x1, y1, color)
    (y0.round...[y1.round, y0.round + 1].max).each do |y|
      (x0.round...[x1.round, x0.round + 1].max).each { |x| put(pix, x, y, color) }
    end
  end

  # approximate signed distance (pixels) to an ellipse / superellipse centered at the origin
  def sd_ell(x, y, rx, ry)
    k = Math.hypot(x / rx, y / ry)
    g = Math.hypot(x / (rx * rx), y / (ry * ry))
    g < 1e-9 ? -[rx, ry].min : k * (k - 1) / g
  end

  def sd_super(x, y, rx, ry, n)
    k = ((x / rx).abs**n + (y / ry).abs**n)**(1.0 / n)
    (k - 1) * [rx, ry].min
  end

  def smin(a, b, k)
    h = (0.5 + 0.5 * (b - a) / k).clamp(0.0, 1.0)
    b + (a - b) * h - k * h * (1 - h)
  end

  # pixel coverage of a shape from its signed distance
  def cov(d) = (0.5 - d).clamp(0.0, 1.0)

  def scale(c, k) = [c[0] * k, c[1] * k, c[2] * k]
  def add(a, c, k) = [a[0] + c[0] * k, a[1] + c[1] * k, a[2] + c[2] * k]
  def mix(a, b, k) = [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k]
end
