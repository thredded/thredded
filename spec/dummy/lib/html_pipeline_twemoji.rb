# frozen_string_literal: true

require 'twemoji'

class HTMLPipelineTwemoji < ::Thredded::HtmlPipeline::Filter
  def call
    Twemoji.parse(doc, file_ext: 'svg', class_name: 'emoji')
  end
end
