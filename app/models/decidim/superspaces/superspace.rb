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

      translatable_fields :title, :description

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

      def show_statistics?
        content_blocks_order&.include?("statistics")
      end

      # The links to the spaces of one type, in the order set by the admins.
      # Spaces never ordered keep the order they were added in, after the ordered ones.
      def space_links(type)
        superspaces_participatory_spaces
          .where(participatory_space_type: type)
          .order(Arel.sql("position IS NULL, position, id"))
      end

      def self.log_presenter_class_for(_log)
        Decidim::Superspaces::AdminLog::SuperspacePresenter
      end

      private

      def find_spaces_by_type(type)
        space_links(type).map(&:participatory_space)
      end
    end
  end
end
