# frozen_string_literal: true

class AddSectionTitlesToDecidimSuperspacesSuperspaces < ActiveRecord::Migration[7.0]
  def change
    add_column :decidim_superspaces_superspaces, :assemblies_title, :jsonb
    add_column :decidim_superspaces_superspaces, :participatory_processes_title, :jsonb
    add_column :decidim_superspaces_superspaces, :conferences_title, :jsonb
  end
end
