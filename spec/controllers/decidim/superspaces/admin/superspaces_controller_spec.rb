# frozen_string_literal: true

require "spec_helper"
require "decidim/conferences/test/factories"

module Decidim
  module Superspaces
    module Admin
      describe SuperspacesController do
        routes { Decidim::Superspaces::AdminEngine.routes }

        let(:organization) { create(:organization) }
        let(:user) { create(:user, :admin, :confirmed, organization:) }
        let!(:superspaces) { create_list(:superspace, 10, organization:) }
        let!(:assemblies) { create_list(:assembly, 10, organization:) }
        let!(:participatory_processes) { create_list(:participatory_process, 10, organization:) }
        let!(:conferences) { create_list(:conference, 10, organization:) }

        before do
          request.env["decidim.current_organization"] = organization
          sign_in user, scope: :user
        end

        describe "#index" do
          it "renders the index template" do
            get :index

            expect(response).to render_template(:index)
          end
        end

        describe "#new" do
          it "renders the new template" do
            get :new

            expect(response).to render_template(:new)
          end
        end

        describe "#spaces_order" do
          it "renders the spaces order page" do
            get :spaces_order, params: { id: superspaces.first.id }

            expect(response).to render_template(:spaces_order)
          end
        end

        describe "#update_spaces_order" do
          let(:superspace) { superspaces.first }
          let!(:links) { assemblies.first(3).map { |assembly| create(:superspaces_participatory_space, superspace:, participatory_space: assembly) } }

          it "saves the new order" do
            put :update_spaces_order, params: { id: superspace.id, type: "Decidim::Assembly", ids_order: links.reverse.map(&:id) }

            expect(response).to have_http_status(:ok)
            expect(superspace.reload.assemblies).to eq(assemblies.first(3).reverse)
          end

          it "refuses an order that does not list exactly the superspace's spaces of that type" do
            put :update_spaces_order, params: { id: superspace.id, type: "Decidim::Assembly", ids_order: links.first(2).map(&:id) }

            expect(response).to have_http_status(:unprocessable_content)
            expect(links.map { |link| link.reload.position }).to all(be_nil)
          end
        end

        describe "#edit" do
          let(:params) do
            {
              id:
            }
          end

          context "with valid params" do
            let(:id) { superspaces.first.id }

            it "renders the edit template" do
              get(:edit, params:)

              expect(response).to render_template(:edit)
            end
          end

          context "with non existing record" do
            let(:id) { -1 }

            it "raise not found exception" do
              expect { get :edit, params: }.to raise_error(ActiveRecord::RecordNotFound)
            end
          end
        end

        describe "#create" do
          let(:params) do
            {
              title: {
                en: title
              },
              locale:,
              assembly_ids: [assemblies.first.id],
              participatory_process_ids: [participatory_processes.first.id],
              conference_ids: [conferences.first.id]
            }
          end

          context "with invalid params" do
            let(:title) { "" }
            let(:locale) { "en" }

            it "renders the new template" do
              post(:create, params:)

              expect(response).to render_template(:new)
            end
          end

          context "with valid params" do
            let(:title) { "My title" }
            let(:locale) { "en" }

            it "redirects to index" do
              expect(controller).to receive(:redirect_to) do |params|
                expect(params).to eq("/en/admin/superspaces/superspaces")
              end

              post :create, params:
            end
          end
        end

        describe "#update" do
          let(:params) do
            {
              id:,
              title: {
                en: title
              },
              locale:,
              assembly_ids: [assemblies.first.id],
              participatory_process_ids: [participatory_processes.first.id],
              conference_ids: [conferences.first.id]
            }
          end

          context "with existing record" do
            let(:id) { superspaces.first.id }

            context "with invalid params" do
              let(:title) { "" }
              let(:locale) { "en" }

              it "renders the edit template" do
                put(:update, params:)

                expect(response).to render_template(:edit)
              end
            end

            context "with valid params" do
              let(:title) { "My title" }
              let(:locale) { "en" }

              it "redirects to index" do
                expect(controller).to receive(:redirect_to) do |params|
                  expect(params).to eq("/en/admin/superspaces/superspaces")
                end

                put :update, params:
              end
            end
          end

          context "with non existing record" do
            let(:id) { -1 }
            let(:title) { "My title" }
            let(:locale) { "en" }

            it "raise not found exception" do
              expect { put :update, params: }.to raise_error(ActiveRecord::RecordNotFound)
            end
          end
        end

        describe "#configure" do
          it "renders the configure template" do
            get :configure, params: { id: superspaces.first.id }

            expect(response).to render_template(:configure)
          end

          context "with a superspace from another organization" do
            let(:other_superspace) { create(:superspace) }

            it "raise not found exception" do
              expect { get :configure, params: { id: other_superspace.id } }.to raise_error(ActiveRecord::RecordNotFound)
            end
          end
        end

        describe "#update_content_blocks_order" do
          let(:ids_order) { %w(hero main_data) }

          it "updates the order" do
            put :update_content_blocks_order, params: { id: superspaces.first.id, ids_order: }

            expect(response).to have_http_status(:ok)
            expect(superspaces.first.reload.content_blocks_order).to eq(ids_order)
          end

          context "with a superspace from another organization" do
            let(:other_superspace) { create(:superspace) }

            it "does not change it" do
              expect { put :update_content_blocks_order, params: { id: other_superspace.id, ids_order: } }.to raise_error(ActiveRecord::RecordNotFound)
              expect(other_superspace.reload.content_blocks_order).not_to eq(ids_order)
            end
          end
        end

        describe "#destroy" do
          let(:params) do
            {
              id:
            }
          end

          context "with existing record" do
            let(:id) { superspaces.first.id }

            it "redirects to index" do
              expect(controller).to receive(:redirect_to) do |params|
                expect(params).to eq("/en/admin/superspaces/superspaces")
              end

              delete :destroy, params:
            end
          end

          context "with non existing record" do
            let(:id) { -1 }

            it "raise not found exception" do
              expect { delete :destroy, params: }.to raise_error(ActiveRecord::RecordNotFound)
            end
          end
        end
      end
    end
  end
end
