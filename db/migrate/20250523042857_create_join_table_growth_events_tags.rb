class CreateJoinTableGrowthEventsTags < ActiveRecord::Migration[8.0]
  def change
    create_join_table :growth_events, :tags do |t|
      t.index [ :growth_event_id, :tag_id ], unique: true
      t.index [ :tag_id, :growth_event_id ]
    end
  end
end
