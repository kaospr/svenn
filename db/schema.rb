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

ActiveRecord::Schema[8.1].define(version: 2026_03_16_140806) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "answers", force: :cascade do |t|
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.boolean "is_correct", default: false
    t.integer "order_position"
    t.bigint "question_id", null: false
    t.datetime "updated_at", null: false
    t.index ["question_id"], name: "index_answers_on_question_id"
  end

  create_table "homework_attempts", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.bigint "homework_id", null: false
    t.datetime "reading_completed_at"
    t.datetime "started_at", null: false
    t.integer "time_spent_reading_seconds"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["homework_id"], name: "index_homework_attempts_on_homework_id"
    t.index ["user_id", "homework_id"], name: "index_homework_attempts_on_user_id_and_homework_id"
    t.index ["user_id"], name: "index_homework_attempts_on_user_id"
  end

  create_table "homeworks", force: :cascade do |t|
    t.jsonb "ai_generation_params", default: {}
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.integer "difficulty", default: 0
    t.integer "estimated_duration_minutes", default: 15
    t.datetime "scheduled_for", null: false
    t.datetime "started_at"
    t.integer "status", default: 0
    t.bigint "subject_id", null: false
    t.text "summary"
    t.string "title", null: false
    t.bigint "topic_id"
    t.datetime "updated_at", null: false
    t.index ["scheduled_for"], name: "index_homeworks_on_scheduled_for"
    t.index ["subject_id", "status"], name: "index_homeworks_on_subject_id_and_status"
    t.index ["subject_id"], name: "index_homeworks_on_subject_id"
    t.index ["topic_id"], name: "index_homeworks_on_topic_id"
  end

  create_table "knowledge_test_attempts", force: :cascade do |t|
    t.jsonb "ai_feedback", default: {}
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.bigint "knowledge_test_id", null: false
    t.decimal "score", precision: 5, scale: 2
    t.datetime "started_at", null: false
    t.jsonb "topic_scores", default: {}
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["knowledge_test_id"], name: "index_knowledge_test_attempts_on_knowledge_test_id"
    t.index ["user_id"], name: "index_knowledge_test_attempts_on_user_id"
  end

  create_table "knowledge_tests", force: :cascade do |t|
    t.datetime "available_until"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "passing_score", default: 70
    t.jsonb "results_analysis", default: {}
    t.datetime "scheduled_for", null: false
    t.integer "status", default: 0
    t.bigint "subject_id", null: false
    t.integer "test_type", default: 0
    t.string "title", null: false
    t.jsonb "topics_covered", default: []
    t.datetime "updated_at", null: false
    t.index ["subject_id", "status"], name: "index_knowledge_tests_on_subject_id_and_status"
    t.index ["subject_id"], name: "index_knowledge_tests_on_subject_id"
  end

  create_table "learning_goals", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "description", null: false
    t.integer "priority", default: 0
    t.decimal "progress_percentage", precision: 5, scale: 2, default: "0.0"
    t.integer "status", default: 0
    t.bigint "subject_id", null: false
    t.date "target_date"
    t.datetime "updated_at", null: false
    t.index ["subject_id"], name: "index_learning_goals_on_subject_id"
  end

  create_table "learning_profiles", force: :cascade do |t|
    t.jsonb "ai_context", default: {}
    t.datetime "created_at", null: false
    t.integer "learning_style", default: 1
    t.integer "pace", default: 1
    t.text "prior_knowledge_description"
    t.integer "prior_knowledge_level", default: 1
    t.jsonb "schedule", default: {}
    t.integer "session_duration_minutes", default: 30
    t.bigint "subject_id", null: false
    t.datetime "updated_at", null: false
    t.index ["subject_id"], name: "index_learning_profiles_on_subject_id"
  end

  create_table "learning_sessions", force: :cascade do |t|
    t.string "activity_type"
    t.datetime "created_at", null: false
    t.datetime "ended_at"
    t.datetime "started_at", null: false
    t.bigint "subject_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["subject_id"], name: "index_learning_sessions_on_subject_id"
    t.index ["user_id"], name: "index_learning_sessions_on_user_id"
  end

  create_table "question_responses", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "is_correct"
    t.bigint "question_id", null: false
    t.bigint "quiz_attempt_id", null: false
    t.bigint "selected_answer_id"
    t.text "text_response"
    t.integer "time_spent_seconds"
    t.datetime "updated_at", null: false
    t.index ["question_id"], name: "index_question_responses_on_question_id"
    t.index ["quiz_attempt_id", "question_id"], name: "index_question_responses_on_quiz_attempt_id_and_question_id", unique: true
    t.index ["quiz_attempt_id"], name: "index_question_responses_on_quiz_attempt_id"
    t.index ["selected_answer_id"], name: "index_question_responses_on_selected_answer_id"
  end

  create_table "questions", force: :cascade do |t|
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.integer "difficulty", default: 1
    t.text "explanation"
    t.integer "order_position"
    t.integer "points", default: 1
    t.integer "question_type", default: 0
    t.bigint "questionable_id", null: false
    t.string "questionable_type", null: false
    t.string "topic_tag"
    t.datetime "updated_at", null: false
    t.index ["questionable_type", "questionable_id"], name: "index_questions_on_questionable"
  end

  create_table "quiz_attempts", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.bigint "homework_attempt_id", null: false
    t.bigint "quiz_id", null: false
    t.decimal "score", precision: 5, scale: 2
    t.datetime "started_at", null: false
    t.datetime "updated_at", null: false
    t.index ["homework_attempt_id"], name: "index_quiz_attempts_on_homework_attempt_id"
    t.index ["quiz_id"], name: "index_quiz_attempts_on_quiz_id"
  end

  create_table "quizzes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "homework_id", null: false
    t.integer "passing_score", default: 70
    t.boolean "show_correct_answers", default: true
    t.boolean "shuffle_questions", default: true
    t.integer "time_limit_minutes"
    t.datetime "updated_at", null: false
    t.index ["homework_id"], name: "index_quizzes_on_homework_id"
  end

  create_table "reading_contents", force: :cascade do |t|
    t.text "content", null: false
    t.integer "content_format", default: 0
    t.datetime "created_at", null: false
    t.integer "estimated_read_time_minutes"
    t.bigint "homework_id", null: false
    t.jsonb "key_concepts", default: []
    t.datetime "updated_at", null: false
    t.integer "word_count"
    t.index ["homework_id"], name: "index_reading_contents_on_homework_id"
  end

  create_table "subjects", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "started_at"
    t.integer "status", default: 0, null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_subjects_on_user_id"
  end

  create_table "topics", force: :cascade do |t|
    t.jsonb "ai_metadata", default: {}
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "mastery_level", default: 0
    t.string "name", null: false
    t.integer "order_position"
    t.bigint "subject_id", null: false
    t.datetime "updated_at", null: false
    t.index ["subject_id", "name"], name: "index_topics_on_subject_id_and_name", unique: true
    t.index ["subject_id"], name: "index_topics_on_subject_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name", null: false
    t.string "password_digest", null: false
    t.jsonb "preferences", default: {}
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "answers", "questions"
  add_foreign_key "homework_attempts", "homeworks"
  add_foreign_key "homework_attempts", "users"
  add_foreign_key "homeworks", "subjects"
  add_foreign_key "homeworks", "topics"
  add_foreign_key "knowledge_test_attempts", "knowledge_tests"
  add_foreign_key "knowledge_test_attempts", "users"
  add_foreign_key "knowledge_tests", "subjects"
  add_foreign_key "learning_goals", "subjects"
  add_foreign_key "learning_profiles", "subjects"
  add_foreign_key "learning_sessions", "subjects"
  add_foreign_key "learning_sessions", "users"
  add_foreign_key "question_responses", "answers", column: "selected_answer_id"
  add_foreign_key "question_responses", "questions"
  add_foreign_key "question_responses", "quiz_attempts"
  add_foreign_key "quiz_attempts", "homework_attempts"
  add_foreign_key "quiz_attempts", "quizzes"
  add_foreign_key "quizzes", "homeworks"
  add_foreign_key "reading_contents", "homeworks"
  add_foreign_key "subjects", "users"
  add_foreign_key "topics", "subjects"
end
