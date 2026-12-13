# Gradekeeper

CS403 (Engineering Advanced Web Applications) coursework: a grade-keeping web application and JSON API built with Ruby on Rails 8.1.

## Live URL

https://gradekeeper-7ut3.onrender.com/

## Requirements

- Ruby 4.0+ (or Ruby 3.3+ compatible with Rails 8.1)
- Bundler
- SQLite3 (development and test)
- PostgreSQL (production on Render)

## Local Setup

```powershell
cd gradekeeper
bundle config set --local without production
bundle install
ruby bin/rails db:prepare
ruby bin/rails db:seed
```

## Run Locally

```powershell
ruby bin/rails server
```

Open `http://localhost:3000`


## Run Tests

```powershell
ruby bin/rails test
```

## Demo Logins

Seeded via `db/seeds.rb` (idempotent, safe to run repeatedly):

- **Instructors** (password: `Lecturer2026`):
  - `arben.dervishi@unyt.edu.al`
  - `mirela.shehu@unyt.edu.al`
- **Students** (password: `Student2026`):
  - `andi.marku@unyt.edu.al`
  - `besa.leka@unyt.edu.al`
  - `dorian.prifti@unyt.edu.al`
  - `elira.gjoni@unyt.edu.al`
  - `fatjon.cela@unyt.edu.al`
  - `gresa.bardhi@unyt.edu.al`
  - `ilir.toska@unyt.edu.al`
  - `jonida.rama@unyt.edu.al`
  - `klevis.ndreu@unyt.edu.al`
  - `megi.sula@unyt.edu.al`
  - `orges.lleshi@unyt.edu.al`
  - `sara.zeneli@unyt.edu.al`

## JSON API (`/api/v1`)

All protected endpoints use `Authorization: Bearer <token>`. Tokens expire after 24 hours and are invalidated if the user changes their password.

### 1. Obtain a bearer token

```bash
curl -X POST http://localhost:3000/api/v1/sessions \
  -H "Content-Type: application/json" \
  -d '{"email":"arben.dervishi@unyt.edu.al","password":"Lecturer2026"}'
```

### 2. Students ICRUD (instructor only)

```bash
# List students
curl http://localhost:3000/api/v1/students \
  -H "Authorization: Bearer <TOKEN>"

# Create a student
curl -X POST http://localhost:3000/api/v1/students \
  -H "Authorization: Bearer <TOKEN>" \
  -H "Content-Type: application/json" \
  -d '{"student":{"name":"Era","surname":"Kola","email":"era.kola@unyt.edu.al","password":"Student2026","password_confirmation":"Student2026"}}'

# Show / Update / Delete a student
curl http://localhost:3000/api/v1/students/<ID> -H "Authorization: Bearer <TOKEN>"
curl -X PATCH http://localhost:3000/api/v1/students/<ID> \
  -H "Authorization: Bearer <TOKEN>" \
  -H "Content-Type: application/json" \
  -d '{"student":{"surname":"Kola-D"}}'
curl -X DELETE http://localhost:3000/api/v1/students/<ID> -H "Authorization: Bearer <TOKEN>"
```

### 3. Student transcript (instructor for any student, or student for self)

```bash
curl "http://localhost:3000/api/v1/transcript?student_id=<ID>&start_semester=Fall2025&end_semester=Fall2026" \
  -H "Authorization: Bearer <TOKEN>"
```

### 4. Submit grades in a single transaction (instructor only)

```bash
curl -X POST http://localhost:3000/api/v1/grades \
  -H "Authorization: Bearer <TOKEN>" \
  -H "Content-Type: application/json" \
  -d '{"grades":[{"student_id":<ID>,"course_code":"CS403","semester":"Fall 2026","assessment_title":"Project","grade":90}]}'
```

### 5. Public course statistics

```bash
curl http://localhost:3000/courses/<COURSE_ID>/statistics \
  -H "Accept: application/json"
```

## Documentation

The project report is stored in `docs/project_report.pdf`.
