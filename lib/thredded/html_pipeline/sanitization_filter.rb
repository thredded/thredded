# frozen_string_literal: true

require 'sanitize'

module Thredded
  module HtmlPipeline
    # Sanitizes the HTML using the Sanitize gem and the allowlist given in `context[:allowlist]`.
    # See https://github.com/rgrove/sanitize/#readme
    #
    # Context options:
    #   :allowlist      - The Sanitize config to use. Default: ALLOWLIST.
    #   :anchor_schemes - The URL schemes to allow in <a href>, overriding the ones in the allowlist.
    class SanitizationFilter < Filter
      LISTS     = Set.new(%w[ul ol]).freeze
      LIST_ITEM = 'li'

      TABLE_ITEMS = Set.new(%w[tr td th]).freeze
      TABLE = 'table'
      TABLE_SECTIONS = Set.new(%w[thead tbody tfoot]).freeze

      ANCHOR_SCHEMES = ['http', 'https', 'mailto', 'xmpp', :relative, 'github-windows', 'github-mac', 'irc', 'ircs'].freeze

      # The base sanitization allowlist. Thredded::ContentFormatter.allowlist builds on this.
      ALLOWLIST = {
        elements: %w[
          h1 h2 h3 h4 h5 h6 h7 h8 br b i strong em a pre code img tt
          div ins del sup sub p ol ul table thead tbody tfoot blockquote
          dl dt dd kbd q samp var hr ruby rt rp li tr td th s strike summary
          details caption figure figcaption
          abbr bdo cite dfn mark small span time wbr
        ].freeze,
        remove_contents: ['script'].freeze,
        attributes: {
          'a'          => ['href'].freeze,
          'img'        => %w[src longdesc].freeze,
          'div'        => %w[itemscope itemtype].freeze,
          'blockquote' => ['cite'].freeze,
          'del'        => ['cite'].freeze,
          'ins'        => ['cite'].freeze,
          'q'          => ['cite'].freeze,
          :all         => %w[
            abbr accept accept-charset
            accesskey action align alt
            aria-describedby aria-hidden aria-label aria-labelledby
            axis border cellpadding cellspacing char
            charoff charset checked
            clear cols colspan color
            compact coords datetime dir
            disabled enctype for frame
            headers height hreflang
            hspace ismap label lang
            maxlength media method
            multiple name nohref noshade
            nowrap open progress prompt readonly rel rev
            role rows rowspan rules scope
            selected shape size span
            start summary tabindex target
            title type usemap valign value
            vspace width itemprop
          ].freeze
        }.freeze,
        protocols: {
          'a'          => { 'href' => ANCHOR_SCHEMES }.freeze,
          'blockquote' => { 'cite' => ['http', 'https', :relative].freeze }.freeze,
          'del'        => { 'cite' => ['http', 'https', :relative].freeze }.freeze,
          'ins'        => { 'cite' => ['http', 'https', :relative].freeze }.freeze,
          'q'          => { 'cite' => ['http', 'https', :relative].freeze }.freeze,
          'img'        => {
            'src'      => ['http', 'https', :relative].freeze,
            'longdesc' => ['http', 'https', :relative].freeze
          }.freeze
        }.freeze,
        transformers: [
          # Top-level <li> elements are removed because they can break out of containing markup.
          ->(env) {
            node = env[:node]
            if env[:node_name] == LIST_ITEM && node.ancestors.none? { |n| LISTS.include?(n.name) }
              node.replace(node.children)
            end
          },

          # Table child elements that are not contained by a <table> are removed.
          ->(env) {
            name = env[:node_name]
            node = env[:node]
            if (TABLE_SECTIONS.include?(name) || TABLE_ITEMS.include?(name)) &&
               node.ancestors.none? { |n| n.name == TABLE }
              node.replace(node.children)
            end
          }
        ].freeze
      }.freeze

      def call
        Sanitize.clean_node!(doc, allowlist)
      end

      # @return [Hash] the Sanitize config.
      def allowlist
        allowlist = context[:allowlist] || ALLOWLIST
        anchor_schemes = context[:anchor_schemes]
        return allowlist unless anchor_schemes
        allowlist = allowlist.dup
        allowlist[:protocols] = (allowlist[:protocols] || {}).dup
        allowlist[:protocols]['a'] = (allowlist[:protocols]['a'] || {}).merge('href' => anchor_schemes)
        allowlist
      end
    end
  end
end
