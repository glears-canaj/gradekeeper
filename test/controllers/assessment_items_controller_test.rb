require "test_helper"

class AssessmentItemsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @instructor1 = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.aic@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @instructor2 = User.create!(
      name: "Mirela", surname: "Shehu", email: "mirela.aic@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @course = Course.create!(
      instructor: @instructor1, code: "CS601", name: "Compilers", semester: "Fall2026"
    )
    @item = AssessmentItem.create!(course: @course, title: "Midterm", weight: 0.4)
  end

  test "owning instructor can create, update, and delete assessment items" do
    sign_in_as(@instructor1)

    # Warning is shown when total weight is below 100%.
    get course_path(@course)
    assert_response :success
    assert_includes response.body, "40.0%"

    assert_difference -> { @course.assessment_items.count }, 1 do
      post course_assessment_items_path(@course), params: {
        assessment_item: { title: "Final Exam", weight: 0.6 }
      }
    end
    assert_redirected_to course_path(@course)

    final_item = @course.assessment_items.find_by!(title: "Final Exam")

    # Exceeding 100% is rejected with 422.
    assert_no_difference -> { @course.assessment_items.count } do
      post course_assessment_items_path(@course), params: {
        assessment_item: { title: "Bonus Quiz", weight: 0.1 }
      }
    end
    assert_response :unprocessable_entity
    assert_includes response.body, "100%"

    patch course_assessment_item_path(@course, final_item), params: {
      assessment_item: { title: "Final Exam", weight: 0.5 }
    }
    assert_redirected_to course_path(@course)
    assert_in_delta 0.5, final_item.reload.weight, 1e-6

    assert_difference -> { @course.assessment_items.count }, -1 do
      delete course_assessment_item_path(@course, final_item)
    end
    assert_redirected_to course_path(@course)
  end

  test "another instructor cannot manage assessment items on a course they do not own" do
    sign_in_as(@instructor2)

    assert_no_difference -> { @course.assessment_items.count } do
      post course_assessment_items_path(@course), params: {
        assessment_item: { title: "Hijack", weight: 0.2 }
      }
    end
    assert_redirected_to courses_path
  end
end
