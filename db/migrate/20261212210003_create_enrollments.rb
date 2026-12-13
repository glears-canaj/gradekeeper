class CreateEnrollments < ActiveRecord::Migration[8.1]
  def change
    create_table :enrollments do |t|
      t.references :student, null: false, foreign_key: { to_table: :users, on_delete: :cascade }
      t.references :course, null: false, foreign_key: { on_delete: :cascade }

      t.timestamps
    end

    add_index :enrollments, [ :student_id, :course_id ], unique: true
  end
end
