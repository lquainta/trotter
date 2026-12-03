class CreateKudos < ActiveRecord::Migration[8.1]
  def change
    create_table :kudos do |t|
      t.references :user, null: false, foreign_key: { on_delete: :cascade }
      t.references :activity, null: false, foreign_key: { on_delete: :cascade }, index: false

      t.timestamps
    end
    # One kudos per rider per ride. It also serves lookups by activity_id, so that column needs no index of its own.
    add_index :kudos, %i[ activity_id user_id ], unique: true
  end
end
