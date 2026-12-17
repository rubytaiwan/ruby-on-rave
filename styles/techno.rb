# Berlin warehouse techno at 4 a.m.: one-point view down a long concrete bunker tunnel. Rows of red (and a few
# white) light tubes run across the ceiling and up the walls toward a glowing far end, thick haze drifts through
# the light, and a crowd of dark silhouettes (heads, shoulders, a few raised hands) fills the floor, seen from
# behind, receding into the fog. Green (and some white) lasers hang in the tunnel: emitters in the far top
# corners, on the ceiling and on both walls fire beams across the haze, leaving hot dots where they hit concrete.
# The lasers are strobed: dark between hits, hard on/off cuts, never a steady beam. While on, a pattern sweeps
# (horizontal scan, tilting sheets, a fan opening and closing, an X from opposite walls, parallel beams sliding).
# /kick  = the tubes fire in a wave that runs from the far end toward the camera, the haze brightens, the crowd
#          dips on the beat; the lasers cut on for a few frames, jumping to a new pattern or position.
#          vel >= 1.5 (impact) = full white strobe, a bright ring shoots down the tunnel, every emitter fires at
#          once in a dense crossing web (then cuts out hard) and hands go up all over the floor
# /snare = a short white strobe flash and a quick bright laser burst (more white beams) in a new pattern
# /hat   = single-frame laser flickers (a random part of the beams) and tiny specks sparkle in the haze
# idle   = lasers stay dark apart from a rare brief blip, smoke drifts, the tubes breathe softly, the crowd sways
class TechnoStyle < VJ::Style
  # shade ramp: dark concrete -> red-gray haze -> pale hot glow (the base layer is an index into this)
  RAMP_STOPS = [
    [0, [3, 3, 5]], [6, [12, 11, 14]], [12, [24, 21, 25]], [20, [44, 30, 34]],
    [28, [82, 40, 46]], [36, [150, 70, 72]], [42, [215, 150, 145]], [47, [255, 232, 226]]
  ].freeze
  SMAX      = 47
  SPAD      = 14             # extra ramp rows so haze boosts never index past the end
  HAZE_S    = 19.0           # shade of fully fogged air
  RED       = [0xff, 0x16, 0x2a].freeze
  RED_HOT   = [0xff, 0xb4, 0xb0].freeze
  WHITE_BAR = [0xc8, 0xd2, 0xe0].freeze
  WHITE     = [255, 255, 255].freeze
  GREEN     = [0x3c, 0xff, 0x6e].freeze
  GREEN_HOT = [0xd4, 0xff, 0xdc].freeze
  CROWD     = [0x04, 0x03, 0x05].freeze
  RIM       = [0xe0, 0x28, 0x38].freeze
  SPECK     = [0xf0, 0xf4, 0xff].freeze
  PATTERNS  = %i[scan tilt fan cross slide].freeze
  NEAR_Z    = 0.35 # beams that come at the camera are cut at this depth
  CROWD_ROWS = [0.78, 1.0, 1.28, 1.62, 2.05].freeze # depths of the animated crowd rows (nearest first)

  Speck = Struct.new(:x, :y, :life, :green)
  Person = Struct.new(:u, :z, :top, :phase, :hand, :variant, :jit)

  def initialize(*)
    @tick = 0
    @waves = []     # [z of the wave front, amplitude]
    @shocks = []    # z of impact rings
    @specks = []
    @haze = 0.0
    @energy = 0.0
    @bounce = 0.0
    @strobe = 0.0
    @hands = 0.0
    @pattern = :scan
    @lphase = 0.0     # sweep phase of the current pattern
    @lspeed = 0.09
    @jump = 0.0       # per-pattern position offset, re-rolled on the beat
    @lon = 0          # frames the lasers stay on (hard cut when it runs out)
    @lon_now = false
    @llevel = 1.0
    @lwhite = false   # clap burst: extra white beams
    @lmask = 0xffff   # which beams show (hat flickers show only some)
    @kicks = 0
    @quiet = 0        # frames since the last event (for idle blips)
    super
  end

  def setup
    @pw, @ph = VJ.pixel_grid(w, h)
    @n = @pw * @ph
    @cx = @pw / 2.0
    @vy = @ph * 0.36                  # vanishing point row
    @f = @ph * 0.62                   # focal length in pixels
    @hc = 1.0                         # ceiling height above the eye
    @hf = 1.9                         # floor depth below the eye
    @a = @hc * (@pw * 0.33) / @vy     # tunnel half-width: the ceiling corners reach the top at 0.33 pw off center
    @zmax = 11.0
    @z0 = 1.15                        # first light tube
    @dz = 0.9                         # tube spacing
    @nb = ((@zmax - 0.6 - @z0) / @dz).floor + 1
    @sx = @cx
    @sy = @vy - [@f * 0.12 / @zmax, 1.0].max # center of the far-end glow
    @qcache = {}
    @buf = Array.new(@n)
    build_palettes
    build_tunnel
    build_smoke
    build_crowd
    @lz = Array.new(9) { {}.compare_by_identity }  # laser blends, per level, keyed by the color underneath
    @lzw = Array.new(9) { {}.compare_by_identity }
    @hot = Array.new(9) { {}.compare_by_identity }
    @inten = Array.new(2 * @nb + 1, 0)
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'
      @waves << [@zmax + 0.5, [vel, 1.0].min]
      @haze = [@haze + 0.7 * vel, 1.6].min
      @energy = [@energy + 0.2 * vel, 1.0].min
      @bounce = 1.0
      if vel >= 1.5
        @strobe = 2.0 # halved by the next update: renders as a full white frame
        @shocks << @zmax
        @hands = 1.0
        @energy = 1.0
        laser_on(10, 1.0, :impact)
      else
        @kicks += 1
        # every other kick a new pattern, otherwise the same pattern jumps to a new position
        laser_on(4, 1.0, @kicks.odd? || @pattern == :impact ? next_pattern : nil)
        @jump = rand(-1.0..1.0) unless @kicks.odd?
      end
    when '/snare'
      @strobe = [@strobe, 0.9 * vel].max
      laser_on(3, 1.0, next_pattern, white: true) unless @pattern == :impact && @lon > 0
    when '/hat'
      laser_on(1, 0.6, nil, mask: rand(1 << 16) | rand(1 << 16)) if @lon <= 0
      (3 + 6 * vel).to_i.times do
        @specks << Speck.new(rand * @pw, @vy + (rand - 0.65) * @ph * 0.75, rand(0.6..1.0), rand < 0.3)
      end
    end
  end

  def update
    @tick += 1
    @haze *= 0.9
    @energy *= 0.992
    @bounce *= 0.72
    @strobe = @strobe < 0.05 ? 0.0 : @strobe * 0.5
    @hands *= 0.988
    @lphase += @lspeed
    @quiet += 1
    laser_on(2, 0.45, nil, mask: rand(1 << 16), event: false) if @lon <= 0 && @quiet > 60 && rand < 0.012 # idle blip
    @lon_now = @lon > 0
    @lon -= 1 if @lon > 0
    @waves.each { |wv| wv[0] -= @zmax / 7.0 }
    @waves.reject! { |wv| wv[0] < -2.0 }
    @shocks.map! { |z| z - [z * 0.13, 0.12].max }
    @shocks.reject! { |z| z < 0.45 }
    @specks.each { |s| s.life *= 0.82; s.y -= 0.15 }
    @specks.reject! { |s| s.life < 0.06 }
    @specks.shift while @specks.size > 120
    update_lights
  end

  def render
    pix = @buf
    draw_base(pix)
    @shocks.each { |z| draw_shock(pix, z) }
    draw_lasers(pix)
    @specks.each { |s| draw_speck(pix, s) }
    draw_strobe(pix) if @strobe > 0.05
    draw_crowd(pix)
    VJ.pixels(pix, @pw, @ph)
  end

  private

  # --- palettes: for every shade, 16 light levels toward red (row set 0) or toward white (row set 1) ---

  def build_palettes
    @sr = SMAX + SPAD + 1
    ramp = Array.new(@sr) do |s|
      s = [s, SMAX].min
      i = RAMP_STOPS.rindex { |k, _| k <= s }
      i = RAMP_STOPS.size - 2 if i >= RAMP_STOPS.size - 1
      (s0, c0), (s1, c1) = RAMP_STOPS[i], RAMP_STOPS[i + 1]
      mix(c0, c1, (s - s0).to_f / (s1 - s0))
    end
    @ramp = ramp.map { |c| q(c) }
    @pals = []
    [[RED, RED_HOT], [WHITE_BAR, WHITE]].each do |col, hot|
      ramp.each do |base|
        @pals << Array.new(16) do |l|
          t = l / 15.0
          c = t < 0.68 ? mix(base, col, (t / 0.68)**1.3 * 0.95) : mix(mix(base, col, 0.95), hot, (t - 0.68) / 0.32 * 0.85)
          q(c)
        end.freeze
      end
    end
  end

  # --- tunnel: per pixel, the surface it sees, a base shade, the nearest light tube and how much it glows ---

  def build_tunnel
    @sp = Array.new(@n, 0)   # palette row (shade + palette set offset)
    @fw = Array.new(@n, 0)   # haze class 0..3 (how much the drifting smoke / kick haze shows here)
    @bk = Array.new(@n, 2 * @nb) # light tube index (2 * nb = none)
    @wt = Array.new(@n, 0)   # glow weight 0..15
    @bar_z = Array.new(2 * @nb + 1, 99.0)
    @bar_white = Array.new(2 * @nb + 1, false)
    @nb.times do |k|
      @bar_z[k] = @z0 + k * @dz
      @bar_z[@nb + k] = @z0 + (k + 0.5) * @dz
      @bar_white[k] = k % 4 == 2
    end
    glow_r = [@pw, @ph * 1.6].min * 0.13
    i = 0
    @ph.times do |y|
      dy = y + 0.5 - @vy
      @pw.times do |x|
        dx = x + 0.5 - @cx
        zc = dy < 0 ? @f * @hc / -dy : 1e9
        zw = dx.abs > 1e-6 ? @f * @a / dx.abs : 1e9
        zf = dy > 0 ? @f * @hf / dy : 1e9
        z = [zc, zw, zf].min
        surf = z == zc ? :ceil : (z == zw ? :wall : :floor)
        if z > @zmax
          z = @zmax
          surf = :back
        end
        s, k, wgt, white = surface(surf, x, y, dx, dy, z)
        fog = 1 - Math.exp(-z / 4.2)
        s = s + (HAZE_S - s) * fog
        # the far end glows: a soft hot bloom around its center, spread a little wider sideways
        d = Math.hypot((x + 0.5 - @sx) * 0.8, y + 0.5 - @sy) / glow_r
        s += 24 * Math.exp(-d * d) + 7 * Math.exp(-d * 0.9)
        s += hash01(x, y) * 1.4 - 0.7 # concrete grain
        s = s.round.clamp(0, SMAX)
        @sp[i] = s + (white ? @sr : 0)
        @fw[i] = [((fog * 2.6) + (d < 1.6 ? 1 : 0)).to_i, 3].min
        @bk[i] = k
        @wt[i] = wgt
        i += 1
      end
    end
  end

  # base shade, tube index, glow weight and white-tube flag for one surface pixel
  def surface(surf, x, _y, dx, dy, z)
    none = 2 * @nb
    case surf
    when :ceil
      u = dx * z / @f
      s = 8.0
      s -= 3 if ((z * 2.2) % 1.0) < 0.06 * z / 2 + 0.03            # transverse slab seams
      s -= 2.5 if ((u.abs - @a * 0.55).abs * @f / z) < 0.6          # long seams beside the tube rows
      s -= 2 if (u.abs - @a).abs * @f / z < 1.2                     # shadowed corner
      k = ((z - @z0) / @dz).round
      return [s, none, 0, false] if k < 0 || k >= @nb
      d = (z - @bar_z[k]).abs
      ds = d * @f * @hc / (z * z)                                   # distance to the tube in screen pixels
      du = [u.abs - @a * 0.42, 0.0].max
      tube = du.zero? && ds < [0.06 * @f * @hc / (z * z), 0.55].max
      dd = Math.hypot(d, du)
      wgt = tube ? 15 : (10.0 * Math.exp(-(dd / 0.3)**2) + 3.0 * Math.exp(-dd / 0.5)).round
      [s, k, wgt, @bar_white[k]]
    when :wall
      v = dy * z / @f
      s = 6.5
      s -= 2.5 if ((v + 4) % 0.55) * @f / z < 0.7                  # horizontal formwork lines
      s += 1.5 if (v + 0.95).abs * @f / z < 1.0                     # cable tray ledge catching light
      s -= 2 if (v + @hc).abs * @f / z < 1.2
      k = ((z - @z0 - @dz * 0.5) / @dz).round
      return [s, none, 0, false] if k < 0 || k >= @nb
      d = (z - @bar_z[@nb + k]).abs
      ds = d * @f * @a / (z * z)
      dv = v < -0.82 ? -0.82 - v : (v > 0.05 ? v - 0.05 : 0.0)
      tube = dv.zero? && ds < [0.05 * @f * @a / (z * z), 0.55].max
      dd = Math.hypot(d, dv)
      wgt = tube ? 15 : (9.0 * Math.exp(-(dd / 0.26)**2) + 2.4 * Math.exp(-dd / 0.45)).round
      [s, @nb + k, wgt, false]
    when :floor
      [2.0, none, 0, false]
    else # back wall: dark, with a lit doorway that the bloom fills
      bw = @f * @a / @zmax
      inside = dx.abs < bw * 0.42 && dy > -@f * @hc * 0.55 / @zmax
      [inside ? 30.0 : 9.0, none, 0, false]
    end
  end

  # tileable drifting smoke texture: levels 0..3, stored twice as wide so a scroll offset never wraps
  def build_smoke
    rng = Random.new(41)
    cells = []
    [[18, 0.65], [7, 0.35]].each do |cell, amp|
      cw = [(@pw / cell.to_f).round, 2].max
      chh = (@ph / cell.to_f).ceil + 2
      grid = Array.new(chh) { Array.new(cw) { rng.rand } }
      cells << [grid, cw, @pw.to_f / cw, amp]
    end
    @smoke = Array.new(@ph * @pw * 2, 0)
    @ph.times do |y|
      @pw.times do |x|
        v = 0.0
        cells.each do |grid, cw, step, amp|
          gx = x / step
          gy = y / (step * 1.6) # stretched sideways: smoke hangs in layers
          x0 = gx.floor
          y0 = gy.floor
          tx = smooth(gx - x0)
          ty = smooth(gy - y0)
          r0 = grid[y0]
          r1 = grid[y0 + 1]
          a = r0[x0 % cw] + (r0[(x0 + 1) % cw] - r0[x0 % cw]) * tx
          b = r1[x0 % cw] + (r1[(x0 + 1) % cw] - r1[x0 % cw]) * tx
          v += (a + (b - a) * ty) * amp
        end
        lvl = ((v - 0.42) * 9).clamp(0.0, 3.0).to_i
        @smoke[y * @pw * 2 + x] = lvl
        @smoke[y * @pw * 2 + x + @pw] = lvl
      end
    end
  end

  def smooth(t) = t * t * (3 - 2 * t)

  # --- lights: breathing + kick waves + impact rings -> integer intensity 0..16 per tube ---

  def update_lights
    t = @tick
    (2 * @nb).times do |j|
      z = @bar_z[j]
      v = 0.2 + 0.12 * (0.5 + 0.5 * Math.sin(t * 0.055 - z * 0.75)) + 0.32 * @energy
      @waves.each do |wz, amp|
        e = (z - wz) / 1.1
        v += amp * (e > 0 ? 0.55 * Math.exp(-e * 0.9) : Math.exp(-e * e * 2.0)) * 0.95
      end
      @shocks.each { |sz| v += 1.2 * Math.exp(-((z - sz) / 0.8)**2) }
      v += @strobe * 0.6
      @inten[j] = (v.clamp(0.0, 1.0) * 16).round
    end
    @inten[2 * @nb] = 0
    # haze: add[fw * 4 + smoke] shade steps
    hb = @haze * 4.5 + 0.4 * Math.sin(t * 0.03)
    @add = Array.new(16) do |n|
      fw = n / 4
      sm = n % 4
      (sm * [0.6, 1.3, 2.1, 2.8][fw] + hb * [0.4, 1.0, 1.8, 3.0][fw]).round.clamp(0, SPAD)
    end
  end

  # --- base layer: one tight loop, palette lookups only ---

  def draw_base(pix)
    pals = @pals
    sp = @sp
    fw = @fw
    bk = @bk
    wt = @wt
    inten = @inten
    add = @add
    smoke = @smoke
    pw = @pw
    pw2 = pw * 2
    off = (@tick * 0.35).to_i % pw
    off2 = (pw - (@tick * 0.2).to_i % pw) % pw # lower rows drift the other way
    split = (@vy + @ph * 0.1).to_i
    i = 0
    y = 0
    while y < @ph
      j = y * pw2 + (y < split ? off : off2)
      x = 0
      while x < pw
        l = (wt[i] * inten[bk[i]]) >> 4
        pix[i] = pals[sp[i] + add[(fw[i] << 2) + smoke[j]]][l > 15 ? 15 : l]
        i += 1
        j += 1
        x += 1
      end
      y += 1
    end
  end

  # --- impact ring: the tunnel's cross-section outline, flying toward the camera ---

  def draw_shock(pix, z)
    x0 = @cx - @f * @a / z
    x1 = @cx + @f * @a / z
    y0 = @vy - @f * @hc / z
    y1 = @vy + @f * @hf / z
    th = [@f * 0.07 / z, 1.0].max
    fade = (z / @zmax).clamp(0.2, 1.0)**0.3
    (-2..(th.ceil + 2)).each do |o|
      a = o < 0 || o > th ? 0.35 * fade : fade
      col = o < 0 || o > th ? RED : (o < th * 0.5 ? WHITE : RED_HOT)
      hline(pix, x0 - o, x1 + o, y0 - o, col, a)
      hline(pix, x0 - o, x1 + o, y1 + o, col, a)
      vline(pix, x0 - o, y0 - o, y1 + o, col, a)
      vline(pix, x1 + o, y0 - o, y1 + o, col, a)
    end
  end

  def hline(pix, x0, x1, y, col, a)
    y = y.round
    return if y < 0 || y >= @ph
    ([x0.round, 0].max..[x1.round, @pw - 1].min).each { |x| k = y * @pw + x; pix[k] = q(mix(pix[k], col, a)) }
  end

  def vline(pix, x, y0, y1, col, a)
    x = x.round
    return if x < 0 || x >= @pw
    ([y0.round, 0].max..[y1.round, @ph - 1].min).each { |y| k = y * @pw + x; pix[k] = q(mix(pix[k], col, a)) }
  end

  # --- lasers: strobed beams from emitters around the tunnel, in 3D, projected; patterns sweep, never spin ---

  def laser_on(frames, level, pattern, white: false, mask: 0xffff, event: true)
    @quiet = 0 if event
    @lon = frames
    @llevel = level
    @lwhite = white
    @lmask = mask
    return unless pattern
    @pattern = pattern
    @jump = rand(-1.0..1.0)
    @lphase = rand * Math::PI * 2
    @lspeed = (rand < 0.5 ? 1 : -1) * rand(0.07..0.13)
  end

  def next_pattern
    (PATTERNS - [@pattern]).sample
  end

  # beams for a pattern: [origin, direction, white?]; s and c sweep between -1 and 1
  def laser_beams(pattern)
    a = @a
    hc = @hc
    zb = @zmax - 0.3
    s = Math.sin(@lphase)
    c = Math.cos(@lphase * 0.7)
    j = @jump
    beams = []
    aim = ->(o, tx, ty, tz, white = false) { beams << [o, [tx - o[0], ty - o[1], tz - o[2]], white] }
    case pattern
    when :scan # far top corners scan left-right across the crowd, in sync
      [-1, 1].each do |side|
        o = [side * a * 0.82, -hc * 0.86, zb]
        3.times { |k| aim.(o, (s * 1.3 + (k - 1) * 0.22) * a, 0.05 + j * 0.15 + k * 0.04, 0.8, k == 1 && side > 0) }
      end
    when :tilt # wall emitters throw flat sheets across the tunnel that tilt up and down together
      [-1, 1].each do |side|
        o = [side * (a - 0.02), -0.62, 5.0 + j]
        4.times { |k| aim.(o, -side * a, -0.75 + 0.55 * (s * 0.5 + 0.5) + k * 0.02, 1.6 + k * 0.7, k == 3) }
      end
    when :fan # ceiling emitters, each a fan that opens and closes in place, pointing down at the crowd
      [-1, 1].each do |side|
        o = [side * a * 0.45 + j * 0.2, -hc + 0.03, 3.6]
        spread = 0.08 + 0.42 * (s * 0.5 + 0.5)
        5.times { |k| aim.(o, o[0] + (k - 2) * spread * a, 0.45, 1.4 + c * 0.4, k == 2) }
      end
    when :cross # opposite walls aim at each other's side: the beams cross into an X that rocks up and down
      [-1, 1].each do |side|
        o = [side * (a - 0.02), -0.25 * side * s - 0.35, 6.5 + j * 0.8]
        2.times { |k| aim.(o, -side * a, 0.25 * side * s - 0.35 + k * 0.18 - 0.2, 2.2 + k * 0.5, k == 0 && side < 0) }
      end
    when :slide # a row of parallel beams from the far end, sliding sideways together
      d = [s * 0.18, 0.05 + c * 0.04, -1.0]
      6.times do |k|
        o = [(-0.75 + k * 0.3 + j * 0.15) * a, -hc * 0.8, zb]
        beams << [o, d, k.even? && @lwhite]
      end
    when :impact # everything at once: a dense crossing web
      %i[scan tilt fan cross slide].each { |pt| beams.concat(laser_beams(pt)) }
      [-1, 1].each do |side|
        o = [side * a * 0.82, -hc * 0.86, zb]
        4.times { |k| aim.(o, -side * (0.2 + k * 0.45) * a, -0.3 + k * 0.25, 0.9, k.odd?) }
      end
    end
    beams
  end

  def draw_lasers(pix)
    return unless @lon_now
    beams = laser_beams(@pattern)
    bright = @llevel
    beams.each_with_index do |(o, d, white), i|
      next if @lmask[i % 16].zero?
      white ||= @lwhite && i % 3 == 0
      e, hit = ray_end(o, d)
      draw_beam(pix, o, e, bright, white)
      draw_hit(pix, e, bright, white) if hit
    end
  end

  # where a ray leaves the tunnel box; hit = it lands on concrete (not passing the camera)
  def ray_end(o, d)
    t = 1e9
    hit = true
    [[0, -@a], [0, @a], [1, -@hc], [1, @hf], [2, @zmax]].each do |axis, plane|
      next if d[axis].abs < 1e-9
      tt = (plane - o[axis]) / d[axis]
      t = tt if tt > 1e-6 && tt < t
    end
    if d[2] < 0
      tn = (NEAR_Z - o[2]) / d[2]
      (t = tn; hit = false) if tn > 0 && tn < t
    end
    [[o[0] + d[0] * t, o[1] + d[1] * t, o[2] + d[2] * t], hit]
  end

  def project(p) = [@cx + @f * p[0] / p[2], @vy + @f * p[1] / p[2]]

  def draw_beam(pix, o, e, bright, white)
    x0, y0 = project(o)
    x1, y1 = project(e)
    dx = x1 - x0
    dy = y1 - y0
    # clip the segment to the screen (Liang-Barsky)
    t0 = 0.0
    t1 = 1.0
    [[-dx, x0], [dx, @pw - 1 - x0], [-dy, y0], [dy, @ph - 1 - y0]].each do |pp, qq|
      if pp.abs < 1e-9
        return if qq < 0
      else
        r = qq / pp
        if pp < 0 then t0 = r if r > t0
        else t1 = r if r < t1
        end
      end
    end
    return if t0 >= t1
    len = Math.hypot(dx, dy)
    steps = (len * (t1 - t0)).ceil
    return if steps < 1
    sx = dx / len
    sy = dy / len
    gx, gy = sy.abs > sx.abs ? [1, 0] : [0, 1] # neighbor for the haze glow beside the core
    x = x0 + dx * t0
    y = y0 + dy * t0
    pw = @pw
    steps.times do |n|
      tt = t0 + n / len
      a = bright * (1.0 - 0.45 * tt)
      lvl = (a * 8).round
      xi = x.to_i
      yi = y.to_i
      if lvl > 0 && xi >= 0 && yi >= 0 && xi < pw && yi < @ph
        k = yi * pw + xi
        pix[k] = laser_mix(pix[k], lvl, white)
        if lvl > 2 && xi + gx < pw && yi + gy < @ph
          k2 = k + gy * pw + gx
          pix[k2] = laser_mix(pix[k2], lvl / 3, false)
        end
      end
      x += sx
      y += sy
    end
  end

  # a hot dot with a small glow where a beam lands on a wall, the ceiling or the far end
  def draw_hit(pix, e, bright, white)
    x, y = project(e)
    return if x < 0 || y < 0 || x >= @pw || y >= @ph
    core = white ? WHITE : GREEN_HOT
    plot(pix, x, y, core, bright)
    r = e[2] < 3 ? 2 : 1
    (-r..r).each do |oy|
      (-r..r).each do |ox|
        next if ox.zero? && oy.zero?
        plot(pix, x + ox, y + oy, GREEN, bright * 0.5 / (ox.abs + oy.abs))
      end
    end
  end

  def laser_mix(c, lvl, white)
    h = (white ? @lzw : @lz)[lvl]
    h.clear if h.size > 4000
    h[c] ||= q(lvl >= 7 ? mix(c, white ? WHITE : GREEN_HOT, 0.75) : mix(c, white ? WHITE_BAR : GREEN, lvl / 7.0))
  end

  def draw_speck(pix, s)
    col = s.green ? GREEN : SPECK
    plot(pix, s.x, s.y, col, s.life)
    return if s.life < 0.55
    [[1, 0], [-1, 0], [0, 1], [0, -1]].each { |dx, dy| plot(pix, s.x + dx, s.y + dy, col, s.life * 0.35) }
  end

  # white strobe over everything behind the crowd, so the silhouettes stay black against it
  def draw_strobe(pix)
    lvl = (@strobe * 8).round.clamp(1, 8)
    h = @hot[lvl]
    h.clear if h.size > 5000
    k = lvl / 8.0
    @n.times { |i| c = pix[i]; pix[i] = (h[c] ||= q(mix(c, WHITE, k * 0.92))) }
  end

  # --- crowd: silhouettes seen from behind. Far rows are baked into the base layer; near rows move ---

  def build_crowd
    rng = Random.new(17)
    @sprites = {}
    # far rows, painted into the base layer far to near, tinted by the fog; head tops catch the tube light
    z = @zmax - 0.4
    while z > CROWD_ROWS.last + 0.25
      fog = 1 - Math.exp(-z / 4.2)
      shade = (1.5 + (HAZE_S - 1.5) * fog * 0.78).round
      kk = ((z - @z0) / @dz).round.clamp(0, @nb - 1)
      each_in_row(rng, z) do |pp|
        r = @f * 0.105 / z
        sx = (@cx + @f * pp.u / z).round
        sy = (@vy + @f * pp.top / z).round
        floor_y = (@vy + @f * @hf / z).ceil
        spr = sprite(r, pp.variant, floor_y - sy)
        spr[0].each do |dy, xa, xb|
          y = sy + dy
          next if y < 0 || y >= @ph
          (sx + xa..sx + xb).each do |x|
            next if x < 0 || x >= @pw
            i = y * @pw + x
            @sp[i] = shade
            @wt[i] = 0
            @fw[i] = fog > 0.7 ? 1 : 0
          end
        end
        spr[1].each do |dx, dy|
          x = sx + dx
          y = sy + dy
          next if x < 0 || x >= @pw || y < 0 || y >= @ph
          i = y * @pw + x
          @bk[i] = kk
          @wt[i] = 6
        end
      end
      z -= 0.32 + 0.06 * z
    end
    # near rows: kept as people, drawn every frame
    @people = []
    CROWD_ROWS.reverse_each { |rz| each_in_row(rng, rz) { |pp| @people << pp } }
    CROWD_ROWS.each { |rz| 4.times { |v| sprite(@f * 0.105 / rz, v, @ph) } } # prebuilt: no hitch when hands go up
    @rows = CROWD_ROWS.each_with_index.map do |rz, ri|
      fog = 1 - Math.exp(-rz / 4.2)
      body = q(mix(CROWD, @ramp[HAZE_S.to_i], fog * 0.55))
      rims = Array.new(17) { |l| q(mix(body, RIM, (l / 16.0) * (0.9 - ri * 0.1))) }
      [rz, body, rims]
    end.to_h { |rz, body, rims| [rz, [body, rims]] }
  end

  def each_in_row(rng, z)
    half = [@a - 0.12, (@pw / 2.0 + 6) * z / @f].min
    u = -half + rng.rand(0.0..0.2)
    while u < half
      variant = rng.rand < 0.22 ? rng.rand(1..3) : 0
      yield Person.new(u + rng.rand(-0.05..0.05), z, 0.6 + rng.rand(-0.05..0.05), rng.rand * 6.28,
                       rng.rand, variant, rng.rand(0.6..1.0))
      u += 0.34 + rng.rand(0.0..0.14)
    end
  end

  # sprite = [spans [dy, x0, x1], rim pixels [dx, dy]], anchored at the top of the head
  # variant: 0 = no hands, 1 = left hand up, 2 = right hand up, 3 = both up
  def sprite(r, variant, height)
    key = [(r * 4).round, variant, height]
    @sprites[key] ||= begin
      r = (r * 4).round / 4.0
      r = 0.6 if r < 0.6
      arms = []
      arms << -1 if variant == 1 || variant == 3
      arms << 1 if variant >= 2
      up = r * 1.8
      ymin = arms.empty? ? 0 : -(up + r * 0.9).ceil
      xr = (r * 3.4).ceil
      inside = lambda do |px, py|
        ex = px / (r * 0.8)
        ey = (py - r) / r
        next true if ex * ex + ey * ey <= 1.0                                  # head
        next true if py > r * 1.6 && py < r * 2.4 && px.abs < r * 0.45          # neck
        if py >= r * 2.05                                                       # shoulders, rounded
          t = ((py - r * 2.05) / (r * 0.9)).clamp(0.0, 1.0)
          next true if px.abs < r * (0.95 + 1.45 * Math.sqrt(t))
        end
        arms.any? do |s|
          # bent arm: shoulder -> elbow -> fist above the head
          sx0 = s * r * 1.6
          sy0 = r * 2.5
          ex = s * r * (2.35 + 0.15 * variant)
          ey = r * 0.9
          hx = s * r * (1.75 + 0.3 * variant)
          hy = -up
          seg?(px, py, sx0, sy0, ex, ey, r * 0.38) || seg?(px, py, ex, ey, hx, hy, r * 0.32) ||
            Math.hypot(px - hx, py - hy) < r * 0.45
        end
      end
      grid = {}
      (ymin..height).each do |dy|
        (-xr..xr).each { |dx| grid[[dx, dy]] = true if inside.call(dx + 0.5, dy + 0.5) }
      end
      spans = []
      rim = []
      (ymin..height).each do |dy|
        run = nil
        (-xr..xr + 1).each do |dx|
          if grid[[dx, dy]]
            run ||= dx
            rim << [dx, dy] if !grid[[dx, dy - 1]] && dy < r * 2.6
          elsif run
            spans << [dy, run, dx - 1]
            run = nil
          end
        end
      end
      [spans, rim]
    end
  end

  def seg?(px, py, ax, ay, bx, by, rad)
    vx = bx - ax
    vy = by - ay
    t = (((px - ax) * vx + (py - ay) * vy) / (vx * vx + vy * vy)).clamp(0.0, 1.0)
    Math.hypot(px - ax - vx * t, py - ay - vy * t) < rad
  end

  def draw_crowd(pix)
    t = @tick
    pw = @pw
    @people.each do |pp|
      body, rims = @rows[pp.z]
      z = pp.z
      r = @f * 0.105 / z
      v = pp.hand < 0.06 + 0.85 * @hands ? (pp.variant.zero? ? (pp.hand < 0.5 ? 3 : 1 + (pp.hand * 10).to_i % 2) : pp.variant) : 0
      v = pp.variant if v.zero? && pp.hand > 0.7 && @hands < 0.2 && pp.variant != 0
      bob = (@bounce * r * 0.45 * pp.jit + Math.sin(t * 0.05 + pp.phase) * r * 0.08).round
      sway = (Math.sin(t * 0.031 + pp.phase * 1.3) * r * 0.18).round
      sx = (@cx + @f * pp.u / z).round + sway
      sy = (@vy + @f * pp.top / z).round + bob
      spans, rim = sprite(r, v, @ph)
      spans.each do |dy, xa, xb|
        y = sy + dy
        next if y < 0 || y >= @ph
        x = sx + xa
        x = 0 if x < 0
        xe = sx + xb
        xe = pw - 1 if xe >= pw
        base = y * pw
        while x <= xe
          pix[base + x] = body
          x += 1
        end
      end
      kk = ((z - @z0) / @dz).round.clamp(0, @nb - 1)
      rc = rims[(@inten[kk] * 0.85 + @strobe * 6).round.clamp(0, 16)]
      rim.each do |dx, dy|
        x = sx + dx
        y = sy + dy
        next if x < 0 || x >= pw || y < 0 || y >= @ph
        pix[y * pw + x] = rc
      end
    end
  end

  # --- helpers ---

  def hash01(x, y)
    n = (x * 374_761_393 + y * 668_265_263) & 0xffffffff
    n = ((n ^ (n >> 13)) * 1_274_126_177) & 0xffffffff
    (n & 0xffff) / 65_535.0
  end

  def plot(pix, x, y, col, a)
    xi = x.to_i
    yi = y.to_i
    return if x < 0 || y < 0 || xi >= @pw || yi >= @ph || a <= 0.02
    k = yi * @pw + xi
    pix[k] = q(mix(pix[k], col, a > 1 ? 1.0 : a))
  end

  # quantize so the layers reuse a small set of color arrays (keeps VJ.pixels' per-frame cache small)
  def q(c)
    key = ((c[0].to_i.clamp(0, 255) >> 2) << 16) | ((c[1].to_i.clamp(0, 255) >> 2) << 8) | (c[2].to_i.clamp(0, 255) >> 2)
    @qcache[key] ||= [c[0].to_i.clamp(0, 255) & ~3, c[1].to_i.clamp(0, 255) & ~3, c[2].to_i.clamp(0, 255) & ~3].freeze
  end

  def mix(a, b, k) = [a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k]
end
