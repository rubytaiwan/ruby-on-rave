# A row of vegetables (tomato, carrot, eggplant, broccoli, corn) on a gingham tablecloth.
# /kick  = every vegetable hops, in a wave spreading out from the screen center; the tablecloth flashes
# /snare = a random vegetable gets chopped: a white slash, the halves slide apart, then snap back
# /hat   = sparkles float up from random vegetables
# Idle: vegetables sway gently and the tablecloth slowly scrolls.
class VeggiesStyle < VJ::Style
  WHITE  = [255, 255, 255].freeze
  BLACK  = [0, 0, 0].freeze
  CLOTH  = [[0x1e, 0x17, 0x1d], [0x36, 0x1c, 0x25], [0x4e, 0x21, 0x2d]].freeze # base / one band / crossing bands
  SHADOW = [0x0e, 0x0a, 0x0e].freeze
  SPARK  = [0xff, 0xf3, 0xb0].freeze

  TOMATO   = [0xe0, 0x3b, 0x3b].freeze
  CARROT   = [0xf2, 0x8c, 0x28].freeze
  EGGPLANT = [0x7b, 0x3f, 0xa0].freeze
  FLORET   = [0x3f, 0x8f, 0x3f].freeze
  FLORET_B = [0x62, 0xb3, 0x52].freeze
  STALK    = [0xa6, 0xd0, 0x7a].freeze
  CORN     = [0xf5, 0xd0, 0x42].freeze
  LEAF     = [0x4c, 0xa8, 0x4a].freeze
  HUSK     = [0x7c, 0xbf, 0x5a].freeze
  STEM     = [0x5a, 0x7a, 0x3a].freeze

  KINDS  = %i[tomato carrot eggplant broccoli corn].freeze
  BOTTOM = 1.3 # local y of a vegetable's base (local units, y grows downward)
  JUMP   = 11  # frames in the air per hop
  FLORETS = [[-0.55, -0.45, 0.45], [0.0, -0.75, 0.5], [0.55, -0.45, 0.45],
             [-0.3, -0.1, 0.42], [0.3, -0.1, 0.42]].freeze

  Veg = Struct.new(:kind, :cx, :by, :dist, :phase, :jump_at, :jump_h, :glow, :chop, :cut)

  def initialize(*)
    @tick = 0
    @flash = 0.0
    @sparks = [] # [x, y, life, rise_speed]
    super
  end

  def setup
    @pw, @ph = VJ.pixel_grid(w, h)
    rows = @ph < 68 ? 1 : 2
    cell_h = @ph.to_f / rows
    # pixels per local unit: a vegetable is ~2.8 units tall, plus room to hop; at least ~4 across
    @s = [cell_h / 3.8, @pw / 10.0].min
    cols = [(@pw / (2.5 * @s)).floor, 1].max
    pitch = @pw.to_f / cols
    @veg = []
    rows.times do |r|
      shifted = r.odd? && cols > 1 # odd rows are shifted half a pitch, like bricks
      count = shifted ? cols - 1 : cols
      count.times do |i|
        cx = (i + (shifted ? 1.0 : 0.5)) * pitch
        by = r * cell_h + cell_h / 2 + 1.6 * @s # base line; leaves headroom above for the hop
        dist = Math.hypot(cx - @pw / 2.0, by - 1.4 * @s - @ph / 2.0) / (@pw / 2.0)
        @veg << Veg.new(KINDS[(@veg.size + r * 2) % KINDS.size], cx, by, dist, rand * 6.28, -100, 0.0, 0.0, 0.0, 0.0)
      end
    end
    @sparks.clear
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'
      @flash = [@flash + 0.6 * vel, 1.0].min
      @veg.each do |g|
        g.jump_at = @tick + (g.dist * 6).round
        g.jump_h = 0.2 + 0.25 * [vel, 1.6].min
      end
    when '/snare'
      g = @veg.select { |v| v.chop.zero? }.sample
      if g
        g.chop = 1.0
        g.cut = rand(-0.7..0.7) # normal angle; 0 = a vertical cut
      end
    when '/hat'
      (1 + vel * 1.5).to_i.times do
        g = @veg.sample or break
        @sparks << [g.cx + rand(-0.9..0.9) * @s, g.by - rand(1.2..2.6) * @s, 1.0, 0.3 + rand * 0.5]
      end
    end
  end

  def update
    @tick += 1
    @flash *= 0.88
    @veg.each do |g|
      g.chop = g.chop < 0.02 ? 0.0 : g.chop * 0.87
      g.glow = @tick == g.jump_at ? g.jump_h : g.glow * 0.85
    end
    @sparks.each { |sp| sp[1] -= sp[3]; sp[2] -= 0.035 }
    @sparks.reject! { |sp| sp[2] <= 0 }
  end

  def render
    pix = background
    @veg.each { |g| draw(pix, g) }
    @sparks.each { |sp| spark(pix, sp) }
    VJ.pixels(pix, @pw, @ph)
  end

  private

  def background
    cloth = CLOTH.map { |c| mix(c, [0x8a, 0x3a, 0x4c], @flash * 0.6) }
    cell = [(@ph / 8.0).round, 2].max
    off = (@tick * 0.24).to_i
    # only two distinct rows (with / without a horizontal band): build each once, then copy
    rows = [0, 1].map { |band_y| Array.new(@pw) { |x| cloth[band_y + (((x + off) / cell).odd? ? 1 : 0)] } }
    pix = []
    @ph.times { |y| pix.concat(rows[((y + off) / cell).odd? ? 1 : 0]) }
    pix
  end

  def draw(pix, g)
    age = @tick - g.jump_at
    lift = 0.0
    sq = 0.0 # >0 squash (landing), <0 stretch (airborne)
    if age >= 0 && age <= JUMP
      t = age.to_f / JUMP
      lift = g.jump_h * 4 * t * (1 - t)
      sq = -0.10 * Math.sin(Math::PI * t)
    elsif age > JUMP && age < JUMP + 6
      sq = 0.25 * g.jump_h * (1 - (age - JUMP) / 6.0)
    end
    sx = @s * (1 + sq)
    sy = @s * (1 - sq)
    base_y = g.by - lift * @s

    # shadow on the table, shrinking while the vegetable is in the air
    rx = 0.95 * @s * (1 - 0.6 * lift)
    ry = 0.2 * @s + 0.6
    ((g.by - ry).floor..(g.by + ry).ceil).each do |y|
      next if y < 0 || y >= @ph
      ((g.cx - rx).floor..(g.cx + rx).ceil).each do |x|
        next if x < 0 || x >= @pw
        dx = (x + 0.5 - g.cx) / rx
        dy = (y + 0.5 - g.by) / ry
        pix[y * @pw + x] = mix(pix[y * @pw + x], SHADOW, 0.7) if dx * dx + dy * dy < 1
      end
    end

    # sample the shape into a local grid, then outline wherever a neighbor is empty
    x0 = (g.cx - 1.7 * sx).floor
    x1 = (g.cx + 1.7 * sx).ceil
    y0 = (base_y - (1.7 + BOTTOM) * sy).floor
    y1 = (base_y + 0.15 * sy).ceil
    gw = x1 - x0 + 1
    gh = y1 - y0 + 1
    grid = Array.new(gw * gh)
    ang = 0.07 * Math.sin(@tick * 0.06 + g.phase) # sway, pivoting on the base
    ca = Math.cos(ang)
    sa = Math.sin(ang)
    sep = 0.45 * g.chop
    nx = Math.cos(g.cut)
    ny = Math.sin(g.cut)
    slash = g.chop > 0.7
    slash_w = 0.6 / @s + 0.03 # at least ~1 pixel wide so the line stays solid
    gh.times do |j|
      v0 = (y0 + j + 0.5 - base_y) / sy
      gw.times do |i|
        u0 = (x0 + i + 0.5 - g.cx) / sx
        u = ca * u0 + sa * v0
        v = -sa * u0 + ca * v0 + BOTTOM
        if g.chop > 0
          d = u * nx + v * ny
          if slash && d.abs < slash_w && u * u + v * v < 2.4
            grid[j * gw + i] = WHITE
            next
          end
          next if d.abs < sep # gap between the two halves
          side = d.positive? ? 1 : -1
          u -= side * sep * nx
          v -= side * sep * ny
        end
        grid[j * gw + i] = shape(g.kind, u, v)
      end
    end

    glow = g.glow
    gh.times do |j|
      y = y0 + j
      next if y < 0 || y >= @ph
      gw.times do |i|
        x = x0 + i
        next if x < 0 || x >= @pw
        k = j * gw + i
        c = grid[k] or next
        unless c.equal?(WHITE)
          edge = i.zero? || i == gw - 1 || j.zero? || j == gh - 1 ||
                 grid[k - 1].nil? || grid[k + 1].nil? || grid[k - gw].nil? || grid[k + gw].nil?
          c = mix(c, BLACK, 0.45) if edge
          c = mix(c, WHITE, glow * 0.45) if glow > 0.02
        end
        pix[y * @pw + x] = c
      end
    end
  end

  # local coords: u right, v down; the base sits at v = BOTTOM, things reach up to about v = -1.45
  def shape(kind, u, v)
    case kind
    when :tomato
      return STEM if u.abs < 0.07 && v > -1.0 && v < -0.62
      cy = (v + 0.68) / 0.5 # flattened 5-point star (the calyx)
      r = Math.hypot(u, cy)
      if r < 0.5
        a = Math.atan2(cy, u)
        return lit(LEAF, 1.0 - 0.3 * cy) if r < 0.12 + 0.36 * ((0.5 + 0.5 * Math.cos(5 * a + Math::PI / 2))**2)
      end
      dv = v - 0.3
      return nil if u * u + dv * dv >= 1.0
      hx = (u + 0.42) / 0.16
      hy = (dv + 0.38) / 0.24
      return mix(TOMATO, WHITE, 0.55) if hx * hx + hy * hy < 1
      lit(TOMATO, 1.0 - 0.22 * (u + dv))
    when :carrot
      [-0.45, 0.0, 0.45].each_with_index do |ex, n|
        return lit(LEAF, n == 1 ? 1.1 : 0.9) if seg_dist(u, v, 0.0, -0.5, ex, -1.45 + ex.abs * 0.25) < 0.12
      end
      return nil if v < -0.6 || v > BOTTOM
      hw = 0.55 * ((BOTTOM - v) / 1.9)**0.75
      return nil if u.abs > hw
      line = (v * 4).floor
      side = line.even? ? -1 : 1
      return lit(CARROT, 0.7) if (v * 4) % 1 < 0.14 && u * side > hw * 0.1 # little ridges
      lit(CARROT, 1.0 - 0.3 * u / [hw, 0.05].max)
    when :eggplant
      return STEM if seg_dist(u, v, 0.0, -0.7, 0.18, -1.35) < 0.09
      cv = (v + 0.55) / 0.28
      if (u / 0.6)**2 + cv * cv < 1 && v < -0.42 + 0.14 * Math.cos(u * 13).abs
        return lit(LEAF, 1.05 - 0.2 * u)
      end
      t = ((v + 0.2) / 0.85).clamp(0.0, 1.0)
      r = 0.5 + 0.15 * t
      return nil if Math.hypot(u, v - v.clamp(-0.2, 0.65)) >= r
      hx = (u + 0.25) / 0.1
      hy = (v - 0.25) / 0.45
      return mix(EGGPLANT, WHITE, 0.4) if hx * hx + hy * hy < 1
      lit(EGGPLANT, 1.0 - 0.3 * u / r)
    when :broccoli
      FLORETS.each do |fx, fy, fr|
        dx = u - fx
        dy = v - fy
        next if dx * dx + dy * dy >= fr * fr
        bump = Math.sin(u * 17) * Math.sin(v * 17) > 0.35
        return lit(bump ? FLORET_B : FLORET, 1.05 - 0.25 * (dx + dy) / fr)
      end
      return nil if v < -0.1 || v > BOTTOM
      hw = 0.2 + 0.08 * (v + 0.1) / 1.4
      return nil if u.abs > hw
      lit(STALK, 1.0 - 0.25 * u / hw)
    when :corn
      if v > 0.0 && v < BOTTOM
        outer = 0.72 * Math.sqrt([1 - ((v - 0.3) / 1.0)**2, 0].max)
        inner = 0.6 * (1 - v / 1.3)
        return lit(HUSK, 1.0 - 0.35 * u / [outer, 0.05].max) if u.abs < outer && u.abs > inner
      end
      ev = (v + 0.1) / 1.25
      return nil if (u / 0.55)**2 + ev * ev >= 1
      col = (u * 6 + 0.5).floor
      kx = (u * 6 + 0.5) % 1
      ky = (v * 5 + (col.odd? ? 0.5 : 0)) % 1
      k = 1.0 - 0.25 * u / 0.55
      kx < 0.16 || ky < 0.16 ? lit(CORN, 0.68 * k) : lit(CORN, k)
    end
  end

  def spark(pix, sp)
    x = sp[0].round
    y = sp[1].round
    a = sp[2].clamp(0.0, 1.0)
    pts = [[0, 0, 1.0], [1, 0, 0.8], [-1, 0, 0.8], [0, 1, 0.8], [0, -1, 0.8]]
    pts += [[2, 0, 0.5], [-2, 0, 0.5], [0, 2, 0.5], [0, -2, 0.5]] if a > 0.35
    pts.each do |dx, dy, f|
      px = x + dx
      py = y + dy
      next if px < 0 || px >= @pw || py < 0 || py >= @ph
      pix[py * @pw + px] = mix(pix[py * @pw + px], SPARK, a * f)
    end
  end

  # distance from (px, py) to the segment (ax, ay)-(bx, by)
  def seg_dist(px, py, ax, ay, bx, by)
    dx = bx - ax
    dy = by - ay
    t = (((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy)).clamp(0.0, 1.0)
    Math.hypot(px - ax - t * dx, py - ay - t * dy)
  end

  def lit(c, k)
    k = k.clamp(0.6, 1.35)
    [c[0] * k, c[1] * k, c[2] * k]
  end

  def mix(a, b, k) = [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k]
end
