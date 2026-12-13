class CreateCourses < ActiveRecord::Migration[8.1]
  def change
    create_table :courses do |t|
      t.references :instructor, null: false, foreign_key: { to_table: :users }
      t.string :code, null: false, limit: 6
      t.string :name, null: false, limit: 50
      t.string :semester, null: false, limit: 10
      t.text :catalog_data

      t.timestamps
    end

    add_index :courses, :code, unique: true
  end
end
