# BE-01: Database Additions & Modifications Plan

- **Branch:** `MRU-BE-01`
- **Baseline Schema:** [`melue-backend/db/schema.rb`](../db/schema.rb) (`2026_10_26_100000`, 65 tables)
- **Requirements Source:** SRS Revision 2.0 (25 pages)
- **Related Review:** [`BE-01_database_review.md`](./BE-01_database_review.md)

This document specifies **what needs to be modified** on existing tables and **what new tables need to be added** in follow-up migration issues.

---

## 1. Existing Tables to Modify

### 1.1 Foreign Key, Constraint & Index Hardening (P0)

| Table | Modification | Reason |
|---|---|---|
| `goal_mastery_checks` | Add FKs (`staff_members` or `users`) and indexes on `initiating_teacher_id` and `approving_director_id`. | Currently unindexed `uuid` columns with no DB referential integrity. |
| `goal_mastery_verifications` | Add FK (`staff_members` or `users`) and index on `verifying_teacher_id`. | Currently an unindexed `uuid` column with no DB referential integrity. |
| `notifications` | Add FK (`users`) on `recipient_user_id` and composite index on `[recipient_user_id, read_at]`. | Currently has no FK and no index for unread notification queries. |
| `trials` | Validate `student_goal_step_id -> student_goal_steps` FK (currently `validate: false`). | Ensures DB-level referential integrity on trial step links. |
| `staff_members` | Replace non-unique `index_staff_members_on_user_id` with a **unique** index on `user_id`. | Enforces `User has_one :staff_member`. |
| `guardians` | Replace non-unique `index_guardians_on_user_id` with a **unique** index on `user_id`. | Enforces `User has_one :guardian`. |
| `permissions` | Add **unique** index on `[resource, action]`. | Prevents duplicate permission definitions. |
| `role_permissions` | Add **unique** index on `[role_id, permission_id]`. | Prevents duplicate role-permission rows. |
| `sensory_assessment_records` | Add **unique** index on `[sensory_assessment_id, sensory_activity_id]`. | Prevents duplicate activity rows within a single sensory assessment. |
| `therapy_rooms` | Add **unique** index on `[therapy_station_id, name]`. | Prevents duplicate room names within the same station. |
| `ablls_assessments`, `form_submissions`, `ablls_responses`, etc. | Drop redundant single-column indexes that duplicate unique or leading composite indexes. | Reduces write overhead and index bloat. |

---

### 1.2 Identity, Roles & Student Profile Updates (P1)

| Table | Modification | SRS Ref |
|---|---|---|
| `users` | Deprecate and remove `role` integer column after migrating all authorization checks to `role_assignments`. | `FR-LEG-02` |
| `staff_members` | Add `teacher_track` (`string` or enum: `foundation`, `transitional`, `one_to_one`); deprecate `staff_members.role` in favor of `role_assignments`. | `FR-LEG-02`, `FR-FLS-04` |
| `user_roles` | Migrate any remaining rows to `role_assignments` and **drop** `user_roles`. | `FR-LEG-02` |
| `roles` | *(Data migration / seed)* Standardize the 6 SRS role names: `System Administrator`, `One-to-One Teacher`, `FLS Rotational Teacher`, `Assessor / Observer`, `Therapy Coordinator`, `Program Coordinator`. | `FR-LEG-02` |
| `students` | Add `gender` column (required on `MF-PRO_005-01` header); deprecate duplicated `guardian_name`, `guardian_phone`, `guardian_email` columns in favor of `guardians` + `student_guardians`; standardize on one headshot attachment (`headshot_photo`). | `FR-TRK-01`, `FR-LEG-01` |

---

### 1.3 FLS Scheduling & Dynamic Form Versioning (P0 / P1)

