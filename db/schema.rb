# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_12_211239) do
  create_table "assessment_items", force: :cascade do |t|
    t.integer "course_id", null: false
    t.string "title", limit: 30, null: false
    t.float "weight", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["course_id", "title"], name: "index_assessment_items_on_course_id_and_title", unique: true
    t.index ["course_id"], name: "index_assessment_items_on_course_id"
  end

  create_table "courses", force: :cascade do |t|
    t.integer "instructor_id", null: false
    t.string "code", limit: 6, null: false
    t.string "name", limit: 50, null: false
    t.string "semester", limit: 10, null: false
    t.text "catalog_data"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_courses_on_code", unique: true
    t.index ["instructor_id"], name: "index_courses_on_instructor_id"
  end

  create_table "enrollments", force: :cascade do |t|
    t.integer "student_id", null: false
    t.integer "course_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["course_id"], name: "index_enrollments_on_course_id"
    t.index ["student_id", "course_id"], name: "index_enrollments_on_student_id_and_course_id", unique: true
    t.index ["student_id"], name: "index_enrollments_on_student_id"
  end

  create_table "grades", force: :cascade do |t|
    t.integer "enrollment_id", null: false
    t.integer "assessment_item_id", null: false
    t.integer "value", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["assessment_item_id"], name: "index_grades_on_assessment_item_id"
    t.index ["enrollment_id", "assessment_item_id"], name: "index_grades_on_enrollment_id_and_assessment_item_id", unique: true
    t.index ["enrollment_id"], name: "index_grades_on_enrollment_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "name", limit: 30, null: false
    t.string "surname", limit: 30, null: false
    t.string "role", default: "student", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "LOWER(email)", name: "index_users_on_lower_email", unique: true
  end

  add_foreign_key "assessment_items", "courses", on_delete: :cascade
  add_foreign_key "courses", "users", column: "instructor_id"
  add_foreign_key "enrollments", "courses", on_delete: :cascade
  add_foreign_key "enrollments", "users", column: "student_id", on_delete: :cascade
  add_foreign_key "grades", "assessment_items", on_delete: :cascade
  add_foreign_key "grades", "enrollments", on_delete: :cascade
  add_foreign_key "sessions", "users", on_delete: :cascade
end
