# Idempotent seed data for Gradekeeper.
# Safe to run repeatedly on every Render build.

INSTRUCTOR_PASSWORD = "Lecturer2026"
STUDENT_PASSWORD = "Student2026"

instructors_data = [
  { email: "arben.dervishi@unyt.edu.al", name: "Arben", surname: "Dervishi" },
  { email: "mirela.shehu@unyt.edu.al", name: "Mirela", surname: "Shehu" }
]

instructors = instructors_data.map do |attrs|
  User.find_or_create_by!(email: attrs[:email]) do |u|
    u.name = attrs[:name]
    u.surname = attrs[:surname]
    u.role = "instructor"
    u.password = INSTRUCTOR_PASSWORD
    u.password_confirmation = INSTRUCTOR_PASSWORD
  end
end

students_data = [
  { email: "andi.marku@unyt.edu.al", name: "Andi", surname: "Marku" },
  { email: "besa.leka@unyt.edu.al", name: "Besa", surname: "Leka" },
  { email: "dorian.prifti@unyt.edu.al", name: "Dorian", surname: "Prifti" },
  { email: "elira.gjoni@unyt.edu.al", name: "Elira", surname: "Gjoni" },
  { email: "fatjon.cela@unyt.edu.al", name: "Fatjon", surname: "Cela" },
  { email: "gresa.bardhi@unyt.edu.al", name: "Gresa", surname: "Bardhi" },
  { email: "ilir.toska@unyt.edu.al", name: "Ilir", surname: "Toska" },
  { email: "jonida.rama@unyt.edu.al", name: "Jonida", surname: "Rama" },
  { email: "klevis.ndreu@unyt.edu.al", name: "Klevis", surname: "Ndreu" },
  { email: "megi.sula@unyt.edu.al", name: "Megi", surname: "Sula" },
  { email: "orges.lleshi@unyt.edu.al", name: "Orges", surname: "Lleshi" },
  { email: "sara.zeneli@unyt.edu.al", name: "Sara", surname: "Zeneli" }
]

students = students_data.map do |attrs|
  User.find_or_create_by!(email: attrs[:email]) do |u|
    u.name = attrs[:name]
    u.surname = attrs[:surname]
    u.role = "student"
    u.password = STUDENT_PASSWORD
    u.password_confirmation = STUDENT_PASSWORD
  end
end