| Table | Modification | SRS Ref |
|---|---|---|
| `session_block_definitions` | Add `block_type` (e.g., `rotation`, `preparation`, `welcoming`, `sport`, `transition`, `snack`, `goodbye`, `parent_communication`) or `is_rotation` boolean. | `FR-FLS-03` |
| `session_schedule_configs` | Replace hardcoded `station_1_duration_minutes` / `station_2_duration_minutes` with flexible FLS block/interval settings supporting 6x 30-minute Morning/Afternoon rotation intervals. | `FR-FLS-01`, `FR-FLS-02` |
| `teacher_student_assignments` | Add `teacher_track` (or derive from assignment) and a uniqueness/exclusion check preventing a teacher from being assigned conflicting tracks in the same `(session_block_definition_id, scheduled_date)`. | `FR-FLS-04` |
| `form_configurations` | Add `form_code` (e.g., `MF-PRO_001-01`), `effective_date`, and move schema snapshots into `form_revisions` so template edits do not mutate historical submissions. | `2.5`, `NFR-QUA-02` |
| `form_submissions` | Add `form_revision_id` FK (or snapshot `form_code`, `revision_number`, `effective_date`); change `unique: true` on `[submittable_type, submittable_id]` to allow multiple submissions per student (e.g., annual `MF-PRO_001-02`, `MF-PRO_004-01`/`02`). | `2.5`, `NFR-QUA-02`, `FR-INT-02`, `FR-ASM-01` |

---

### 1.4 Intake, Communication & Sensory Extensions (P1 / P2)

| Table | Modification | SRS Ref |
|---|---|---|
| `student_documents` | Either add structured agreement columns (`days_of_week`, `therapy_hours`, `signed_at`, `expires_on`, `program_coordinator_signed_at`) for `document_type = 'agreement'`, or extract a dedicated `parent_agreements` table (Section 2.5). | `FR-INT-06` |
| `parent_communications` | Add the 4 required Communication Book columns (`activity_practiced`, `performance`, `prompt_level`, `improvement_or_difficulty`) and `status` (`draft`, `finalized`) with validation preventing finalization when any of the 4 fields is blank. | `FR-TRK-05`, `FR-TRK-06` |
| `sensory_assessments` | Add `assessment_cycle_id` FK -> `assessment_cycles`, `assessed_by_id` FK -> `staff_members`, and `period_start` / `period_end` dates. | `FR-SEN-01` |
| `sensory_assessment_records` | Add `logged_on` (`date`), `support_code` (`I`/`V`/`P`), `after_activity`, and `transition` columns (or move repeated daily logs to `sensory_daily_logs`). | `FR-SEN-01` |

---

### 1.5 Assessment Table Consolidation (P1)

| Tables | Modification | Reason |
|---|---|---|
| `skills_assessments` & `ablls_assessments` | Consolidate into a single cycle-level skills assessment pattern (both are currently 1:1 on `assessment_cycles`). | Eliminates parallel 1:1 tables for the same cycle phase. |
| `fast_assessments`, `mass_assessments` & `behavior_target_assessments` | Consolidate `fast_assessments` and `mass_assessments` with `behavior_target_assessments` (`fast_responses` / `mass_responses` jsonb). | Eliminates duplicated storage of FAST/MAS responses. |

---

## 2. New Tables to Add

### 2.1 `form_revisions` (P0 — `2.5`, `NFR-QUA-02`)
- **Purpose:** Immutable versioned snapshots of `form_configurations` (`MF-PRO_001-01` through `MF-PRO_007-08`, `-002`, `4-TC-006`).
- **Key Columns:** `id` (`uuid`), `form_configuration_id` (FK), `form_code` (`string`, not null), `revision_number` (`integer`/`string`), `effective_date` (`date`), `field_schema` (`jsonb`), `is_active` (`boolean`).
- **Constraints/Indexes:** Unique `[form_configuration_id, revision_number]`, index on `[form_code, is_active]`.

### 2.2 `attendances` (P2 — `FR-LEG-03`)
- **Purpose:** Daily attendance tracking for SN Students (and optionally linked to Morning/Afternoon FLS sessions).
- **Key Columns:** `id` (`uuid`), `student_id` (FK), `attendance_date` (`date`, not null), `session_period` (`morning`/`afternoon`, optional), `status` (`present`, `absent`, `excused`, `late`), `recorded_by_user_id` (FK -> `users`), `notes` (`text`).
- **Constraints/Indexes:** Unique `[student_id, attendance_date, session_period]`.

