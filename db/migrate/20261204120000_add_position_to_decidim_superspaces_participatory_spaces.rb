# frozen_string_literal: true

class AddPositionToDecidimSuperspacesParticipatorySpaces < ActiveRecord::Migration[7.0]
  def change
    add_column :decidim_superspaces_superspaces_participatory_spaces, :position, :integer
  end
end
