# A ruby gem in 3D (octagonal crown + pavilion), flat-shaded, rotating on its vertical axis.
# /kick  = the gem turns exactly one facet step, and light runs down it from table to culet
# /snare = one random facet flashes iris
# /hat   = glints on random corners
# idle   = slow drift; shading is a fixed light, so facets brighten and fade as they turn
class GemSpinStyle < VJ::Style
  BASE  = [0x19, 0x17, 0x24].freeze
  DARK  = [0x3a, 0x10, 0x26].freeze
  LOVE  = [0xeb, 0x6f, 0x92].freeze
  GOLD  = [0xf6, 0xc1, 0x77].freeze
  IRIS  = [0xc4, 0xa7, 0xe7].freeze
  PINE  = [0x31, 0x74, 0x8f].freeze
  WHITE = [255, 255, 255].freeze

  SIDES = 8
  RT = 0.55        # table radius
  Y_TABLE = -0.6
  Y_GIRDLE = -0.2
  Y_CULET = 0.9
  CENTER_Y = 0.15
  TILT = -0.45     # tilt toward the viewer so the table is visible
  LIGHT = begin
    v = [-0.35, -0.55, 0.75]
    l = Math.sqrt(v.sum { |x| x * x })
    v.map { |x| x / l }.freeze
  end
  HALF = begin
    v = [LIGHT[0], LIGHT[1], LIGHT[2] + 1.0]
    l = Math.sqrt(v.sum { |x| x * x })
    v.map { |x| x / l }.freeze
  end
  RING_LIFE = 40

  def initialize(*)
    @tick = 0
    @theta = 0.0
    @target = 0.0
    @kicks = []  # [birth_tick, strength]
    @glints = [] # [vertex_index, strength]
    @swell = 0.0
    build_model
    @flash = Array.new(@faces.size, 0.0)
    @pulse = Array.new(@faces.size, 0.0)
    super
  end

  def setup
    @pw, @ph = VJ.pixel_grid(w, h)
    @sc = [@pw / 2.4, @ph / 2.2].min * 0.95
    @cx = @pw / 2.0
    @cy = @ph / 2.0
    @ids = Array.new(@pw * @ph, -1)
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'
      @kicks << [@tick, [vel, 1.0].min]
      @target += 2 * Math::PI / SIDES
    when '/snare'
      @flash[rand(@faces.size)] = 1.0
    when '/hat'
      (2 + 2 * vel).to_i.times { @glints << [rand(@verts.size), 1.0] }
    end
  end

  def update
    @tick += 1
    @target += 0.004
    @theta += (@target - @theta) * 0.3
    @kicks.reject! { |b, _| @tick - b > RING_LIFE }
    @swell = 0.0
    @pulse.fill(0.0)
    @kicks.each do |b, s|
      age = @tick - b
      fade = Math.exp(-age * 0.06)
      @swell += s * Math.exp(-age * 0.25)
      @fy.each_with_index do |y, f| # light runs from the table (top) down to the culet
        z = (age * 0.07 - (y + 0.75) / 1.5) / 0.25
        @pulse[f] += s * fade * Math.exp(-z * z)
      end
    end
    @flash.map! { |v| v * 0.86 }
    @glints.each { |g| g[1] *= 0.82 }
    @glints.reject! { |g| g[1] < 0.05 }
  end

  def render
    sc = @sc * (1.0 + 0.05 * [@swell, 1.0].min)
    rot = rotate_all
    scr = rot.map { |x, y, _| [@cx + x * sc, @cy + y * sc] }

    @ids.fill(-1)
    fcol = Array.new(@faces.size)
    @faces.each_with_index do |idx, f|
      a, b, c = rot[idx[0]], rot[idx[1]], rot[idx[2]]
      n = cross(sub(b, a), sub(c, a))
      cen = [0, 1, 2].map { |k| idx.sum { |i| rot[i][k] } / idx.size }
      n = n.map(&:-@) if dot(n, cen) < 0
      len = Math.sqrt(dot(n, n))
      n = n.map { |v| v / len }
      next if n[2] <= 0.02 # facing away
      (1..idx.size - 2).each { |i| fill(scr[idx[0]], scr[idx[i]], scr[idx[i + 1]], f) }
      fcol[f] = face_color(f, n)
    end

    pix = Array.new(@pw * @ph, mix(BASE, PINE, @swell.clamp(0.0, 1.0) * 0.15))
    edges = {}.compare_by_identity
    xs = scr.map(&:first)
    ys = scr.map(&:last)
    x0 = (xs.min.floor - 1).clamp(0, @pw - 1)
    x1 = (xs.max.ceil + 1).clamp(0, @pw - 1)
    y0 = (ys.min.floor - 1).clamp(0, @ph - 1)
    y1 = (ys.max.ceil + 1).clamp(0, @ph - 1)
    (y0..y1).each do |y|
      row = y * @pw
      (x0..x1).each do |x|
        k = row + x
        id = @ids[k]
        id2 = x + 1 < @pw ? @ids[k + 1] : -1
        id3 = y + 1 < @ph ? @ids[k + @pw] : -1
        next unless id >= 0 || id2 >= 0 || id3 >= 0
        c = fcol[id >= 0 ? id : (id2 >= 0 ? id2 : id3)]
        pix[k] = id != id2 || id != id3 ? (edges[c] ||= mix(c, GOLD, 0.5)) : c # facet edge / outline
      end
    end

    @glints.each do |vi, s|
      x, y, z = rot[vi]
      next if z < 0.05 # behind the gem
      px = (@cx + x * sc).to_i
      py = (@cy + y * sc).to_i
      [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1], [2, 0], [-2, 0], [0, 2], [0, -2]].each do |dx, dy|
        qx = px + dx; qy = py + dy
        next if qx < 0 || qy < 0 || qx >= @pw || qy >= @ph
        r = dx.abs + dy.abs
        pix[qy * @pw + qx] = mix(pix[qy * @pw + qx], WHITE, r.zero? ? s : (r == 1 ? s * 0.75 : s * 0.4))
      end
    end

    VJ.pixels(pix, @pw, @ph)
  end

  private

  def build_model
    verts = []
    SIDES.times { |k| a = 2 * Math::PI * k / SIDES + Math::PI / SIDES; verts << [RT * Math.cos(a), Y_TABLE - CENTER_Y, RT * Math.sin(a)] }
    SIDES.times { |k| a = 2 * Math::PI * k / SIDES + Math::PI / SIDES; verts << [Math.cos(a), Y_GIRDLE - CENTER_Y, Math.sin(a)] }
    verts << [0.0, Y_CULET - CENTER_Y, 0.0]
    faces = [(0...SIDES).to_a] # table
    SIDES.times { |k| n = (k + 1) % SIDES; faces << [k, n, SIDES + n, SIDES + k] } # crown
    SIDES.times { |k| n = (k + 1) % SIDES; faces << [SIDES + k, SIDES + n, 2 * SIDES] } # pavilion
    @verts = verts
    @faces = faces
    @fy = faces.map { |f| f.sum { |i| verts[i][1] } / f.size } # face centroid height (gem centered at 0)
    @tint = faces.each_index.map { |i| ((i * 37) % 11) / 11.0 * 0.14 - 0.07 } # fixed per-facet variation
  end

  def rotate_all
    ct = Math.cos(@theta); st = Math.sin(@theta)
    cp = Math.cos(TILT); sp = Math.sin(TILT)
    @verts.map do |x, y, z|
      x1 = x * ct + z * st
      z1 = -x * st + z * ct
      [x1, y * cp - z1 * sp, y * sp + z1 * cp]
    end
  end

  def face_color(f, n)
    shade = (0.22 + 0.78 * [dot(n, LIGHT), 0.0].max + @tint[f]).clamp(0.0, 1.0)
    spec = [dot(n, HALF), 0.0].max**28
    c = mix(DARK, LOVE, shade)
    c = mix(c, WHITE, [spec * 0.8, 1.0].min)
    c = mix(c, WHITE, [@pulse[f], 1.0].min * 0.55)
    mix(c, IRIS, [@flash[f], 1.0].min * 0.85)
  end

  # rasterize one projected triangle into @ids (convex solid: front faces never overlap)
  def fill(p0, p1, p2, id)
    x0, y0 = p0; x1, y1 = p1; x2, y2 = p2
    area = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
    return if area.abs < 1e-9
    minx = [x0, x1, x2].min.floor.clamp(0, @pw - 1)
    maxx = [x0, x1, x2].max.ceil.clamp(0, @pw - 1)
    miny = [y0, y1, y2].min.floor.clamp(0, @ph - 1)
    maxy = [y0, y1, y2].max.ceil.clamp(0, @ph - 1)
    (miny..maxy).each do |y|
      py = y + 0.5
      (minx..maxx).each do |x|
        px = x + 0.5
        w0 = ((x1 - px) * (y2 - py) - (x2 - px) * (y1 - py)) / area
        w1 = ((x2 - px) * (y0 - py) - (x0 - px) * (y2 - py)) / area
        @ids[y * @pw + x] = id if w0 >= 0 && w1 >= 0 && w0 + w1 <= 1
      end
    end
  end

  def sub(a, b) = [a[0] - b[0], a[1] - b[1], a[2] - b[2]]
  def dot(a, b) = a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
  def cross(a, b) = [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]
  def mix(a, b, k) = [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k]
end
