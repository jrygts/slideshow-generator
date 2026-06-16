class CreateSlideshows < ActiveRecord::Migration[8.1]
  def change
    create_table :slideshows do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title
      t.text :topic
      t.string :tone
      t.integer :num_slides, null: false, default: 7
      t.text :extra_context
      t.json :slides_json, null: false, default: []
      t.text :suggested_caption
      t.string :status, null: false, default: "draft"
      t.datetime :last_generated_at
      t.string :generation_error
      t.text :generation_tips

      t.timestamps
    end
  end
end
