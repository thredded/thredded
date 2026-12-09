# frozen_string_literal: true

require 'nokogiri'

module Thredded
  module HtmlPipeline
    # Base class for the content filters run by Thredded::ContentFormatter.
    #
    # A filter receives either an HTML String or a Nokogiri::HTML::DocumentFragment (whatever the previous filter
    # returned) and must return one or the other from `#call`.
    #
    # Any object that responds to `call(doc, context, result)` can be used as a filter. This is the same interface
    # as html-pipeline v2 filters (`HTML::Pipeline::Filter`), which Thredded used up to v2.0.
    class Filter
      # @param doc [String, Nokogiri::HTML::DocumentFragment]
      # @param context [Hash, nil] options for the filter. Must not be modified by the filter.
      # @param result [Hash, nil] a mutable Hash for passing information back to the caller.
      # @return [String, Nokogiri::HTML::DocumentFragment]
      def self.call(doc, context = nil, result = nil)
        new(doc, context, result).call
      end

      # @return [Hash]
      attr_reader :context

      # @return [Hash]
      attr_reader :result

      def initialize(doc, context = nil, result = nil)
        if doc.is_a?(String)
          @html = doc.to_str
          @doc = nil
        else
          @doc = doc
          @html = nil
        end
        @context = context || {}
        @result = result || {}
      end

      # @return [String, Nokogiri::HTML::DocumentFragment]
      def call
        fail NotImplementedError
      end

      # @return [Nokogiri::HTML::DocumentFragment] the document, parsed from the html if necessary.
      def doc
        @doc ||= Nokogiri::HTML::DocumentFragment.parse(@html || '')
      end

      # @return [String] the document as an HTML string.
      def html
        @html || doc.to_html
      end

      # @param node [Nokogiri::XML::Node]
      # @param tags [Array<String>] lowercase tag names.
      # @return [Boolean] whether any of the node's ancestors is one of the given tags.
      def has_ancestor?(node, tags) # rubocop:disable Naming/PredicateName
        while (node = node.parent)
          return true if tags.include?(node.name.downcase)
        end
        false
      end
    end

    # Base class for filters that take plain text (i.e. markup source) rather than HTML as input.
    class TextFilter < Filter
      # @return [String]
      attr_reader :text

      def initialize(text, context = nil, result = nil)
        fail TypeError, 'text cannot be HTML' if text.is_a?(Nokogiri::XML::Node)

        @text = text.respond_to?(:to_str) ? text.to_str : text.to_s
        super(nil, context, result)
      end
    end
  end
end
