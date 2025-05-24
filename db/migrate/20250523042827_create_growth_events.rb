class CreateGrowthEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :growth_events do |t|
      t.string :title, null: false
      t.text :description
      t.date :date, null: false
      t.string :privacy_level, null: false, default: "private"
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end

    add_index :growth_events, [ :user_id, :date ]
  end
end
