# frozen_string_literal: true

module Decidim
  module Superspaces
    # Custom helpers, scoped to the superspaces engine.
    #
    module ApplicationHelper
      # The heading of a space section on a superspace page: the superspace's own
      # title for that section when it has one in the current language (or the
      # organization's default one), otherwise the default heading.
      def section_title(superspace, type)
        custom = translated_attribute(superspace.section_title(type))
        custom.presence || t(type, scope: "decidim.superspaces.superspaces.show")
      end
    end
  end
end
