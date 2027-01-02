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

ActiveRecord::Schema[8.1].define(version: 2026_10_26_100000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "citext"
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pgcrypto"

  create_table "abc_dropdown_options", force: :cascade do |t|
    t.integer "category", null: false
    t.datetime "created_at", null: false
    t.integer "display_order", null: false
    t.boolean "is_active", default: true, null: false
    t.boolean "is_other", default: false, null: false
    t.string "label", null: false
    t.datetime "updated_at", null: false
    t.index ["category", "display_order"], name: "index_abc_dropdown_options_on_category_and_display_order"
    t.index ["category", "is_active"], name: "index_abc_dropdown_options_on_category_and_is_active"
    t.index ["category", "is_other"], name: "index_abc_dropdown_options_on_category_and_is_other", unique: true, where: "(is_other = true)"
  end

  create_table "ablls_assessments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "assessment_cycle_id", null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.uuid "staff_member_id", null: false
    t.datetime "started_at"
    t.string "status", default: "draft", null: false
    t.datetime "updated_at", null: false
    t.index ["assessment_cycle_id"], name: "index_ablls_assessments_on_assessment_cycle_id"
    t.index ["assessment_cycle_id"], name: "index_ablls_assessments_on_assessment_cycle_id_unique", unique: true
    t.index ["discarded_at"], name: "index_ablls_assessments_on_discarded_at"
    t.index ["staff_member_id"], name: "index_ablls_assessments_on_staff_member_id"
    t.index ["status"], name: "index_ablls_assessments_on_status"
  end

  create_table "ablls_domains", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "discarded_at"
    t.boolean "is_active", default: true, null: false
    t.string "name", null: false
    t.integer "position", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_ablls_domains_on_code", unique: true
    t.index ["discarded_at"], name: "index_ablls_domains_on_discarded_at"
    t.index ["is_active"], name: "index_ablls_domains_on_is_active"
    t.index ["position"], name: "index_ablls_domains_on_position"
  end

  create_table "ablls_responses", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "ablls_assessment_id", null: false
    t.uuid "ablls_skill_item_id", null: false
    t.datetime "created_at", null: false
    t.text "note"
    t.string "score"
    t.datetime "updated_at", null: false
    t.index ["ablls_assessment_id", "ablls_skill_item_id"], name: "idx_ablls_responses_unique_assessment_item", unique: true
    t.index ["ablls_assessment_id"], name: "index_ablls_responses_on_ablls_assessment_id"
    t.index ["ablls_skill_item_id"], name: "index_ablls_responses_on_ablls_skill_item_id"
    t.check_constraint "score IS NULL OR (score::text = ANY (ARRAY['0'::character varying, '1'::character varying, '2'::character varying, 'not_applicable'::character varying]::text[]))", name: "chk_ablls_response_score_valid"
  end

  create_table "ablls_skill_items", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "ablls_domain_id", null: false
    t.datetime "created_at", null: false
    t.text "description", null: false
    t.datetime "discarded_at"
    t.string "identifier", null: false
    t.boolean "is_active", default: true, null: false
    t.integer "position", null: false
    t.datetime "updated_at", null: false
    t.index ["ablls_domain_id"], name: "index_ablls_skill_items_on_ablls_domain_id"
    t.index ["discarded_at"], name: "index_ablls_skill_items_on_discarded_at"
    t.index ["identifier"], name: "index_ablls_skill_items_on_identifier", unique: true
    t.index ["is_active"], name: "index_ablls_skill_items_on_is_active"
    t.index ["position"], name: "index_ablls_skill_items_on_position"
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "assessment_cycles", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.date "completed_on"
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.date "started_on", null: false
    t.string "status", default: "in_progress", null: false
    t.uuid "student_id", null: false
    t.datetime "updated_at", null: false
    t.index ["discarded_at"], name: "index_assessment_cycles_on_discarded_at"
    t.index ["student_id", "status"], name: "index_assessment_cycles_on_student_id_and_status"
    t.index ["student_id"], name: "index_assessment_cycles_on_student_id"
  end

  create_table "audit_logs", force: :cascade do |t|
    t.string "action", null: false
    t.jsonb "change_data", default: {}
    t.datetime "created_at", null: false
    t.jsonb "metadata", default: {}
    t.string "resource_id"
    t.string "resource_type", null: false
    t.bigint "user_id"
    t.index ["action"], name: "index_audit_logs_on_action"
    t.index ["created_at"], name: "index_audit_logs_on_created_at"
    t.index ["resource_id"], name: "index_audit_logs_on_resource_id"
    t.index ["resource_type"], name: "index_audit_logs_on_resource_type"
    t.index ["user_id"], name: "index_audit_logs_on_user_id"
  end

  create_table "behavior_assessments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "assessment_cycle_id", null: false
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.datetime "started_at"
    t.string "status", default: "draft", null: false
    t.datetime "submitted_at"
    t.datetime "updated_at", null: false
    t.index ["assessment_cycle_id"], name: "index_behavior_assessments_on_assessment_cycle_id", unique: true
    t.index ["discarded_at"], name: "index_behavior_assessments_on_discarded_at"
    t.index ["status"], name: "index_behavior_assessments_on_status"
  end

  create_table "behavior_incidents", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "additional_notes"
    t.text "antecedent", null: false
    t.text "behavior_definition", null: false
    t.string "behavior_name", null: false
    t.integer "category", default: 0, null: false
    t.text "consequence", null: false
    t.datetime "created_at", null: false
    t.integer "frequency", default: 0, null: false
    t.integer "intensity", default: 0, null: false
    t.string "location", null: false
    t.datetime "occurred_at", null: false
    t.uuid "staff_member_id"
    t.uuid "student_goal_id"
    t.uuid "student_id", null: false
    t.uuid "therapy_session_id"
    t.datetime "updated_at", null: false
    t.index ["staff_member_id"], name: "index_behavior_incidents_on_staff_member_id"
    t.index ["student_goal_id"], name: "index_behavior_incidents_on_student_goal_id"
    t.index ["student_id", "occurred_at"], name: "index_behavior_incidents_on_student_id_and_occurred_at"
    t.index ["student_id"], name: "index_behavior_incidents_on_student_id"
    t.index ["therapy_session_id"], name: "index_behavior_incidents_on_therapy_session_id"
  end

  create_table "behavior_target_assessments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "behavior_assessment_id", null: false
    t.string "behavior_name", null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.string "dominant_function"
    t.jsonb "fast_responses", default: {}
    t.jsonb "function_scores", default: {}
    t.string "hypothesized_function"
    t.jsonb "mass_responses", default: {}
    t.jsonb "risk_indicators", default: {}
    t.string "status", default: "draft", null: false
    t.datetime "updated_at", null: false
    t.index ["behavior_assessment_id"], name: "index_behavior_target_assessments_on_behavior_assessment_id"
    t.index ["discarded_at"], name: "index_behavior_target_assessments_on_discarded_at"
    t.index ["status"], name: "index_behavior_target_assessments_on_status"
  end

  create_table "fast_assessments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "assessment_cycle_id"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.jsonb "responses", default: {}
    t.jsonb "risk_indicators", default: {}
    t.string "status", default: "draft"
    t.uuid "student_id", null: false
    t.uuid "teacher_id"
    t.datetime "updated_at", null: false
    t.index ["assessment_cycle_id"], name: "index_fast_assessments_on_assessment_cycle_id"
    t.index ["student_id", "status"], name: "index_fast_assessments_on_student_id_and_status"
    t.index ["student_id"], name: "index_fast_assessments_on_student_id"
    t.index ["teacher_id"], name: "index_fast_assessments_on_teacher_id"
  end

  create_table "form_configurations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "field_schema", default: {}, null: false
    t.string "form_name", null: false
    t.integer "form_type", null: false
    t.boolean "is_default", default: false, null: false
    t.string "organization_name"
    t.date "revision_date"
    t.integer "revision_number", default: 1, null: false
    t.datetime "updated_at", null: false
    t.index ["field_schema"], name: "index_form_configurations_on_field_schema", using: :gin
    t.index ["form_type"], name: "index_form_configurations_on_form_type"
  end

  create_table "form_submissions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.bigint "form_configuration_id", null: false
    t.string "status", default: "draft", null: false
    t.uuid "submittable_id", null: false
    t.string "submittable_type", null: false
    t.datetime "submitted_at"
    t.datetime "updated_at", null: false
    t.jsonb "values", default: {}, null: false
    t.index ["discarded_at"], name: "index_form_submissions_on_discarded_at"
    t.index ["form_configuration_id"], name: "index_form_submissions_on_form_configuration_id"
    t.index ["status"], name: "index_form_submissions_on_status"
    t.index ["submittable_type", "submittable_id"], name: "index_form_submissions_on_submittable"
    t.index ["submittable_type", "submittable_id"], name: "index_form_submissions_on_submittable_type_and_submittable_id", unique: true
    t.index ["values"], name: "index_form_submissions_on_values", using: :gin
    t.check_constraint "status::text = ANY (ARRAY['draft'::character varying, 'submitted'::character varying, 'finalized'::character varying]::text[])", name: "form_submissions_status_check"
  end

  create_table "goal_domains", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "discarded_at"
    t.integer "display_order", default: 0, null: false
    t.boolean "is_active", default: true, null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["discarded_at"], name: "index_goal_domains_on_discarded_at"
    t.index ["display_order"], name: "index_goal_domains_on_display_order"
    t.index ["is_active"], name: "index_goal_domains_on_is_active"
    t.index ["name"], name: "index_goal_domains_on_name", unique: true
  end

  create_table "goal_mastery_checks", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "approving_director_id"
    t.datetime "created_at", null: false
    t.uuid "initiating_teacher_id"
    t.text "rejection_reason"
    t.string "status"
    t.uuid "student_goal_id", null: false
    t.datetime "updated_at", null: false
    t.index ["student_goal_id"], name: "index_goal_mastery_checks_on_student_goal_id"
  end

  create_table "goal_mastery_verifications", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.uuid "goal_mastery_check_id", null: false
    t.text "notes"
    t.string "outcome"
    t.string "prompt_used"
    t.datetime "updated_at", null: false
    t.uuid "verifying_teacher_id"
    t.index ["goal_mastery_check_id"], name: "index_goal_mastery_verifications_on_goal_mastery_check_id"
  end

  create_table "goals", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "applicable_therapy_groups", default: [], array: true
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "discarded_at"
    t.uuid "goal_domain_id", null: false
    t.string "goal_type", null: false
    t.boolean "is_active", default: true, null: false
    t.jsonb "mastery_criteria", default: {}
    t.string "name", null: false
    t.string "suggested_age_range"
    t.datetime "updated_at", null: false
    t.index ["applicable_therapy_groups"], name: "index_goals_on_applicable_therapy_groups", using: :gin
    t.index ["discarded_at"], name: "index_goals_on_discarded_at"
    t.index ["goal_domain_id"], name: "index_goals_on_goal_domain_id"
  end

  create_table "guardians", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "full_name", null: false
    t.string "phone"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["user_id"], name: "index_guardians_on_user_id"
  end

  create_table "home_observations", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.uuid "guardian_id", null: false
    t.date "observed_on", null: false
    t.uuid "student_id", null: false
    t.datetime "submitted_at", null: false
    t.datetime "updated_at", null: false
    t.index ["guardian_id"], name: "index_home_observations_on_guardian_id"
    t.index ["student_id", "observed_on"], name: "index_home_observations_on_student_id_and_observed_on"
    t.index ["student_id"], name: "index_home_observations_on_student_id"
  end

  create_table "internal_student_notes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.bigint "author_id", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.boolean "internal_flag", default: true, null: false
    t.datetime "recorded_at", null: false
    t.uuid "student_id", null: false
    t.datetime "updated_at", null: false
    t.index ["author_id"], name: "index_internal_student_notes_on_author_id"
    t.index ["internal_flag"], name: "index_internal_student_notes_on_internal_flag"
    t.index ["student_id", "recorded_at"], name: "index_internal_student_notes_on_student_id_and_recorded_at"
    t.index ["student_id"], name: "index_internal_student_notes_on_student_id"
  end

  create_table "iup_signatures", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.uuid "iup_id", null: false
    t.text "signature_evidence"
    t.datetime "signed_at", null: false
    t.string "signer_role", null: false
    t.bigint "signer_user_id", null: false
    t.datetime "updated_at", null: false
    t.index ["iup_id", "signer_role"], name: "index_iup_signatures_on_iup_id_and_signer_role", unique: true
    t.index ["iup_id"], name: "index_iup_signatures_on_iup_id"
    t.index ["signed_at"], name: "index_iup_signatures_on_signed_at"
    t.index ["signer_user_id"], name: "index_iup_signatures_on_signer_user_id"
    t.check_constraint "signer_role::text = ANY (ARRAY['program_director'::character varying, 'guardian'::character varying]::text[])", name: "iup_signatures_signer_role_check"
  end

  create_table "iups", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "assessment_cycle_id"
    t.datetime "created_at", null: false
    t.bigint "created_by_user_id"
    t.datetime "discarded_at"
    t.bigint "finalized_by_user_id"
    t.date "finalized_on"
    t.string "status", default: "draft", null: false
    t.uuid "student_id", null: false
    t.datetime "updated_at", null: false
    t.index ["assessment_cycle_id"], name: "index_iups_on_assessment_cycle_id"
    t.index ["created_by_user_id"], name: "index_iups_on_created_by_user_id"
    t.index ["discarded_at"], name: "index_iups_on_discarded_at"
    t.index ["finalized_by_user_id"], name: "index_iups_on_finalized_by_user_id"
    t.index ["finalized_on"], name: "index_iups_on_finalized_on"
    t.index ["student_id", "status"], name: "index_iups_on_student_active", where: "((status)::text = 'active'::text)"
    t.index ["student_id", "status"], name: "index_iups_on_student_draft", unique: true, where: "((status)::text = 'draft'::text)"
    t.index ["student_id"], name: "index_iups_on_student_id"
  end

  create_table "mass_assessments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "assessment_cycle_id"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.jsonb "responses", default: {}
    t.jsonb "scores", default: {}
    t.string "status", default: "draft"
    t.uuid "student_id", null: false
    t.uuid "teacher_id"
    t.datetime "updated_at", null: false
    t.index ["assessment_cycle_id"], name: "index_mass_assessments_on_assessment_cycle_id"
    t.index ["student_id", "status"], name: "index_mass_assessments_on_student_id_and_status"
    t.index ["student_id"], name: "index_mass_assessments_on_student_id"
    t.index ["teacher_id"], name: "index_mass_assessments_on_teacher_id"
  end

  create_table "notifications", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.text "payload_reference", null: false
    t.datetime "read_at", precision: nil
    t.bigint "recipient_user_id", null: false
    t.string "type", null: false
    t.index ["read_at"], name: "index_notifications_on_read_at"
    t.index ["recipient_user_id"], name: "index_notifications_on_recipient_user_id"
  end

  create_table "parent_communications", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.string "direction", null: false
    t.uuid "guardian_id", null: false
    t.string "kind", default: "general", null: false
    t.datetime "read_at"
    t.bigint "sender_user_id", null: false
    t.datetime "sent_at", null: false
    t.uuid "student_id", null: false
    t.datetime "updated_at", null: false
    t.index ["guardian_id", "direction", "read_at"], name: "idx_on_guardian_id_direction_read_at_9b2c37a460"
    t.index ["guardian_id"], name: "index_parent_communications_on_guardian_id"
    t.index ["sender_user_id"], name: "index_parent_communications_on_sender_user_id"
    t.index ["student_id", "sent_at"], name: "index_parent_communications_on_student_id_and_sent_at"
    t.index ["student_id"], name: "index_parent_communications_on_student_id"
    t.check_constraint "direction::text = ANY (ARRAY['inbound'::character varying, 'outbound'::character varying]::text[])", name: "parent_communications_direction_check"
    t.check_constraint "kind::text = ANY (ARRAY['progress_update'::character varying, 'general'::character varying, 'alert'::character varying]::text[])", name: "parent_communications_kind_check"
  end

  create_table "permissions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "action", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.string "resource", null: false
    t.datetime "updated_at", null: false
  end

  create_table "preference_assessments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "assessment_cycle_id", null: false
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.string "status", default: "draft", null: false
    t.datetime "submitted_at"
    t.datetime "updated_at", null: false
    t.index ["assessment_cycle_id"], name: "index_preference_assessments_on_assessment_cycle_id", unique: true
    t.index ["discarded_at"], name: "index_preference_assessments_on_discarded_at"
  end

  create_table "preference_inventory_items", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "category", null: false
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.boolean "is_active", default: true, null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["category", "name"], name: "index_preference_inventory_items_on_category_and_name", unique: true
    t.index ["discarded_at"], name: "index_preference_inventory_items_on_discarded_at"
    t.index ["is_active"], name: "index_preference_inventory_items_on_is_active"
  end

  create_table "preference_observations", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.boolean "approached", default: false, null: false
    t.decimal "combined_score", precision: 8, scale: 3, default: "0.0", null: false
    t.string "context", null: false
    t.datetime "created_at", null: false
    t.string "custom_item_category"
    t.string "custom_item_name"
    t.datetime "discarded_at"
    t.integer "duration_seconds", default: 0, null: false
    t.integer "frequency_count", default: 0, null: false
    t.text "notes"
    t.uuid "preference_assessment_id", null: false
    t.uuid "preference_inventory_item_id"
    t.integer "rank"
    t.string "tier"
    t.datetime "updated_at", null: false
    t.index ["discarded_at"], name: "index_preference_observations_on_discarded_at"
    t.index ["preference_assessment_id", "context", "custom_item_name"], name: "idx_pref_obs_unique_custom_per_context", unique: true, where: "(preference_inventory_item_id IS NULL)"
    t.index ["preference_assessment_id", "context", "preference_inventory_item_id"], name: "idx_pref_obs_unique_item_per_context", unique: true, where: "(preference_inventory_item_id IS NOT NULL)"
    t.index ["preference_assessment_id", "context", "rank"], name: "idx_pref_obs_rankings"
    t.index ["preference_assessment_id"], name: "index_preference_observations_on_preference_assessment_id"
    t.index ["preference_inventory_item_id"], name: "index_preference_observations_on_preference_inventory_item_id"
    t.check_constraint "duration_seconds >= 0", name: "chk_pref_obs_duration_non_negative"
    t.check_constraint "frequency_count >= 0", name: "chk_pref_obs_frequency_non_negative"
    t.check_constraint "preference_inventory_item_id IS NOT NULL AND custom_item_name IS NULL OR preference_inventory_item_id IS NULL AND custom_item_name IS NOT NULL", name: "chk_pref_obs_item_xor_custom"
  end

  create_table "prompt_levels", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "color", null: false
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.integer "display_order", null: false
    t.boolean "is_active", default: true, null: false
    t.string "label", null: false
    t.datetime "updated_at", null: false
    t.index ["discarded_at"], name: "index_prompt_levels_on_discarded_at"
    t.index ["display_order"], name: "index_prompt_levels_on_display_order"
    t.index ["is_active"], name: "index_prompt_levels_on_is_active"
    t.index ["label"], name: "index_prompt_levels_on_label", unique: true
  end

  create_table "role_assignments", force: :cascade do |t|
    t.datetime "assigned_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "created_at", null: false
    t.datetime "revoked_at"
    t.bigint "role_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["role_id"], name: "index_role_assignments_on_role_id"
    t.index ["user_id", "role_id", "revoked_at"], name: "idx_role_assignments_user_role_revoked"
    t.index ["user_id"], name: "index_role_assignments_on_user_id"
  end

  create_table "role_permissions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.uuid "permission_id", null: false
    t.bigint "role_id", null: false
    t.datetime "updated_at", null: false
    t.index ["permission_id"], name: "index_role_permissions_on_permission_id"
    t.index ["role_id"], name: "index_role_permissions_on_role_id"
  end

  create_table "roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.boolean "is_active", default: true, null: false
    t.boolean "is_system_critical", default: false, null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_roles_on_name", unique: true
  end

  create_table "sensory_activities", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "activity_code", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "display_order", default: 0, null: false
    t.boolean "is_active", default: true, null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["activity_code"], name: "index_sensory_activities_on_activity_code", unique: true
  end

  create_table "sensory_assessment_records", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "engagement_level"
    t.text "remark"
    t.string "response_reaction"
    t.uuid "sensory_activity_id", null: false
    t.uuid "sensory_assessment_id", null: false
    t.datetime "updated_at", null: false
    t.index ["sensory_activity_id"], name: "index_sensory_assessment_records_on_sensory_activity_id"
    t.index ["sensory_assessment_id"], name: "index_sensory_assessment_records_on_sensory_assessment_id"
  end

  create_table "sensory_assessments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "status", default: "draft", null: false
    t.uuid "student_id", null: false
    t.datetime "updated_at", null: false
    t.index ["status"], name: "index_sensory_assessments_on_status"
    t.index ["student_id"], name: "index_sensory_assessments_on_student_id"
  end

  create_table "session_block_definitions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.time "end_time", null: false
    t.boolean "is_active", default: true, null: false
    t.string "name", null: false
    t.string "round", null: false
    t.time "start_time", null: false
    t.datetime "updated_at", null: false
    t.index ["discarded_at"], name: "index_session_block_definitions_on_discarded_at"
    t.index ["is_active"], name: "index_session_block_definitions_on_is_active"
  end

  create_table "session_participants", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.integer "card_position", null: false
    t.datetime "created_at", null: false
    t.uuid "current_focus_student_goal_id"
    t.datetime "discarded_at"
    t.uuid "student_id", null: false
    t.uuid "teacher_student_assignment_id", null: false
    t.uuid "therapy_session_id", null: false
    t.datetime "updated_at", null: false
    t.index ["current_focus_student_goal_id"], name: "index_session_participants_on_current_focus_student_goal_id"
    t.index ["discarded_at"], name: "index_session_participants_on_discarded_at"
    t.index ["student_id"], name: "index_session_participants_on_student_id"
    t.index ["teacher_student_assignment_id"], name: "index_session_participants_on_teacher_student_assignment_id"
    t.index ["therapy_session_id", "card_position"], name: "idx_sp_unique_card_position_per_session", unique: true
    t.index ["therapy_session_id", "student_id"], name: "idx_sp_unique_student_per_session", unique: true
    t.index ["therapy_session_id"], name: "index_session_participants_on_therapy_session_id"
  end

  create_table "session_schedule_configs", force: :cascade do |t|
    t.time "afternoon_end_time", null: false
    t.time "afternoon_start_time", null: false
    t.datetime "created_at", null: false
    t.integer "draft_expiry_days", default: 7, null: false
    t.time "morning_end_time", null: false
    t.time "morning_start_time", null: false
    t.integer "pre_therapy_duration_minutes", default: 15, null: false
    t.integer "staff_to_student_capacity", default: 4, null: false
    t.integer "station_1_duration_minutes", default: 30, null: false
    t.integer "station_2_duration_minutes", default: 30, null: false
    t.datetime "updated_at", null: false
  end

  create_table "session_summaries", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "qualitative_notes"
    t.datetime "reviewed_at"
    t.bigint "reviewed_by_user_id"
    t.string "status", default: "draft", null: false
    t.datetime "submitted_at"
    t.uuid "therapy_session_id", null: false
    t.datetime "updated_at", null: false
    t.index ["reviewed_by_user_id"], name: "index_session_summaries_on_reviewed_by_user_id"
    t.index ["status", "submitted_at"], name: "index_session_summaries_on_status_and_submitted_at"
    t.index ["status"], name: "index_session_summaries_on_status"
    t.index ["submitted_at"], name: "index_session_summaries_on_submitted_at"
    t.index ["therapy_session_id"], name: "index_session_summaries_on_therapy_session_id", unique: true
    t.check_constraint "status::text = ANY (ARRAY['draft'::character varying, 'submitted'::character varying, 'reviewed'::character varying]::text[])", name: "session_summaries_status_check"
  end

  create_table "skills_assessments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "assessment_cycle_id", null: false
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.integer "progress_percent", default: 0, null: false
    t.datetime "started_at"
    t.string "status", default: "draft", null: false
    t.datetime "submitted_at"
    t.datetime "updated_at", null: false
    t.index ["assessment_cycle_id"], name: "index_skills_assessments_on_assessment_cycle_id", unique: true
    t.index ["discarded_at"], name: "index_skills_assessments_on_discarded_at"
    t.index ["status"], name: "index_skills_assessments_on_status"
  end

  create_table "staff_availabilities", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "reason"
    t.uuid "session_block_definition_id"
    t.uuid "staff_member_id", null: false
    t.date "unavailable_date", null: false
    t.datetime "updated_at", null: false
    t.index ["session_block_definition_id"], name: "index_staff_availabilities_on_session_block_definition_id"
    t.index ["staff_member_id", "unavailable_date", "session_block_definition_id"], name: "idx_staff_availabilities_block_unique", unique: true, where: "(session_block_definition_id IS NOT NULL)"
    t.index ["staff_member_id", "unavailable_date"], name: "idx_staff_availabilities_full_day_unique", unique: true, where: "(session_block_definition_id IS NULL)"
    t.index ["staff_member_id"], name: "index_staff_availabilities_on_staff_member_id"
    t.index ["unavailable_date"], name: "index_staff_availabilities_on_unavailable_date"
  end

  create_table "staff_members", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.string "full_name", null: false
    t.string "phone"
    t.string "role", default: "teacher", null: false
    t.string "staff_number", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["discarded_at"], name: "index_staff_members_on_discarded_at"
    t.index ["role"], name: "index_staff_members_on_role"
    t.index ["staff_number"], name: "index_staff_members_on_staff_number", unique: true
    t.index ["user_id"], name: "index_staff_members_on_user_id"
  end

  create_table "student_documents", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "document_type", null: false
    t.uuid "student_id", null: false
    t.datetime "updated_at", null: false
    t.index ["document_type"], name: "index_student_documents_on_document_type"
    t.index ["student_id"], name: "index_student_documents_on_student_id"
  end

  create_table "student_goal_steps", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.decimal "independence_percent", precision: 5, scale: 2, default: "0.0", null: false
    t.string "name", null: false
    t.string "status", default: "not_started", null: false
    t.integer "step_number", null: false
    t.uuid "student_goal_id", null: false
    t.uuid "task_analysis_step_template_id"
    t.datetime "updated_at", null: false
    t.index ["student_goal_id", "status"], name: "idx_student_goal_steps_on_student_goal_and_status"
    t.index ["student_goal_id", "step_number"], name: "idx_student_goal_steps_on_student_goal_and_number", unique: true
    t.index ["student_goal_id"], name: "index_student_goal_steps_on_student_goal_id"
    t.index ["task_analysis_step_template_id"], name: "index_student_goal_steps_on_task_analysis_step_template_id"
  end

  create_table "student_goals", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "archived_at"
    t.text "clinical_note"
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.uuid "goal_id", null: false
    t.uuid "iup_id", null: false
    t.decimal "progress_percent", precision: 5, scale: 2, default: "0.0"
    t.string "status", default: "active", null: false
    t.uuid "student_id", null: false
    t.uuid "therapy_station_id", null: false
    t.datetime "updated_at", null: false
    t.index ["discarded_at"], name: "index_student_goals_on_discarded_at"
    t.index ["goal_id"], name: "index_student_goals_on_goal_id"
    t.index ["iup_id", "therapy_station_id"], name: "index_student_goals_on_iup_id_and_therapy_station_id"
    t.index ["iup_id"], name: "index_student_goals_on_iup_id"
    t.index ["student_id", "status"], name: "index_student_goals_on_student_id_and_status"
    t.index ["student_id"], name: "index_student_goals_on_student_id"
    t.index ["therapy_station_id"], name: "index_student_goals_on_therapy_station_id"
  end

  create_table "student_guardians", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.uuid "guardian_id", null: false
    t.boolean "is_primary_contact", default: false, null: false
    t.string "relationship", null: false
    t.uuid "student_id", null: false
    t.datetime "updated_at", null: false
    t.index ["guardian_id"], name: "index_student_guardians_on_guardian_id"
    t.index ["student_id", "guardian_id"], name: "idx_student_guardians_unique_pair", unique: true
    t.index ["student_id"], name: "index_student_guardians_on_student_id"
  end

  create_table "students", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "assessment_started_at"
    t.datetime "created_at", null: false
    t.jsonb "custom_fields", default: {}, null: false
    t.date "date_of_birth"
    t.string "diagnosis"
    t.datetime "discarded_at"
    t.datetime "enrolled_at"
    t.string "first_name"
    t.string "guardian_email"
    t.string "guardian_name"
    t.string "guardian_phone"
    t.string "last_name"
    t.string "middle_name"
    t.string "program_type"
    t.string "status", default: "in_assessment", null: false
    t.string "student_id", null: false
    t.string "therapy_group"
    t.datetime "updated_at", null: false
    t.index ["discarded_at"], name: "index_students_on_discarded_at"
    t.index ["student_id"], name: "index_students_on_student_id", unique: true
  end

  create_table "task_analysis_step_templates", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.uuid "goal_id", null: false
    t.jsonb "mastery_criteria", default: {}, null: false
    t.string "name", null: false
    t.integer "step_number", null: false
    t.datetime "updated_at", null: false
    t.index ["goal_id", "step_number"], name: "idx_task_analysis_step_templates_on_goal_and_number", unique: true
    t.index ["goal_id"], name: "index_task_analysis_step_templates_on_goal_id"
  end

  create_table "teacher_student_assignments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.date "scheduled_date", null: false
    t.uuid "session_block_definition_id", null: false
    t.string "status", default: "scheduled", null: false
    t.uuid "student_id", null: false
    t.uuid "teacher_id", null: false
    t.uuid "therapy_room_id", null: false
    t.uuid "therapy_station_id", null: false
    t.datetime "updated_at", null: false
    t.index ["discarded_at"], name: "index_teacher_student_assignments_on_discarded_at"
    t.index ["scheduled_date", "status"], name: "index_teacher_student_assignments_on_scheduled_date_and_status"
    t.index ["session_block_definition_id"], name: "idx_on_session_block_definition_id_c7f906d3e7"
    t.index ["student_id", "session_block_definition_id", "scheduled_date"], name: "idx_tsa_unique_student_block_date", unique: true
    t.index ["student_id"], name: "index_teacher_student_assignments_on_student_id"
    t.index ["teacher_id", "scheduled_date"], name: "idx_on_teacher_id_scheduled_date_d751703e3f"
    t.index ["teacher_id"], name: "index_teacher_student_assignments_on_teacher_id"
    t.index ["therapy_room_id"], name: "index_teacher_student_assignments_on_therapy_room_id"
    t.index ["therapy_station_id"], name: "index_teacher_student_assignments_on_therapy_station_id"
  end

  create_table "therapy_rooms", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.string "name", null: false
    t.uuid "therapy_station_id", null: false
    t.datetime "updated_at", null: false
    t.index ["discarded_at"], name: "index_therapy_rooms_on_discarded_at"
    t.index ["therapy_station_id"], name: "index_therapy_rooms_on_therapy_station_id"
  end

  create_table "therapy_sessions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.datetime "ended_at"
    t.uuid "session_block_definition_id", null: false
    t.datetime "started_at"
    t.string "status", default: "in_progress", null: false
    t.uuid "teacher_id", null: false
    t.uuid "therapy_room_id", null: false
    t.uuid "therapy_station_id", null: false
    t.datetime "updated_at", null: false
    t.index ["discarded_at"], name: "index_therapy_sessions_on_discarded_at"
    t.index ["session_block_definition_id"], name: "index_therapy_sessions_on_session_block_definition_id"
    t.index ["status"], name: "index_therapy_sessions_on_status"
    t.index ["teacher_id", "status"], name: "index_therapy_sessions_on_teacher_id_and_status"
    t.index ["teacher_id"], name: "index_therapy_sessions_on_teacher_id"
    t.index ["therapy_room_id"], name: "index_therapy_sessions_on_therapy_room_id"
    t.index ["therapy_station_id"], name: "index_therapy_sessions_on_therapy_station_id"
  end

  create_table "therapy_stations", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["discarded_at"], name: "index_therapy_stations_on_discarded_at"
    t.index ["name"], name: "index_therapy_stations_on_name", unique: true
  end

  create_table "trials", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "client_event_id", null: false
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.datetime "logged_at", null: false
    t.string "outcome", null: false
    t.string "prompt_label_snapshot", null: false
    t.uuid "prompt_level_id", null: false
    t.uuid "session_participant_id", null: false
    t.uuid "student_goal_id", null: false
    t.uuid "student_goal_step_id"
    t.uuid "therapy_session_id", null: false
    t.datetime "updated_at", null: false
    t.index ["client_event_id"], name: "index_trials_on_client_event_id", unique: true
    t.index ["discarded_at"], name: "index_trials_on_discarded_at"
    t.index ["prompt_level_id"], name: "index_trials_on_prompt_level_id"
    t.index ["session_participant_id", "student_goal_id", "logged_at", "id"], name: "idx_trials_stream"
    t.index ["session_participant_id"], name: "index_trials_on_session_participant_id"
    t.index ["student_goal_id"], name: "index_trials_on_student_goal_id"
    t.index ["student_goal_step_id", "outcome", "prompt_level_id"], name: "idx_trials_step_outcome"
    t.index ["student_goal_step_id"], name: "index_trials_on_student_goal_step_id"
    t.index ["therapy_session_id"], name: "index_trials_on_therapy_session_id"
  end

  create_table "user_jwt_refresh_keys", force: :cascade do |t|
    t.datetime "deadline", null: false
    t.string "key", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_user_jwt_refresh_keys_on_user_id"
  end

  create_table "user_lockouts", force: :cascade do |t|
    t.datetime "deadline", null: false
    t.datetime "email_last_sent", default: -> { "CURRENT_TIMESTAMP" }
    t.string "key", null: false
  end

  create_table "user_login_change_keys", force: :cascade do |t|
    t.datetime "deadline", null: false
    t.string "key", null: false
    t.string "login", null: false
  end

  create_table "user_login_failures", force: :cascade do |t|
    t.integer "number", default: 1, null: false
  end

  create_table "user_password_reset_keys", force: :cascade do |t|
    t.datetime "deadline", null: false
    t.datetime "email_last_sent", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.string "key", null: false
  end

  create_table "user_roles", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "role_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["role_id"], name: "index_user_roles_on_role_id"
    t.index ["user_id"], name: "index_user_roles_on_user_id"
  end

  create_table "user_verification_keys", force: :cascade do |t|
    t.datetime "email_last_sent", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.string "key", null: false
    t.datetime "requested_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
  end

  create_table "users", force: :cascade do |t|
    t.citext "email", null: false
    t.string "password_hash"
    t.integer "role", default: 2, null: false
    t.integer "status", default: 1, null: false
    t.index ["email"], name: "index_users_on_email", unique: true, where: "(status = ANY (ARRAY[1, 2]))"
    t.index ["role"], name: "index_users_on_role"
    t.check_constraint "email ~ '^[^,;@ \r\n]+@[^,@; \r\n]+.[^,@; \r\n]+$'::citext", name: "valid_email"
  end

  add_foreign_key "ablls_assessments", "assessment_cycles"
  add_foreign_key "ablls_assessments", "staff_members"
  add_foreign_key "ablls_responses", "ablls_assessments"
  add_foreign_key "ablls_responses", "ablls_skill_items"
  add_foreign_key "ablls_skill_items", "ablls_domains"
  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "assessment_cycles", "students"
  add_foreign_key "audit_logs", "users"
  add_foreign_key "behavior_assessments", "assessment_cycles"
  add_foreign_key "behavior_incidents", "staff_members"
  add_foreign_key "behavior_incidents", "student_goals"
  add_foreign_key "behavior_incidents", "students"
  add_foreign_key "behavior_incidents", "therapy_sessions"
  add_foreign_key "behavior_target_assessments", "behavior_assessments"
  add_foreign_key "fast_assessments", "assessment_cycles"
  add_foreign_key "fast_assessments", "staff_members", column: "teacher_id"
  add_foreign_key "fast_assessments", "students"
  add_foreign_key "form_submissions", "form_configurations"
  add_foreign_key "goal_mastery_checks", "student_goals"
  add_foreign_key "goal_mastery_verifications", "goal_mastery_checks"
  add_foreign_key "goals", "goal_domains"
  add_foreign_key "guardians", "users"
  add_foreign_key "home_observations", "guardians"
  add_foreign_key "home_observations", "students"
  add_foreign_key "internal_student_notes", "students"
  add_foreign_key "internal_student_notes", "users", column: "author_id"
  add_foreign_key "iup_signatures", "iups"
  add_foreign_key "iup_signatures", "users", column: "signer_user_id"
  add_foreign_key "iups", "assessment_cycles"
  add_foreign_key "iups", "students"
  add_foreign_key "iups", "users", column: "created_by_user_id"
  add_foreign_key "iups", "users", column: "finalized_by_user_id"
  add_foreign_key "mass_assessments", "assessment_cycles"
  add_foreign_key "mass_assessments", "staff_members", column: "teacher_id"
  add_foreign_key "mass_assessments", "students"
  add_foreign_key "notifications", "users", column: "recipient_user_id"
  add_foreign_key "parent_communications", "guardians"
  add_foreign_key "parent_communications", "students"
  add_foreign_key "parent_communications", "users", column: "sender_user_id"
  add_foreign_key "preference_assessments", "assessment_cycles"
  add_foreign_key "preference_observations", "preference_assessments"
  add_foreign_key "preference_observations", "preference_inventory_items"
  add_foreign_key "role_assignments", "roles"
  add_foreign_key "role_assignments", "users"
  add_foreign_key "role_permissions", "permissions"
  add_foreign_key "role_permissions", "roles"
  add_foreign_key "sensory_assessment_records", "sensory_activities"
  add_foreign_key "sensory_assessment_records", "sensory_assessments"
  add_foreign_key "sensory_assessments", "students"
  add_foreign_key "session_participants", "student_goals", column: "current_focus_student_goal_id"
  add_foreign_key "session_participants", "students"
  add_foreign_key "session_participants", "teacher_student_assignments"
  add_foreign_key "session_participants", "therapy_sessions"
  add_foreign_key "session_summaries", "therapy_sessions"
  add_foreign_key "session_summaries", "users", column: "reviewed_by_user_id"
  add_foreign_key "skills_assessments", "assessment_cycles"
  add_foreign_key "staff_availabilities", "session_block_definitions"
  add_foreign_key "staff_availabilities", "staff_members"
  add_foreign_key "staff_members", "users"
  add_foreign_key "student_documents", "students"
  add_foreign_key "student_goal_steps", "student_goals", on_delete: :cascade
  add_foreign_key "student_goal_steps", "task_analysis_step_templates", on_delete: :nullify
  add_foreign_key "student_goals", "goals"
  add_foreign_key "student_goals", "iups"
  add_foreign_key "student_goals", "students"
  add_foreign_key "student_goals", "therapy_stations"
  add_foreign_key "student_guardians", "guardians"
  add_foreign_key "student_guardians", "students"
  add_foreign_key "task_analysis_step_templates", "goals", on_delete: :cascade
  add_foreign_key "teacher_student_assignments", "session_block_definitions"
  add_foreign_key "teacher_student_assignments", "staff_members", column: "teacher_id"
  add_foreign_key "teacher_student_assignments", "students"
  add_foreign_key "teacher_student_assignments", "therapy_rooms"
  add_foreign_key "teacher_student_assignments", "therapy_stations"
  add_foreign_key "therapy_rooms", "therapy_stations"
  add_foreign_key "therapy_sessions", "session_block_definitions"
  add_foreign_key "therapy_sessions", "staff_members", column: "teacher_id"
  add_foreign_key "therapy_sessions", "therapy_rooms"
  add_foreign_key "therapy_sessions", "therapy_stations"
  add_foreign_key "trials", "prompt_levels"
  add_foreign_key "trials", "session_participants"
  add_foreign_key "trials", "student_goal_steps", validate: false
  add_foreign_key "trials", "student_goals"
  add_foreign_key "trials", "therapy_sessions"
  add_foreign_key "user_jwt_refresh_keys", "users"
  add_foreign_key "user_lockouts", "users", column: "id"
  add_foreign_key "user_login_change_keys", "users", column: "id"
  add_foreign_key "user_login_failures", "users", column: "id"
  add_foreign_key "user_password_reset_keys", "users", column: "id"
  add_foreign_key "user_roles", "roles"
  add_foreign_key "user_roles", "users"
  add_foreign_key "user_verification_keys", "users", column: "id"
end
