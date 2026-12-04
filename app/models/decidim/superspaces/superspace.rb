# frozen_string_literal: true

module Decidim
  module Superspaces
    class Superspace < ApplicationRecord
      include Decidim::Loggable
      include Decidim::Traceable
      include Decidim::TranslatableResource
      include Decidim::HasUploadValidations

      has_one_attached :hero_image
      validates_upload :hero_image, uploader: Decidim::HeroImageUploader

      # Optional per-superspace headings for the space sections on the public page
      # (e.g. "Learning Spaces" instead of "Participatory Processes").
      SECTION_TITLE_TYPES = %w(assemblies participatory_processes conferences).freeze

      translatable_fields :title, :description, :assemblies_title, :participatory_processes_title, :conferences_title

      has_many :superspaces_participatory_spaces,
               foreign_key: "decidim_superspaces_superspace_id",
               dependent: :destroy

      belongs_to :organization,
                 foreign_key: "decidim_organization_id",
                 class_name: "Decidim::Organization"

      serialize :content_blocks_order, coder: JSON

      def participatory_spaces
        superspaces_participatory_spaces.map(&:participatory_space)
      end

      def assemblies
        find_spaces_by_type("Decidim::Assembly")
      end

      def participatory_processes
        find_spaces_by_type("Decidim::ParticipatoryProcess")
      end

      def conferences
        find_spaces_by_type("Decidim::Conference")
      end

      def statistics(stats = nil)
        return Decidim::Superspaces::SuperspaceStatsPresenter.new(self).collection if stats.nil?

        super if defined?(super)
      end

      # The custom heading of a section (a translations hash), or nil when the
      # section uses the default one.
      def section_title(type)
        return unless SECTION_TITLE_TYPES.include?(type.to_s)

        public_send("#{type}_title").presence
      end

      def show_statistics?
        content_blocks_order&.include?("statistics")
      end

      def self.log_presenter_class_for(_log)
        Decidim::Superspaces::AdminLog::SuperspacePresenter
      end

      private

      def find_spaces_by_type(type)
        superspaces_participatory_spaces.where(participatory_space_type: type).map(&:participatory_space)
      end
    end
  end
end
