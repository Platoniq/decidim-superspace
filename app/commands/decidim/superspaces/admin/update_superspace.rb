# frozen_string_literal: true

module Decidim
  module Superspaces
    module Admin
      # This command is executed when the user changes a Superspace from the admin
      # panel.
      class UpdateSuperspace < Decidim::Command
        # Initializes a UpdateSuperspace Command.
        #
        # form - The form from which to get the data.
        # superspace - The current instance of the superspace to be updated.
        # current_user - The user who performs the action.
        def initialize(form, superspace, current_user)
          @form = form
          @superspace = superspace
          @current_user = current_user
        end

        # Updates the superspace if valid.
        #
        # Broadcasts :ok if successful, :invalid otherwise.
        def call
          return broadcast(:invalid) if form.invalid?

          transaction do
            update_superspace!
          end

          broadcast(:ok, superspace)
        end

        private

        attr_reader :form, :superspace, :current_user

        def update_superspace!
          assembly_ids = form.assembly_ids
          participatory_process_ids = form.participatory_process_ids
          conference_ids = form.conference_ids
          Decidim.traceability.update!(
            superspace,
            current_user,
            title: form.title,
            description: form.description,
            hero_image: form.hero_image,
            locale: form.locale
          )
          update_associations(assembly_ids, participatory_process_ids, conference_ids)
        end

        # Keeps the links that stay (so their order is kept), removes the ones
        # that were unchecked and adds the new ones at the end.
        def update_associations(assembly_ids, process_ids, conference_ids)
          wanted = spaces(Decidim::Assembly, assembly_ids) + spaces(Decidim::ParticipatoryProcess, process_ids) +
                   spaces(Decidim::Conference, conference_ids)

          @superspace.superspaces_participatory_spaces.each do |link|
            link.destroy! unless wanted.any? { |space| link.participatory_space_type == space.class.name && link.participatory_space_id == space.id }
          end

          existing = @superspace.superspaces_participatory_spaces.reload.map { |link| [link.participatory_space_type, link.participatory_space_id] }
          wanted.each do |space|
            next if existing.include?([space.class.name, space.id])

            @superspace.superspaces_participatory_spaces.create!(participatory_space: space)
          end
        end

        def spaces(klass, ids)
          return [] if ids.blank?

          klass.where(organization: form.current_organization, id: ids).to_a
        end
      end
    end
  end
end
