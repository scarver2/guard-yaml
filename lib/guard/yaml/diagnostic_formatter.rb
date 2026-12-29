# frozen_string_literal: true

require "unicode/display_width"

module Guard
  module YamlSupport
    class DiagnosticFormatter
      TAB_WIDTH = 2

      def format(diagnostic)
        lines = [header(diagnostic)]
        lines << "  context: #{diagnostic.context}" if present?(diagnostic.context)
        lines.concat(source_excerpt(diagnostic)) if diagnostic.source_line
        lines.join("\n")
      end

      private

      def header(diagnostic)
        location = [diagnostic.path, diagnostic.line, diagnostic.column].compact.join(":")
        present?(diagnostic.problem) ? "#{location}: #{diagnostic.problem}" : location
      end

      def present?(value)
        value && !value.empty?
      end

      def source_excerpt(diagnostic)
        line_number = diagnostic.line || "?"
        gutter = line_number.to_s.length
        source_line = expand_tabs(diagnostic.source_line)
        caret = caret_padding(diagnostic.source_line, diagnostic.column)

        [
          "  #{line_number} | #{source_line}",
          "  #{" " * gutter} | #{caret}^"
        ]
      end

      def caret_padding(source_line, column)
        return "" unless column&.positive?

        # Psych counts codepoints, but the caret needs terminal columns.
        prefix = source_line[0, column - 1]
        " " * display_width(expand_tabs(prefix))
      end

      def expand_tabs(text)
        return text unless text.include?("\t")

        parts = text.split("\t", -1)
        tail = parts.pop
        # Each part starts at a tab stop.
        parts.map do |part|
          part + " " * (TAB_WIDTH - display_width(part) % TAB_WIDTH)
        end.join + tail
      end

      def display_width(text)
        Unicode::DisplayWidth.of(text, emoji: :rgi)
      end
    end
  end
end