# 12 courses spread across 6 semesters (Summer2025 through Fall2026).
# Summer2025 falls outside the "last five semesters" window relative to Fall2026.
courses_data = [
  {
    code: "CS101", name: "Introduction to Programming", semester: "Summer2025",
    instructor: instructors[0], enrollment_count: 5,
    catalog_data: "Covers fundamental programming concepts including variables, control flow, functions, and basic data structures using Python.",
    partial: false
  },
  {
    code: "CS102", name: "Discrete Mathematics", semester: "Summer2025",
    instructor: instructors[1], enrollment_count: 4,
    catalog_data: "Introduces logic, set theory, combinatorics, graph theory, and mathematical proofs for computer science.",
    partial: false
  },
  {
    code: "CS201", name: "Data Structures", semester: "Fall2025",
    instructor: instructors[0], enrollment_count: 7,
    catalog_data: "Covers the analysis, design, and implementation of arrays, stacks, queues, linked lists, trees, heaps, and graphs.",
    partial: false
  },
  {
    code: "CS202", name: "Computer Architecture", semester: "Fall2025",
    instructor: instructors[1], enrollment_count: 3,
    catalog_data: "Explores digital logic, instruction set architecture, pipelining, memory hierarchies, and I/O systems.",
    partial: false
  },
  {
    code: "CS210", name: "Database Systems", semester: "Winter2026",
    instructor: instructors[0], enrollment_count: 6,
    catalog_data: "Relational data modeling, SQL, normalization, indexing, transaction management, and query optimization.",
    partial: false
  },
  {
    code: "CS220", name: "Operating Systems", semester: "Winter2026",
    instructor: instructors[1], enrollment_count: 5,
    catalog_data: "Processes, threads, CPU scheduling, synchronization, deadlocks, virtual memory, and file systems.",
    partial: false
  },
  {
    code: "CS301", name: "Algorithms", semester: "Spring2026",
    instructor: instructors[0], enrollment_count: 8,
    catalog_data: "Divide and conquer, greedy algorithms, dynamic programming, graph algorithms, and NP-completeness.",
    partial: false
  },
  {
    code: "CS305", name: "Computer Networks", semester: "Spring2026",
    instructor: instructors[1], enrollment_count: 4,
    catalog_data: "Layered network architectures, TCP/IP, routing protocols, congestion control, and network security basics.",
    partial: false
  },
  {
    code: "CS310", name: "Software Engineering", semester: "Summer2026",
    instructor: instructors[0], enrollment_count: 6,
    catalog_data: "Requirements analysis, software architecture, design patterns, automated testing, and version control workflows.",
    partial: false
  },
  {
    code: "CS320", name: "Human-Computer Interaction", semester: "Summer2026",
    instructor: instructors[1], enrollment_count: 3,
    catalog_data: "User-centered design, prototyping, usability evaluation, and accessibility guidelines for web applications.",
    partial: false
  },
  {
    code: "CS403", name: "Advanced Web Applications", semester: "Fall2026",
    instructor: instructors[0], enrollment_count: 7,
    catalog_data: "Full-stack web engineering with Ruby on Rails, RESTful APIs, authentication, testing, and cloud deployment.",
    partial: true
  },
  {
    code: "CS410", name: "Distributed Systems", semester: "Fall2026",
    instructor: instructors[1], enrollment_count: 5,
    catalog_data: "Consensus protocols, replication, fault tolerance, distributed storage, and microservice communication.",
    partial: true
  }
]

standard_assessments = [
  { title: "Midterm", weight: 0.25 },
  { title: "Assignment 1", weight: 0.15 },
  { title: "Project", weight: 0.25 },
  { title: "Final Exam", weight: 0.35 }
]

courses = courses_data.map do |attrs|
  course = Course.find_or_create_by!(code: attrs[:code]) do |c|
    c.name = attrs[:name]
    c.semester = attrs[:semester]
    c.instructor = attrs[:instructor]
    c.catalog_data = attrs[:catalog_data]
  end

  standard_assessments.each do |item_attrs|
    AssessmentItem.find_or_create_by!(course: course, title: item_attrs[:title]) do |item|
      item.weight = item_attrs[:weight]
    end
  end

  [ course, attrs[:enrollment_count], attrs[:partial] ]
end

# Deterministic grade generator so repeated seeds stay consistent.
base_scores = [ 68, 74, 79, 82, 85, 88, 91, 95, 72, 77, 84, 90 ]

courses.each_with_index do |(course, enrollment_count, partial), course_idx|
  enrolled_students = enrollment_count.times.map do |offset|
    students[(course_idx * 2 + offset) % students.length]
  end
  items = course.assessment_items.order(:id).to_a
  graded_items = partial ? items.first(2) : items

  enrolled_students.each_with_index do |student, student_idx|
    enrollment = Enrollment.find_or_create_by!(student: student, course: course)

    graded_items.each_with_index do |item, item_idx|
      score = base_scores[(course_idx + student_idx * 3 + item_idx * 2) % base_scores.length]
      # Give occasional bonus points above 100 to exercise the 0..120 scale.
      score = 105 if course_idx == 2 && student_idx == 0 && item_idx == 2

      Grade.find_or_create_by!(enrollment: enrollment, assessment_item: item) do |grade|
        grade.value = score
      end
    end
  end
end

puts "Seeded: #{User.instructor.count} instructors, #{User.student.count} students, " \
     "#{Course.count} courses, #{Enrollment.count} enrollments, " \
     "#{AssessmentItem.count} assessment items, #{Grade.count} grades."
