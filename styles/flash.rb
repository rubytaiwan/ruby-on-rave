# Minimal example style: full-screen color flash on /kick, a horizontal sweep line on /snare.
# Copy this file as a starting point for a new style.
class FlashStyle < VJ::Style
  BASE = [0x19, 0x17, 0x24].freeze
  LOVE = [0xeb, 0x6f, 0x92].freeze
  IRIS = [0xc4, 0xa7, 0xe7].freeze

  def setup
    @kick = @kick || 0.0
    @lines = @lines || [] # [row, strength]
  end

  def on_event(addr, args)
    vel = (args[0] || 1.0).to_f.clamp(0.0, 2.0)
    case addr
    when '/kick'  then @kick = [vel, 1.0].min
    when '/snare' then @lines << [rand(h), 1.0]
    end
  end

  def update
    @kick *= 0.85
    @lines.each { |l| l[1] *= 0.8 }
    @lines.reject! { |l| l[1] < 0.03 }
  end

  def render
    hot = @lines.to_h
    frame = +''
    h.times do |row|
      k = hot[row] ? [@kick + hot[row], 1.0].min : @kick
      c = mix(BASE, hot[row] ? IRIS : LOVE, k * 0.8)
      frame << "\e[#{row + 1};1H\e[48;2;#{c.join(';')}m#{' ' * w}"
    end
    frame
  end

  private

  def mix(a, b, k) = [0, 1, 2].map { |i| (a[i] + (b[i] - a[i]) * k).to_i }
end
