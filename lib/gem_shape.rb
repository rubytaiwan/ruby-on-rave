# Shared 2D gem geometry (front view, 9 triangular facets) with a lookup grid for fast point -> facet queries.
# Gem space: x -1..1, y -0.6..0.9 (y down). Crown above the girdle (y = -0.2), pavilion below.
module GemShape
  PTS = {
    t1: [-0.5, -0.6], t2: [0.5, -0.6],
    g0: [-1.0, -0.2], g1: [-0.35, -0.2], g2: [0.35, -0.2], g3: [1.0, -0.2],
    l: [-0.5, 0.35], r: [0.5, 0.35], c: [0.0, 0.9],
  }.freeze
  # [vertex, vertex, vertex, shade 0..1]: hand-picked so neighbouring facets differ like lit glass
  FACETS = [
    [:t1, :g0, :g1, 0.80], [:t1, :t2, :g1, 1.00], [:t2, :g2, :g1, 0.62], [:t2, :g3, :g2, 0.45],
    [:g0, :g1, :l, 0.70], [:g1, :c, :l, 0.35], [:g1, :g2, :c, 0.85],
    [:g2, :r, :c, 0.30], [:g2, :g3, :r, 0.60],
  ].freeze
  CENTER_Y = 0.15 # vertical middle of the gem
  N = 160         # lookup grid resolution
  R = 1.25        # lookup covers gem space -R..R in both axes

  # facet id at gem-space point (gx, gy), or -1 outside the gem
  def self.at(gx, gy)
    i = ((gx + R) / (2 * R) * N).to_i
    j = ((gy + R) / (2 * R) * N).to_i
    return -1 if gx < -R || gy < -R || i >= N || j >= N
    lut[j * N + i]
  end

  # distance of each facet's centroid from the gem center
  def self.dists
    @dists ||= FACETS.map do |a, b, c, _|
      pa, pb, pc = PTS[a], PTS[b], PTS[c]
      Math.hypot((pa[0] + pb[0] + pc[0]) / 3, (pa[1] + pb[1] + pc[1]) / 3 - CENTER_Y)
    end.freeze
  end

  def self.lut
    @lut ||= build_lut
  end

  def self.build_lut
    lut = Array.new(N * N, -1)
    tris = FACETS.map { |a, b, c, _| [PTS[a], PTS[b], PTS[c]] }
    N.times do |j|
      y = (j + 0.5) / N * 2 * R - R
      N.times do |i|
        x = (i + 0.5) / N * 2 * R - R
        tris.each_with_index do |(p, q, r), f|
          d1 = (x - q[0]) * (p[1] - q[1]) - (p[0] - q[0]) * (y - q[1])
          d2 = (x - r[0]) * (q[1] - r[1]) - (q[0] - r[0]) * (y - r[1])
          d3 = (x - p[0]) * (r[1] - p[1]) - (r[0] - p[0]) * (y - p[1])
          next if (d1 < 0 || d2 < 0 || d3 < 0) && (d1 > 0 || d2 > 0 || d3 > 0)
          lut[j * N + i] = f
          break
        end
      end
    end
    lut.freeze
  end
  private_class_method :build_lut
end