### 2.3 `student_placements` (P1 — `FR-FLS-05`)
- **Purpose:** Captures each SN Student's program placement and links to agreement compliance.
- **Key Columns:** `id` (`uuid`), `student_id` (FK), `session_period` (`morning`/`afternoon`), `program_type` (`regular`/`pulled_out`), `therapy_group` (`basic`/`functional_living`), `therapy_station_id` (FK), `days_of_week` (`string[]` or `jsonb`), `effective_from` (`date`), `effective_to` (`date`), `status` (`active`/`inactive`).
- **Constraints/Indexes:** Index on `[student_id, status]`.

### 2.4 `consent_records` (P1 — `FR-INT-04`, `FR-INT-05`, `NFR-SEC-04`)
- **Purpose:** Bilingual Amharic/English Image, Audio, and Video Recording Consent (`-002`) with granular permissions and export gating.
- **Key Columns:** `id` (`uuid`), `student_id` (FK), `guardian_id` (FK), `parent_full_name`, `phone_number`, `internal_documentation_agreed` (`boolean`), `external_media_agreed` (`boolean`), `contracted_partner_agreed` (`boolean`), `include_sibling_media` (`boolean`), `signature_evidence` (`text`), `signed_at` (`datetime`), `withdrawn_at` (`datetime`), `consent_wording_snapshot` (`text`).
- **Constraints/Indexes:** Index on `[student_id, withdrawn_at]`.

### 2.5 `parent_agreements` *(if extracted from `student_documents`)* (P1 — `FR-INT-06`)
- **Purpose:** Structured 1-year Special Needs Student Parent/Guardian Agreements (`4-TC-006` / `-006`).
- **Key Columns:** `id` (`uuid`), `student_id` (FK), `guardian_id` (FK), `program_selection` (`string`), `days_of_week` (`string[]`), `therapy_hours` (`decimal`), `parent_agreed` (`boolean`), `parent_signed_at` (`datetime`), `program_coordinator_id` (FK -> `staff_members`), `coordinator_signed_at` (`datetime`), `effective_from` (`date`), `expires_on` (`date`), `status` (`draft`, `active`, `expired`).
- **Constraints/Indexes:** Index on `[student_id, status, expires_on]`.

### 2.6 `weekly_session_notes` (P2 — `FR-TRK-04`)
- **Purpose:** `MF-PRO_006-01` Weekly Session Notes per student, distinct from per-session `session_summaries`.
- **Key Columns:** `id` (`uuid`), `student_id` (FK), `teacher_id` (FK -> `staff_members`), `therapy_station_id` (FK), `week_start_date` (`date`), `week_end_date` (`date`), `entries` (`jsonb` — per-date Target Skills/Goals, Behavior/Performance, Other/Notes, Parent Communication), `teacher_signed_at` (`datetime`), `status` (`draft`, `submitted`).
- **Constraints/Indexes:** Unique `[student_id, week_start_date, teacher_id]`.

### 2.7 `sensory_weekly_checks` & `sensory_monthly_reviews` (P2 — `FR-SEN-02..04`, `NFR-SEC-03`)
- **`sensory_weekly_checks` (`MF-PRO_001-05` Weekly Quick Check):**
  - **Key Columns:** `id` (`uuid`), `student_id` (FK), `sensory_assessment_id` (FK, optional), `week_start_date` (`date`), `most_helpful_activity`, `avoided_activity`, `regulation_after_period` (`consistent`/`sometimes`/`rarely`), `transition_to_next` (`improved`/`same`/`more_difficult`), `plan_adjustment_needed` (`boolean`), `plan_adjustment_notes` (`text`), `significant_event` (`text`), `assessed_by_id` (FK -> `staff_members`).
