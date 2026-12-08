# frozen_string_literal: true

module Thredded
  # Content for demo-ing formatting functionality
  module FormattingDemoContent
    class << self
      attr_accessor :parts
    end
    self.parts = [
      <<~'MARKDOWN',
        #### Spoilers

        Use `<spoiler></spoiler>` tags to create spoiler boxes like this one:

        <spoiler>
        Harry Potter books are better than the movies.

        ![nyancat](https://storage.googleapis.com/glebm-stuff/nyancat.gif)

        https://www.youtube.com/watch?v=5lBBUPVuusM
        </spoiler>
      MARKDOWN
    ]
  end
end
