# frozen_string_literal: true

module Decidim
  module Superspaces
    module Admin
      # This controller allows the create or update a superspace.
      class SuperspacesController < ApplicationController
        include TranslatableAttributes

        helper_method :superspaces, :superspace, :participatory_spaces_sort_url

        def index
          enforce_permission_to :index, :superspace
        end

        def new
          enforce_permission_to :create, :superspace
          @form = form(SuperspaceForm).instance
        end

        def edit
          enforce_permission_to(:update, :superspace, superspace:)
          @form = form(SuperspaceForm).from_model(superspace)
        end

        def create
          enforce_permission_to :create, :superspace
          @form = form(SuperspaceForm).from_params(params)

          CreateSuperspace.call(@form, current_user) do
            on(:ok) do
              flash[:notice] = I18n.t("superspaces.create.success", scope: "decidim.superspaces.admin")
              redirect_to superspaces_path
            end

            on(:invalid) do
              flash.now[:alert] = I18n.t("superspaces.create.invalid", scope: "decidim.superspaces.admin")
              render action: "new"
            end
          end
        end

        def update
          enforce_permission_to(:update, :superspace, superspace:)
          @form = form(SuperspaceForm).from_params(params)

          UpdateSuperspace.call(@form, superspace, current_user) do
            on(:ok) do
              flash[:notice] = I18n.t("superspaces.update.success", scope: "decidim.superspaces.admin")
              redirect_to superspaces_path
            end

            on(:invalid) do
              flash.now[:alert] = I18n.t("superspaces.update.invalid", scope: "decidim.superspaces.admin")
              render action: "edit"
            end
          end
        end

        def destroy
          enforce_permission_to(:destroy, :superspace, superspace:)

          DestroySuperspace.call(superspace, current_user) do
            on(:ok) do
              flash[:notice] = I18n.t("superspaces.destroy.success", scope: "decidim.superspaces.admin")
              redirect_to superspaces_path
            end
          end
        end

        def configure
          enforce_permission_to :update, :superspace
          @superspace = superspace
          @active_block_types, @inactive_block_types = build_content_block_types
        end

        def update_content_blocks_order
          enforce_permission_to :update, :superspace

          @superspace = superspace
          order_types = params[:ids_order]

          if @superspace.update(content_blocks_order: order_types)
            head :ok
          else
            head :unprocessable_content
          end
        end

        def spaces_order
          enforce_permission_to :update, :superspace
          @superspace = superspace
        end

        # Saves the order of the spaces of one type (ids_order: the link ids, in order).
        def update_spaces_order
          enforce_permission_to :update, :superspace

          @superspace = superspace
          links = @superspace.space_links(params[:type].to_s).index_by(&:id)
          ids = Array(params[:ids_order]).map(&:to_i)
          return head :unprocessable_content if links.empty? || ids.sort != links.keys.sort

          Decidim::Superspaces::SuperspacesParticipatorySpace.transaction do
            ids.each_with_index { |id, index| links[id].update_column(:position, index + 1) } # rubocop:disable Rails/SkipsModelValidations
          end
          head :ok
        end

        private

        def build_content_block_types
          all_types = []

          if @superspace.assemblies.any?
            all_types << {
              type: "assemblies",
              count: @superspace.assemblies.count
            }
          end

          if @superspace.participatory_processes.any?
            all_types << {
              type: "participatory_processes",
              count: @superspace.participatory_processes.count
            }
          end

          if @superspace.conferences.any?
            all_types << {
              type: "conferences",
              count: @superspace.conferences.count
            }
          end

          all_types << {
            type: "statistics",
            count: 1
          }

          active_order = @superspace.content_blocks_order || []

          # Active types in the specified order
          active_types = []
          active_order.each do |type|
            type_obj = all_types.find { |t| t[:type] == type }
            active_types << type_obj if type_obj
          end

          # Inactive types (not in the active order)
          inactive_types = all_types.reject { |t| active_order.include?(t[:type]) }

          [active_types, inactive_types]
        end

        def superspace
          @superspace ||= filtered_superspaces.find(params[:id])
        end

        def superspaces
          @superspaces ||= filtered_superspaces.page(params[:page]).per(15)
        end

        def filtered_superspaces
          Superspace.where(organization: current_organization)
        end
      end
    end
  end
end