- **`sensory_monthly_reviews` (`MF-PRO_001-07` Sensory Room Monthly Review):**
  - **Key Columns:** `id` (`uuid`), `student_id` (FK), `review_month` (`date`), `primary_sensory_priorities` (`jsonb` across Visual, Auditory, Tactile, Olfactory/Gustatory, Proprioceptive, Vestibular, Interoception), `progress_indicators` (`jsonb`), `decision_for_next_month` (`string`), `reason_for_decision` (`text`), `modified_plan` (`text`), `status` (`draft`, `checked`, `approved`), `teacher_id` / `teacher_signed_at`, `therapy_coordinator_id` / `coordinator_signed_at`, `program_coordinator_id` / `approved_at`.
  - **Constraints:** Check constraint requiring non-empty `reason_for_decision` and `modified_plan` when `decision_for_next_month` selects modification (`FR-SEN-04`).

### 2.8 `daily_care_logs` *(or `toileting_logs` + `water_intake_logs`)* (P2 — `FR-CAR-01`)
- **Purpose:** Timed interval toileting entries (`P`, `D`, `U`, `U/small`, `N`) and daily total water intake (`ml`).
- **Key Columns:** `id` (`uuid`), `student_id` (FK), `recorded_by_id` (FK -> `staff_members`), `logged_date` (`date`), `logged_at` (`datetime`), `log_type` (`toileting` / `water_intake`), `toileting_code` (`string`), `water_intake_ml` (`integer`), `notes` (`text`).
- **Constraints/Indexes:** Index on `[student_id, logged_date]`; check constraint `water_intake_ml >= 0`.

### 2.9 AFLS Assessment & Report Tables (P1 — `FR-ASM-02..04`, `NFR-SEC-03`)
- **`afls_domains`:** 6 AFLS domains (`Community Participation`, `Home Skills`, `Basic Living Skills`, `School Skills`, `Vocational Skills`, `Independent Living Skills`) with `form_code` (`MF-PRO_007-03`..`08`).
- **`afls_skill_items`:** Item codes, descriptions, and domain links (`afls_domain_id` FK).
- **`afls_assessments`:** Cycle/student AFLS assessment header (`student_id` FK, `assessment_cycle_id` FK, `assessor_id` FK -> `staff_members`, `status`).
- **`afls_responses`:** Per-item tracking grid scores/color markers (`afls_assessment_id` FK, `afls_skill_item_id` FK, `score_code`, `color_marker`, `assessed_on`).
- **`afls_reports`:** Structured narrative and item-coded report per domain (`MF-PRO_007-03`..`08`) with sequential 3-step sign-off (`observed_by_id`/`observed_at`, `checked_by_id`/`checked_at`, `approved_by_id`/`approved_at`, `status`: `draft` -> `observed` -> `checked` -> `approved`) and post-approval edit lock.

---

## 3. Existing Tables Kept As-Is (33 Tables)

`user_jwt_refresh_keys`, `user_lockouts`, `user_login_change_keys`, `user_login_failures`, `user_password_reset_keys`, `user_verification_keys`, `active_storage_blobs`, `active_storage_attachments`, `active_storage_variant_records`, `roles` *(data seed only)*, `role_assignments`, `audit_logs`, `therapy_stations`, `prompt_levels`, `abc_dropdown_options`, `goal_domains`, `goals`, `task_analysis_step_templates`, `iups`, `iup_signatures`, `student_goals`, `student_goal_steps`, `student_guardians`, `internal_student_notes`, `home_observations`, `sensory_activities`, `assessment_cycles`, `ablls_domains`, `ablls_skill_items`, `ablls_responses`, `behavior_assessments`, `preference_assessments`, `preference_inventory_items`, `preference_observations`, `staff_availabilities`, `therapy_sessions`, `session_participants`, `behavior_incidents`.

---

## 4. Recommended Migration Phases

1. **Phase 1 (P0):** Integrity & FK hardening + `form_revisions` / `form_submissions` versioning fix.
2. **Phase 2 (P1):** Role & teacher-track alignment, `student_placements`, `consent_records`, `parent_agreements`, AFLS tables + 3-step sign-offs, and assessment consolidation.
3. **Phase 3 (P2):** `attendances`, `daily_care_logs`, `weekly_session_notes`, `parent_communications` 4-field upgrade, and `sensory_weekly_checks` / `sensory_monthly_reviews`.
