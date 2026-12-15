# frozen_string_literal: true

# Convert GitHub-style alerts (> [!NOTE]) into Chirpy prompts.
#
#   > [!NOTE]
#   > Some text
#
# becomes:
#
#   > Some text
#   {: .prompt-info }

module GithubAlerts
  CLASSES = {
    "NOTE" => "prompt-info",
    "TIP" => "prompt-tip",
    "IMPORTANT" => "prompt-important",
    "WARNING" => "prompt-warning",
    "CAUTION" => "prompt-danger",
  }.freeze

  MARKER = /\A[ \t]{0,3}>[ \t]*\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\](.*)\z/i
  FENCE_OPEN = /\A[ \t]{0,3}(`{3,}|~{3,})/
  QUOTE_LINE = /\A[ \t]{0,3}>/

  def self.transform(markdown)
    return markdown unless markdown.is_a?(String) && markdown.include?("[!")

    out = +""
    fence = nil
    in_quote = false
    alert_class = nil
    alert_indent = ""

    markdown.each_line do |line|
      text = line.chomp

      if fence
        out << line
        if text.match?(/\A[ \t]{0,3}#{Regexp.escape(fence[0])}{#{fence.length},}\s*\z/)
          fence = nil
        end
        next
      end

      if (fm = FENCE_OPEN.match(text))
        fence = fm[1]
        out << line
        next
      end

      if alert_class
        if QUOTE_LINE.match?(text)
          out << line
          next
        else
          out << "#{alert_indent}{: .#{alert_class} }\n"
          alert_class = nil
          in_quote = false
        end
      end

      if QUOTE_LINE.match?(text)
        if in_quote
          out << line
        elsif (m = MARKER.match(text))
          alert_class = CLASSES[m[1].upcase]
          alert_indent = text[/\A[ \t]*/]
          in_quote = true
          rest = m[2].strip
          out << "#{alert_indent}> #{rest}\n" unless rest.empty?
        else
          in_quote = true
          out << line
        end
      else
        in_quote = false
        out << line
      end
    end

    out << "#{alert_indent}{: .#{alert_class} }\n" if alert_class
    out
  end
end

Jekyll::Hooks.register :posts, :pre_render do |post, _payload|
  post.content = GithubAlerts.transform(post.content)
end

Jekyll::Hooks.register :pages, :pre_render do |page, _payload|
  page.content = GithubAlerts.transform(page.content)
end
