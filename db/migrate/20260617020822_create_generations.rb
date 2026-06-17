class CreateGenerations < ActiveRecord::Migration[8.1]
  def change
    create_table :generations do |t|
      t.references :user, null: false, foreign_key: true
      t.text :topic, null: false
      t.string :tone
      t.integer :num_slides, null: false, default: 7
      t.integer :num_variants, null: false, default: 1
      t.text :extra_context
      t.string :status, null: false, default: "pending"
      t.integer :completed_variants, null: false, default: 0
      t.string :generation_error

      t.timestamps
    end
  end
end