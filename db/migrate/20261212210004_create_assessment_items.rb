class CreateAssessmentItems < ActiveRecord::Migration[8.1]
  def change
    create_table :assessment_items do |t|
      t.references :course, null: false, foreign_key: { on_delete: :cascade }
      t.string :title, null: false, limit: 30
      t.float :weight, null: false

      t.timestamps
    end

    add_index :assessment_items, [ :course_id, :title ], unique: true
  end
end
