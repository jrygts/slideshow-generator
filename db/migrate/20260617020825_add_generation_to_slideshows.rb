class AddGenerationToSlideshows < ActiveRecord::Migration[8.1]
  def change
    add_reference :slideshows, :generation, foreign_key: true
    add_column :slideshows, :hook, :string
    add_column :slideshows, :curation_status, :string, null: false, default: "generated"
  end
end