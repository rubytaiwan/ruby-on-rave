# Global digital-glitch post effect, triggered by the /glitch OSC event for every style.
# Intensity jumps to the event's velocity and decays within a few frames; every frame re-rolls the damage.
#   pixel styles (VJ.pixels): torn rows sliding sideways, an RGB-split band, corrupted blocks, scan lines
#   text styles (anything not drawn through VJ.pixels): torn rows plus blocks of colored static drawn over the frame
module VJ
  module Glitch
    DECAY = 0.65
    NEON = [[255, 0, 170], [0, 255, 230], [60, 255, 90], [255, 255, 255], [10, 10, 14]].map(&:freeze).freeze
    GRAYS = [0, 40, 90, 150, 210, 255].map { |v| [v, v, v].freeze }.freeze
    STATIC_CHARS = %w[░ ▒ ▓ █ ▀ ▄ ▌ ▐].freeze

    @level = 0.0

    class << self
      attr_reader :level

      def trigger(vel)
        @level = [@level, vel.to_f.clamp(0.0, 2.0)].max
      end

      def active? = @level > 0.04

      def decay
        @level *= DECAY
        @level = 0.0 if @level < 0.04
      end

      # returns a damaged copy of pix (flat row-major array of [r,g,b])
      def pixels(src, pw, ph)
        g = [@level, 1.5].min
        pix = src.dup

        # 1. torn rows: bands slide sideways, wrapping around
        (1 + (g * 4).to_i).times do
          y0 = rand(ph)
          hgt = 1 + rand((ph * 0.1 * g).to_i + 2)
          dx = ((rand * 2 - 1) * pw * 0.25 * g).round
          next if dx.zero?
          (y0...[y0 + hgt, ph].min).each { |y| pix[y * pw, pw] = pix[y * pw, pw].rotate(dx) }
        end

        # 2. RGB split: red and blue sampled from opposite sides, in one tall band
        if rand < 0.4 + 0.4 * g
          y0 = rand(ph)
          y1 = [y0 + 2 + rand((ph * 0.35 * g).to_i + 1), ph].min
          o = 1 + (g * 3).round
          (y0...y1).each do |y|
            row = pix[y * pw, pw]
            pw.times do |x|
              a = row[(x + o) % pw]
              b = row[x - o]
              pix[y * pw + x] = [a[0], row[x][1], b[2]]
            end
          end
        end

        # 3. corrupted blocks: copied from elsewhere, flat neon, or static
        (g * 5).to_i.times do
          bw = [2 + rand((pw * 0.2).to_i + 1), pw].min
          bh = [1 + rand((ph * 0.08).to_i + 1), ph].min
          x0 = rand(pw - bw + 1)
          y0 = rand(ph - bh + 1)
          kind = rand(3)
          sx = rand(pw - bw + 1)
          sy = rand(ph - bh + 1)
          neon = NEON.sample
          bh.times do |j|
            bw.times do |i|
              pix[(y0 + j) * pw + x0 + i] =
                case kind
                when 0 then src[(sy + j) * pw + sx + i]
                when 1 then neon
                else GRAYS.sample
                end
            end
          end
        end

        # 4. bright scan lines
        rand((g * 3).to_i + 1).times do
          y = rand(ph)
          c = NEON.sample
          pw.times { |x| pix[y * pw + x] = c if rand < 0.8 }
        end
        pix
      end

      # damages an already rendered ANSI frame whose rows start with "\e[<row>;1H" (autowrap must be off)
      def ansi(frame, cols, rows)
        g = [@level, 1.5].min
        parts = frame.split(/(?=\e\[\d+;1H)/)
        index = {}
        parts.each_with_index { |p, i| index[p[/\A\e\[(\d+);1H/, 1].to_i] = i }
        tail = +'' # drawn after every row, so no row inherits the static's colors

        # torn rows: shift the row right and fill the gap with static
        (1 + (g * 3).to_i).times do
          r0 = 1 + rand(rows)
          hgt = 1 + rand((rows * 0.08 * g).to_i + 1)
          dx = 1 + rand((cols * 0.2 * g).to_i + 1)
          (r0...[r0 + hgt, rows + 1].min).each do |r|
            i = index[r] or next
            parts[i] = parts[i].sub("\e[#{r};1H", "\e[#{r};#{dx + 1}H")
            tail << "\e[#{r};1H" << static(dx)
          end
        end

        # blocks of colored static
        (g * 4).to_i.times do
          bw = [2 + rand((cols * 0.15).to_i + 1), cols].min
          bh = [1 + rand((rows * 0.1).to_i + 1), rows].min
          x0 = 1 + rand(cols - bw + 1)
          y0 = 1 + rand(rows - bh + 1)
          bh.times { |j| tail << "\e[#{y0 + j};#{x0}H" << static(bw) }
        end
        parts.join << tail
      end

      private

      def static(n)
        s = +''
        n.times do
          f = rand < 0.5 ? NEON.sample : GRAYS.sample
          b = GRAYS.sample
          s << "\e[38;2;#{f[0]};#{f[1]};#{f[2]};48;2;#{b[0]};#{b[1]};#{b[2]}m" << STATIC_CHARS.sample
        end
        s
      end
    end
  end
end
