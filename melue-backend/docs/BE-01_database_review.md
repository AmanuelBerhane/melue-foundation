# BE-01: Database Review Report

- **Branch:** `MRU-BE-01`
- **Schema Baseline:** `melue-backend/db/schema.rb` (`ActiveRecord::Schema[8.1]`, version `2026_10_26_100000`)
- **Updated ERD:** [`melue-backend/references/db_er_diagram/melue-er-diagram.md`](../references/db_er_diagram/melue-er-diagram.md)
- **Scope:** Review only — no schema, model, controller, config, or spec changes were made.

> [!NOTE]
> **SRS Source:** Reviewed against the attached **Software Requirements Specification (SRS) — Draft – Section 1 Update (Revision 2.0)** (25 pages).
>
> **Migration Check:** Executed on the disposable `melue_backend_test` database (`RAILS_ENV=test`). Forward migrations (`db:drop db:create db:migrate`) **passed**; full rollback (`db:migrate VERSION=0`) **failed** at `20260816173338_create_behavior_incidents` (see Section 5). `git status --short db/` confirmed no changes under `db/`.

---

## 1. Schema Inventory (`db/schema.rb`)

`db/schema.rb` defines **65 tables** across 7 functional areas.

### 1.1 Identity, Access Control (RBAC), Rodauth & Audit (15 tables)

| Table | Purpose | Model | PK | Foreign Keys | Key Unique Indexes & Constraints |
|---|---|---|---|---|---|
| `users` | Authentication accounts (Rodauth) | `User` | `bigint` | — | `email` (unique partial `status IN (1, 2)`); `valid_email` check constraint |
| `user_jwt_refresh_keys` | Rodauth JWT refresh tokens | — (Rodauth) | `bigint` | `user_id -> users` | — |
| `user_lockouts` | Rodauth account lockouts | — (Rodauth) | `bigint` | `id -> users` | PK is FK |
| `user_login_change_keys` | Rodauth email change tokens | — (Rodauth) | `bigint` | `id -> users` | PK is FK |
| `user_login_failures` | Rodauth failed login counter | — (Rodauth) | `bigint` | `id -> users` | PK is FK |
| `user_password_reset_keys` | Rodauth password reset tokens | — (Rodauth) | `bigint` | `id -> users` | PK is FK |
| `user_verification_keys` | Rodauth account verification tokens | — (Rodauth) | `bigint` | `id -> users` | PK is FK |
| `staff_members` | Staff profiles & clinical roles | `StaffMember` | `uuid` | `user_id -> users` | `staff_number` (unique) |
| `guardians` | Guardian portal profiles | `Guardian` | `uuid` | `user_id -> users` | — |
| `roles` | RBAC role definitions | `Role` | `uuid` | — | `name` (unique) |
| `role_assignments` | Active/revoked user-role links | `RoleAssignment` | `bigint` | `user_id -> users`, `role_id -> roles` | — |
| `user_roles` | Legacy user-role join table | `UserRole` | `uuid` | `user_id -> users`, `role_id -> roles` | — |
| `permissions` | Resource/action permissions | `Permission` | `uuid` | — | — |
| `role_permissions` | Role-to-permission mappings | `RolePermission` | `uuid` | `role_id -> roles`, `permission_id -> permissions` | — |
| `audit_logs` | System audit trail | `AuditLog` | `bigint` | `user_id -> users` | — |

### 1.2 Clinical Configuration, Forms & Storage (11 tables)

| Table | Purpose | Model | PK | Foreign Keys | Key Unique Indexes & Constraints |
|---|---|---|---|---|---|
| `therapy_stations` | Therapy stations (e.g. ABA, Speech) | `TherapyStation` | `uuid` | — | `name` (unique) |
| `therapy_rooms` | Rooms within therapy stations | `TherapyRoom` | `uuid` | `therapy_station_id -> therapy_stations` | — |
| `session_block_definitions` | Daily session time blocks | `SessionBlockDefinition` | `uuid` | — | — |
| `session_schedule_configs` | Singleton scheduling parameters | `SessionScheduleConfig` | `bigint` | — | — |
| `prompt_levels` | Prompt hierarchy levels | `PromptLevel` | `uuid` | — | `label` (unique) |
| `abc_dropdown_options` | Configurable ABC dropdown options | `AbcDropdownOption` | `bigint` | — | `[category, is_other]` (unique partial `is_other = true`) |
| `form_configurations` | Dynamic form JSON schemas | `FormConfiguration` | `bigint` | — | — |
| `form_submissions` | Polymorphic form JSON responses | `FormSubmission` | `uuid` | `form_configuration_id -> form_configurations` | `[submittable_type, submittable_id]` (unique); `status` check (`draft`, `submitted`, `finalized`) |
| `active_storage_blobs` | Uploaded file metadata | ActiveStorage | `bigint` | — | `key` (unique) |
| `active_storage_attachments` | Polymorphic file attachments | ActiveStorage | `bigint` | `blob_id -> active_storage_blobs` | `[record_type, record_id, name, blob_id]` (unique) |
| `active_storage_variant_records` | Image variant records | ActiveStorage | `bigint` | `blob_id -> active_storage_blobs` | `[blob_id, variation_digest]` (unique) |

### 1.3 Students, Guardians, Documents & Notes (4 tables)

| Table | Purpose | Model | PK | Foreign Keys | Key Unique Indexes & Constraints |
|---|---|---|---|---|---|
| `students` | Student demographics & status | `Student` | `uuid` | — | `student_id` (unique) |
| `student_guardians` | Student-guardian relationships | `StudentGuardian` | `uuid` | `student_id -> students`, `guardian_id -> guardians` | `[student_id, guardian_id]` (unique) |
| `student_documents` | Uploaded student documents | `StudentDocument` | `bigint` | `student_id -> students` | — |
| `internal_student_notes` | Director/staff internal notes | `InternalStudentNote` | `uuid` | `student_id -> students`, `author_id -> users` | — |

### 1.4 Six-Week Assessment & Sensory (16 tables)

| Table | Purpose | Model | PK | Foreign Keys | Key Unique Indexes & Constraints |
|---|---|---|---|---|---|
| `assessment_cycles` | Six-week assessment cycle root | `AssessmentCycle` | `uuid` | `student_id -> students` | — |
| `skills_assessments` | Cycle skills assessment wrapper | `SkillsAssessment` | `uuid` | `assessment_cycle_id -> assessment_cycles` | `assessment_cycle_id` (unique) |
| `ablls_domains` | ABLLS-R domain catalog | `AbllsDomain` | `uuid` | — | `code` (unique) |
| `ablls_skill_items` | ABLLS-R skill items | `AbllsSkillItem` | `uuid` | `ablls_domain_id -> ablls_domains` | `identifier` (unique) |
| `ablls_assessments` | Student ABLLS assessment | `AbllsAssessment` | `uuid` | `assessment_cycle_id -> assessment_cycles`, `staff_member_id -> staff_members` | `assessment_cycle_id` (unique) |
| `ablls_responses` | Item-level ABLLS scores | `AbllsResponse` | `uuid` | `ablls_assessment_id -> ablls_assessments`, `ablls_skill_item_id -> ablls_skill_items` | `[ablls_assessment_id, ablls_skill_item_id]` (unique); `score` check (`0`, `1`, `2`, `not_applicable`) |
| `behavior_assessments` | Cycle behavior assessment | `BehaviorAssessment` | `uuid` | `assessment_cycle_id -> assessment_cycles` | `assessment_cycle_id` (unique) |
| `behavior_target_assessments` | Target behavior FBA/FAST/MAS JSON | `BehaviorTargetAssessment` | `uuid` | `behavior_assessment_id -> behavior_assessments` | — |
| `fast_assessments` | Standalone FAST screening JSON | `FastAssessment` | `uuid` | `student_id -> students`, `assessment_cycle_id -> assessment_cycles`, `teacher_id -> staff_members` | — |
| `mass_assessments` | Standalone MAS assessment JSON | `MassAssessment` | `uuid` | `student_id -> students`, `assessment_cycle_id -> assessment_cycles`, `teacher_id -> staff_members` | — |
| `preference_assessments` | Cycle preference assessment | `PreferenceAssessment` | `uuid` | `assessment_cycle_id -> assessment_cycles` | `assessment_cycle_id` (unique) |
| `preference_inventory_items` | Standard reinforcer catalog | `PreferenceInventoryItem` | `uuid` | — | `[category, name]` (unique) |
| `preference_observations` | Preference trial observations | `PreferenceObservation` | `uuid` | `preference_assessment_id -> preference_assessments`, `preference_inventory_item_id -> preference_inventory_items` | Partial uniques per context (catalog vs custom); non-negative & XOR checks |
| `sensory_assessments` | Student sensory assessment | `SensoryAssessment` | `uuid` | `student_id -> students` | — |
| `sensory_activities` | Sensory activity catalog | `SensoryActivity` | `uuid` | — | `activity_code` (unique) |
| `sensory_assessment_records` | Activity-level sensory results | `SensoryAssessmentRecord` | `uuid` | `sensory_assessment_id -> sensory_assessments`, `sensory_activity_id -> sensory_activities` | — |

### 1.5 IUP, Goal Bank & Mastery Governance (9 tables)

| Table | Purpose | Model | PK | Foreign Keys | Key Unique Indexes & Constraints |
|---|---|---|---|---|---|
| `goal_domains` | Goal bank domains | `GoalDomain` | `uuid` | — | `name` (unique) |
| `goals` | Reusable goal templates | `Goal` | `uuid` | `goal_domain_id -> goal_domains` | — |
| `task_analysis_step_templates` | Step templates for TA goals | `TaskAnalysisStepTemplate` | `uuid` | `goal_id -> goals` (cascade) | `[goal_id, step_number]` (unique) |
| `iups` | Individualized Education/Upbringing Plans | `Iup` | `uuid` | `student_id -> students`, `assessment_cycle_id -> assessment_cycles`, `created_by_user_id -> users`, `finalized_by_user_id -> users` | `[student_id, status]` (unique partial `status = 'draft'`) |
| `iup_signatures` | Director & guardian IUP sign-offs | `IupSignature` | `uuid` | `iup_id -> iups`, `signer_user_id -> users` | `[iup_id, signer_role]` (unique); `signer_role` check (`program_director`, `guardian`) |
| `student_goals` | Goals assigned to a student's IUP | `StudentGoal` | `uuid` | `iup_id -> iups`, `student_id -> students`, `goal_id -> goals`, `therapy_station_id -> therapy_stations` | — |
| `student_goal_steps` | Instantiated TA steps per goal | `StudentGoalStep` | `uuid` | `student_goal_id -> student_goals` (cascade), `task_analysis_step_template_id -> task_analysis_step_templates` (nullify) | `[student_goal_id, step_number]` (unique) |
| `goal_mastery_checks` | Mastery review workflow | `GoalMasteryCheck` | `uuid` | `student_goal_id -> student_goals` | — (`initiating_teacher_id`, `approving_director_id` lack FKs) |
| `goal_mastery_verifications` | Peer teacher mastery verifications | `GoalMasteryVerification` | `uuid` | `goal_mastery_check_id -> goal_mastery_checks` | — (`verifying_teacher_id` lacks FK) |

### 1.6 Scheduling, Active Therapy & Session Summary (7 tables)

| Table | Purpose | Model | PK | Foreign Keys | Key Unique Indexes & Constraints |
|---|---|---|---|---|---|
| `teacher_student_assignments` | Daily teacher-student-block schedule | `TeacherStudentAssignment` | `uuid` | `teacher_id -> staff_members`, `student_id -> students`, `session_block_definition_id -> session_block_definitions`, `therapy_station_id -> therapy_stations`, `therapy_room_id -> therapy_rooms` | `[student_id, session_block_definition_id, scheduled_date]` (unique) |
| `staff_availabilities` | Staff unavailability exceptions | `StaffAvailability` | `uuid` | `staff_member_id -> staff_members`, `session_block_definition_id -> session_block_definitions` | Partial uniques for block-level and full-day unavailability |
| `therapy_sessions` | Active/completed therapy sessions | `TherapySession` | `uuid` | `teacher_id -> staff_members`, `session_block_definition_id -> session_block_definitions`, `therapy_station_id -> therapy_stations`, `therapy_room_id -> therapy_rooms` | — |
| `session_participants` | Students present in a session | `SessionParticipant` | `uuid` | `therapy_session_id -> therapy_sessions`, `student_id -> students`, `teacher_student_assignment_id -> teacher_student_assignments`, `current_focus_student_goal_id -> student_goals` | `[therapy_session_id, student_id]` (unique); `[therapy_session_id, card_position]` (unique) |
| `trials` | Trial-by-trial ABA data | `Trial` | `uuid` | `therapy_session_id -> therapy_sessions`, `session_participant_id -> session_participants`, `student_goal_id -> student_goals`, `student_goal_step_id -> student_goal_steps` (`validate: false`), `prompt_level_id -> prompt_levels` | `client_event_id` (unique) |
| `behavior_incidents` | ABC behavior incident logs | `BehaviorIncident` | `uuid` | `student_id -> students`, `staff_member_id -> staff_members`, `therapy_session_id -> therapy_sessions`, `student_goal_id -> student_goals` | — |
| `session_summaries` | End-of-session qualitative note | `SessionSummary` | `uuid` | `therapy_session_id -> therapy_sessions`, `reviewed_by_user_id -> users` | `therapy_session_id` (unique); `status` check (`draft`, `submitted`, `reviewed`) |

### 1.7 Communication & Notifications (3 tables)

| Table | Purpose | Model | PK | Foreign Keys | Key Unique Indexes & Constraints |
|---|---|---|---|---|---|
| `parent_communications` | Staff-guardian messages | `ParentCommunication` | `uuid` | `student_id -> students`, `guardian_id -> guardians`, `sender_user_id -> users` | `direction` check (`inbound`, `outbound`); `kind` check (`progress_update`, `general`, `alert`) |
| `home_observations` | Guardian home observation notes | `HomeObservation` | `uuid` | `student_id -> students`, `guardian_id -> guardians` | — |
| `notifications` | User in-app notifications | `Notification` | `uuid` | — (`recipient_user_id` lacks FK) | — |

---

## 2. ERD Alignment

Updated [`melue-backend/references/db_er_diagram/melue-er-diagram.md`](../references/db_er_diagram/melue-er-diagram.md) to reflect `db/schema.rb` (`2026_10_26_100000`) exactly:
- Removed all proposed/non-existent tables from the previous diagram (`user_sessions`, `password_reset_requests`, `audit_entries`, `scheduling_policy`, `trial_logging_configuration`, `mastery_policy`, `abc_options`, `form_definitions`, `form_revisions`, `form_field_definitions`, `item_subscale_mappings`, `enrollments`, `student_attachments`, `consent_records`, `data_subject_requests`, `ablls_skill_definitions`, `ablls_scores`, `behavior_function_analyses`, `motivation_assessment_scales`, `mas_responses`, `fast_screenings`, `assessment_abc_observations`, `sensory_time_assessments`, `sensory_activity_definitions`, `sensory_activity_results`, `social_skills_questionnaires`, `mastery_verifications`).
- Added all actual tables (`users`, `user_*` Rodauth tables, `audit_logs`, `session_schedule_configs`, `abc_dropdown_options`, `form_configurations`, `active_storage_*`, `student_documents`, `ablls_*`, `behavior_target_assessments`, `fast_assessments`, `mass_assessments`, `sensory_*`, `goal_mastery_verifications`, `user_roles`, etc.) with exact column names, types, and DB-enforced foreign key relationships.

---

## 3. Requirements Traceability & Gap Verification (SRS Revision 2.0)

### 3.1 Functional Requirements Traceability (`FR-LEG`, `FR-FLS`, `FR-INT`, `FR-TRK`, `FR-SEN`, `FR-PRF`, `FR-CAR`, `FR-ASM`)

| SRS ID | Requirement Summary | Status | Schema & Model Evidence | `form_configurations` / `form_submissions` JSON Feasibility |
|---|---|---|---|---|
| **FR-LEG-01** | Create, view, update SN Student registration profiles | **Covered** | `students` (`student_id`, `first_name`, `middle_name`, `last_name`, `date_of_birth`, `diagnosis`, `program_type`, `therapy_group`, `status`, `custom_fields`, `assessment_started_at`, `enrolled_at`, `discarded_at`); `student_guardians`, `guardians`. Note: `gender` column is absent on `students` (needed by `MF-PRO_005-01`). | N/A (core table exists; `custom_fields` jsonb on `students` can hold extra attributes). |
| **FR-LEG-02** | Manage staff accounts and role assignments using 6 SRS titles (`System Administrator`, `One-to-One Teacher`, `FLS Rotational Teacher`, `Assessor / Observer`, `Therapy Coordinator`, `Program Coordinator`); reject sign-off on inactive user | **Partial** | `users`, `staff_members`, `roles`, `role_assignments`, `permissions`, `role_permissions`. **Gap:** `Role::Names` defines 8 constants (`Teacher`, `Therapist`, `Therapy Coordinator`, `Program Director`, `Director`, `Institutional Administrator`, `System Administrator`, `Parent`) — missing `One-to-One Teacher`, `FLS Rotational Teacher`, `Assessor / Observer`, `Program Coordinator`. Also `StaffMember.role` enum (`teacher`, `therapy_coordinator`, `program_director`, `admin`) and `User.role` enum (`system_admin`, `institutional_admin`, `therapist`, `clinical_staff`) conflict. | **No** — RBAC roles and permissions are structural identity tables (`roles`, `role_assignments`, `staff_members`). |
| **FR-LEG-03** | Record daily attendance and enrollment status for SN Students | **Missing** | `students.status` tracks enrollment lifecycle (`draft`..`active_therapy`, `withdrawn`, `discharged`, `archived`), **but** no `attendances` table exists. `staff_availabilities` only tracks staff `unavailable_date`. | **No** — `form_submissions` has a unique index on `[submittable_type, submittable_id]`, allowing only 1 row per `Student`, so it cannot store repeated daily attendance entries. |
| **FR-FLS-01** | Configure FLS Morning (`2:00–6:10`) and Afternoon (`7:10–11:00`) sessions | **Partial** | `session_schedule_configs` (`morning_start_time`, `morning_end_time`, `afternoon_start_time`, `afternoon_end_time`) and `session_block_definitions` (`name`, `round`, `start_time`, `end_time`). No explicit Ethiopian/Gregorian time-convention metadata. | **No** — Scheduling configuration is relational (`session_schedule_configs`, `session_block_definitions`). |
| **FR-FLS-02** | Structure Morning/Afternoon therapy blocks across six 30-min intervals | **Partial** | `session_block_definitions` can store arbitrary blocks, **but** `session_schedule_configs` hardcodes `pre_therapy_duration_minutes`, `station_1_duration_minutes`, `station_2_duration_minutes` (2 stations, not 6 FLS rotation intervals). | **No** — Scheduling block definitions are relational. |
| **FR-FLS-03** | Support shared non-rotation schedule blocks (Preparation, Welcoming, Sport Time, Transition, Snack Time, Goodbye Time, Parent/1:1 Communication) | **Partial** | `session_block_definitions` has `name` and `round`, **but** no `block_type` / `is_shared` / `is_rotation` column to distinguish non-rotation blocks from therapy rotation blocks. | **No** — Scheduling block definitions are relational. |
| **FR-FLS-04** | Assign `TEACHER 1`, `TEACHER 2`, `TEACHER 3` across `Foundation`, `Transitional`, and `1:1 / Support` tracks per block without time-slot conflicts | **Missing** | `teacher_student_assignments` links `teacher_id`, `student_id`, `session_block_definition_id`, `therapy_station_id`, `therapy_room_id`, `scheduled_date`, with unique index `[student_id, session_block_definition_id, scheduled_date]`. **Gap:** No teacher track (`Foundation`, `Transitional`, `1:1 / Support`) on `staff_members`, `therapy_stations`, or `teacher_student_assignments`, and no DB constraint preventing a teacher from conflicting tracks in the same block/date. | **No** — Teacher track and conflict constraints belong on `staff_members` / `teacher_student_assignments`. |
| **FR-FLS-05** | Associate each SN Student with a program placement (FLS Morning/Afternoon, program type, days of week, station) and flag missing/expired Parent/Guardian Agreement | **Partial** | `students` has only `program_type` (`regular`, `pulled_out`) and `therapy_group` (`basic`, `functional_living`). No placement table with session (`Morning`/`Afternoon`), days of week, or station, and no structured agreement expiry to flag. | **Partially** for a single current placement snapshot on `Student` via `FormSubmission` JSON or `students.custom_fields`, **No** for historical placement records (1-row-per-submittable limit) or SQL-queryable expiry flagging. |
| **FR-INT-01** | Digital form for `MF-PRO_001-01` (Parents Indirect Assessment Form – New Students) | **Partial** | `FormConfiguration` (`form_type: enrollment (0)`) + `FormSubmission` (`submittable_type/id`, `values` jsonb) + `students.custom_fields`. **Gap:** No `form_code` (`MF-PRO_001-01`) or bilingual schema support. | **Yes (single intake)** — `FormSubmission` on `Student` can hold one-time new-student intake JSON, **but** blocks `FR-INT-02` on the same `Student`. |
| **FR-INT-02** | Digital form for `MF-PRO_001-02` (Annual Parents Indirect Assessment Form – Existing Students, Sections A–I + sign-off) | **Partial** | `FormConfiguration` + `FormSubmission` exist, **but** `form_submissions` enforces `unique: true` on `[submittable_type, submittable_id]`. | **No** — Because `form_submissions` allows only 1 row per `Student`, a student cannot have both `MF-PRO_001-01` and annual `MF-PRO_001-02` submissions across years. |
| **FR-INT-03** | Reject submission of `MF-PRO_001-01` / `MF-PRO_001-02` if mandatory student ID/assessment date blank; save incomplete as `Draft` | **Partial** | `students.status` (`draft`) and `form_submissions.status` (`draft`, `submitted`, `finalized`) support draft/submitted states, **but** `FormSubmission` has no `assessment_date` column or schema-level required validation for it. | **Partially** — `form_submissions.status` supports `draft`/`submitted`, though field-level validation is app/JSON-driven. |
| **FR-INT-04** | Record Image, Audio, and Video Recording Consent (`-002`, Rev. -1, 2018 E.C.) in Amharic/English with granular agree/disagree flags, signature, date | **Missing** | No `consent_records` or media consent table exists in `db/schema.rb`. | **Partially** — A single active consent snapshot could be stored in `Student`'s `FormSubmission` JSON, **but** cannot store consent withdrawals, revisions, or per-guardian history (1 row per student limit). |
| **FR-INT-05** | Enforce media consent checks before exporting/tagging photo, audio, or video for external/social media/partner use | **Missing** | `active_storage_blobs` / `active_storage_attachments` and `student_documents` have no consent-gate columns or foreign key to a consent record. | **No** — Consent enforcement requires queryable boolean/enum flags rather than opaque `FormSubmission` JSON. |
| **FR-INT-06** | Record Special Needs Student Parent/Guardian Agreements (`4-TC-006` / `-006`) with days of week, therapy hours, responsibilities, signatures, expiry | **Partial** | `student_documents` (`document_type: "agreement"`) stores only an uploaded file (`ActiveStorage`) and `description`. No columns for days, hours, signatures, or expiry. | **Partially** — A single `FormSubmission` on `Student` could hold days/hours/expiry JSON, **but** `student_documents` has a `bigint` PK (incompatible with `form_submissions.submittable_id` `uuid`), and JSON lacks indexed expiry/renewal history. |
| **FR-TRK-01** | `MF-PRO_005-01` Daily Skill Acquisition Data Record Sheets (Student, 1:1 Teacher, Gender, Age, Station, Session, Domain, Task No., Measurement, Goal, Target, SD, Mastery Criteria, Mastered Y/N) | **Partial** | `therapy_sessions`, `session_participants`, `student_goals`, `student_goal_steps`, `goals` (`mastery_criteria`), `trials`. **Gaps:** `students` lacks `gender`; `student_goals`/`goals` lack `SD / Instruction` and `Task No.`/`Target` columns; `therapy_sessions` lacks Morning/Afternoon session tag. | **No** — Daily skill acquisition is high-frequency relational trial data (`trials`), unsuitable for `form_submissions` JSON. |
| **FR-TRK-02** | Record `Y` (Correct) or `N` (Incorrect) per trial/step on a date and auto-calculate Daily Result `%` | **Covered** | `trials` (`outcome`, `logged_at`, `student_goal_id`, `student_goal_step_id`, `prompt_level_id`, `prompt_label_snapshot`, `client_event_id`). | N/A (covered by `trials`). |
| **FR-TRK-03** | Evaluate and highlight when a goal meets configured Mastery Criteria (e.g., 3 consecutive sessions at 80% across 2 instructors) | **Covered** | `goals.mastery_criteria` (jsonb), `goal_mastery_checks` (`student_goal_id`, `status`, `initiating_teacher_id`, `approving_director_id`), `goal_mastery_verifications` (`verifying_teacher_id`, `outcome`, `prompt_used`). | N/A (covered by `goal_mastery_*`). |
| **FR-TRK-04** | `MF-PRO_006-01` Weekly Session Notes (date range, Student, 1:1 Teacher, Station/Program, per-date entries, Teacher Signature) | **Partial** | `session_summaries` has `therapy_session_id` (unique FK) and `qualitative_notes`, so it is 1:1 per `therapy_session`, not a weekly note per student with date range and teacher signature. | **No** — `form_submissions` allows only 1 row per `Student`, so it cannot store repeated weekly notes attached directly to a student. |
| **FR-TRK-05** | Communication Book recording 4 required structured fields per practiced activity (activity, performance, prompt level, improvement/difficulty) | **Partial** | `parent_communications` has one `content` (`text, null: false`) column alongside `direction`, `kind`, `sent_at`, `read_at`. | **No** — `parent_communications` is a repeated biweekly/activity log; `form_submissions` cannot hold multiple entries per `Student`. |
| **FR-TRK-06** | Prevent finalizing a Communication Book activity entry if any of the 4 required fields is blank | **Missing** | `parent_communications` has no 4-field columns or DB check constraints for activity fields, nor a draft/finalized status column. | **No** — Same limitation as `FR-TRK-05`. |
| **FR-SEN-01** | `MF-PRO_001-05` Sensory Time Engagement Assessment – Daily Data (header + per-row Date, Activity offered, Support `I/V/P`, Child response, After activity, Transition) | **Partial** | `sensory_assessments` (`student_id`, `status`), `sensory_activities` (`activity_code`, `name`), `sensory_assessment_records` (`engagement_level`, `response_reaction`, `remark`). **Gaps:** No `assessment_cycle_id`, no date/period header, no `assessed_by`, no `after_activity` or `transition` fields. | **No** — Daily sensory entries are repeated time-series records per student; `form_submissions` (1 row per `submittable`) cannot store them on `Student`. |
| **FR-SEN-02** | `MF-PRO_001-05` Sensory Time Engagement Assessment – Weekly Quick Check (most helpful, avoided, regulation, transition, plan adjustment needed, significant event) | **Missing** | No weekly sensory check table or columns exist in `db/schema.rb`. | **No** — Weekly checks are repeated entries per student, which `form_submissions` cannot represent on `Student`. |
| **FR-SEN-03** | `MF-PRO_001-07` Sensory Room Monthly Review (Sections 1–4: sensory priorities, progress indicators, decision/reason/modified plan, 3-role sign-off: 1:1 Teacher, Therapy Coordinator, Program Coordinator) | **Missing** | No monthly sensory review table or 3-role sign-off columns exist in `db/schema.rb`. | **No** — Monthly reviews are repeated entries per student requiring relational 3-role sign-off state. |
| **FR-SEN-04** | Require non-empty Reason for decision and New/modified plan when Decision selects change/modification | **Missing** | No monthly sensory review table or conditional check constraint exists. | **No** — Dependent on `FR-SEN-03`. |
| **FR-PRF-01** | `MF-PRO_002` Preference Assessment Data Record Sheets (Date, Student, 1:1 Teacher, Item/Activity, Approached, Did not approach, Engaged with, Duration, Highest/Moderately/Low Preferred summaries) | **Covered** | `preference_assessments` (`assessment_cycle_id`, `status`, `submitted_at`), `preference_inventory_items`, `preference_observations` (`context`, `approached`, `duration_seconds`, `frequency_count`, `combined_score`, `rank`, `tier`, `notes`, non-negative & XOR checks). (Minor: no explicit `teacher_id` on `preference_assessments`). | N/A (covered by `preference_*`). |
| **FR-CAR-01** | Record timed interval toileting entries with status/prompt codes (`P, D, U, U/small, N`) and daily total water intake in `ml` | **Missing** | No toileting or water intake tables or columns exist in `db/schema.rb`. | **No** — Toileting and water intake are repeated daily care logs per student; `form_submissions` allows only 1 row per `Student`. |
| **FR-ASM-01** | `MF-PRO_004-01` & `MF-PRO_004-02` Social Skills Questionnaires (per-item `YES/NO/N/A`, Notes across 7 domains, Assessed by, Signature, Date) | **Partial** | `FormConfiguration` has `social_skills: 6` (`form_type`). **Gap:** No dedicated `social_skills_questionnaires` table, no `Assessed by`/`Signature`/`Date` columns, and `form_submissions` 1-row-per-submittable limit blocks multiple questionnaires on the same `Student` or `AssessmentCycle`. | **Partially** — Could hold one questionnaire per `AssessmentCycle`, **but** cannot hold both `MF-PRO_004-01` and `MF-PRO_004-02` or repeated administrations on the same `submittable`. |
| **FR-ASM-02** | Record and view AFLS Skills Tracking System grids across 6 skill areas (Independent Living, Vocational, Community Participation, Basic Living, School, Home) | **Missing** | Only `ablls_domains`, `ablls_skill_items`, `ablls_assessments`, `ablls_responses`, and `skills_assessments` exist. ABLLS-R is a different instrument; no `afls_*` tables exist. | **No** — AFLS tracking grids require item-level relational tables for querying, progress charts, and longitudinal grid rendering. |
| **FR-ASM-03** | Structured narrative and item-coded entry for `MF-PRO_007-03`..`08` AFLS Report Forms with `Observed By`, `Checked By`, `Approved By` (Date/Signature) | **Missing** | No AFLS report tables or 3-step attribution/signature columns exist in `db/schema.rb`. | **No** — Multi-domain narrative + item-coded reports with 3-step sign-offs require dedicated relational tables. |
| **FR-ASM-04** | Enforce sequential approval state transitions (`Observed By` -> `Checked By` -> `Approved By`) on `MF-PRO_007-03..08` and `MF-PRO_001-07`, locking edits once `Approved` | **Missing** | No sequential 3-step approval state machine or post-approval lock exists for sensory reviews or AFLS reports. (`iup_signatures` only models 2 roles: `program_director`, `guardian`). | **No** — Workflow state and post-approval immutability must be enforced on dedicated tables. |

### 3.2 Design Constraints & Data-Affecting NFRs (`2.5`, `5.x`)

| SRS Ref | Requirement Summary | Status | Schema & Model Evidence |
|---|---|---|---|
| **2.5 / NFR-QUA-02** | Document Control & Form Versioning: preserve Form Code, Revision Number, Effective Date, and prevent older revisions from overwriting active template rules without explicit versioning | **Partial** | `form_configurations` has `revision_number` (default `1`) and `revision_date`, **but** rows are updated in place (no `form_revisions` table, no `form_code`, no `effective_date`). `form_submissions` stores `form_configuration_id` without a snapshot of code, revision, or effective date. |
| **2.5 / NFR-SEC-03** | Multi-Level Clinical Sign-Off Integrity & Post-Approval Lock (`MF-PRO_001-07`, `MF-PRO_007-03..08`) | **Missing** | No 3-step sign-off tables or DB-level/model-level post-approval lock exist for sensory monthly reviews or AFLS reports. |
| **2.5 / NFR-SEC-04** | Child Data Privacy & Media Consent Enforcement (`-002`) | **Missing** | No structured media consent flags exist to gate internal documentation vs. social media/partner export on `active_storage_*` or `student_documents`. |
| **2.5 / FR-TRK-03** | Standardized Clinical Mastery Criteria (e.g. 3 consecutive sessions at 80% across 2 instructors) | **Covered** | `goals.mastery_criteria` (jsonb), `goal_mastery_checks`, `goal_mastery_verifications`. |
| **NFR-SEC-01, 02** | RBAC & Safeguarding Access Control across the 6 SRS roles + unauthorized-access logging | **Partial** | `roles`, `role_assignments`, `permissions`, `role_permissions`, `audit_logs` exist, **but** role names do not match the 6 SRS titles (`FR-LEG-02`) and legacy `users.role` / `staff_members.role` / `user_roles` fragment authorization. |
| **NFR-QUA-01** | Audit trail for form submissions, status transitions (`Draft`, `Submitted`, `Checked`, `Approved`), and clinical edits | **Partial** | `audit_logs` (`user_id`, `action`, `resource_type`, `resource_id`, `change_data`, `metadata`, `created_at`) exists; `FormConfiguration` includes `Auditable`, **but** `FormSubmission` does not include `Auditable` and `Checked`/`Approved` transitions do not exist. |
| **NFR-QUA-03 / 2.4** | Bilingual Amharic (Ge'ez UTF-8) / English & Dual Calendar/Time (E.C. / G.C.) | **Partial** | PostgreSQL `unicode` encoding supports UTF-8 Ge'ez text, **but** `form_configurations` / `students` / `goals` have no bilingual label/content schema conventions, and no Ethiopian calendar metadata exists. |
| **NFR-PERF-02, 03** | Immediate Daily Result `%` calculation & non-truncated multi-domain AFLS grid retrieval | **Partial** | `trials` has `idx_trials_stream` for fast trial aggregation; AFLS grid tables (`FR-ASM-02`) do not yet exist. |
| **NFR-QUA-04** | Recover gracefully from invalid/incomplete submissions by preserving valid fields (`Draft`) | **Covered** | `students.status = 'draft'` and `form_submissions.status = 'draft'` support saving partial drafts. |

---

## 4. Schema Integrity Findings (Ranked by Severity)

### High Severity

1. **Missing Foreign Keys & Indexes on Workflow / Notification Tables**
   - `goal_mastery_checks.initiating_teacher_id` and `goal_mastery_checks.approving_director_id` have no foreign key constraints (to `staff_members` or `users`) and no indexes.
   - `goal_mastery_verifications.verifying_teacher_id` has no foreign key constraint and no index.
   - `notifications.recipient_user_id` has no foreign key constraint to `users` and no index (nor composite index on `[recipient_user_id, read_at]`).
2. **Unvalidated Foreign Key in `db/schema.rb`**
   - `trials.student_goal_step_id -> student_goal_steps` is defined with `validate: false`. Invalid references may exist or remain unchecked at the DB level.
3. **One-to-One Associations Not Enforced by Unique Indexes**
   - `User has_one :staff_member`, yet `staff_members.user_id` has a non-unique index (`index_staff_members_on_user_id`).
   - `User has_one :guardian`, yet `guardians.user_id` has a non-unique index (`index_guardians_on_user_id`).
4. **Duplicated / Conflicting Source-of-Truth Data**
   - **Roles (3-way split):** `users.role` (integer enum), `staff_members.role` (string enum), `role_assignments` + `roles` (RBAC), and legacy `user_roles` + `roles`.
   - **Guardian Contact Info:** `students` stores `guardian_name`, `guardian_phone`, `guardian_email` directly, duplicating `guardians` (`full_name`, `phone`) + `users` (`email`) + `student_guardians`.
   - **Skills / ABLLS Assessments:** `assessment_cycles` has both `skills_assessments` (1:1) and `ablls_assessments` (1:1) as separate tables.
   - **FAST & MAS Assessments:** `fast_assessments` and `mass_assessments` exist as standalone tables linked to `students`/`assessment_cycles`, while `behavior_target_assessments` also stores `fast_responses` and `mass_responses` jsonb columns.
   - **Form Versioning:** `form_configurations` mutates in place; historical `form_submissions` silently inherit edited schemas.

### Medium Severity

5. **Missing Unique Indexes on Join / Catalog Tables**
   - `permissions`: no unique index on `[resource, action]`.
   - `role_permissions`: no unique index on `[role_id, permission_id]`.
   - `user_roles`: no unique index on `[user_id, role_id]` (table itself is legacy alongside `role_assignments`).
   - `sensory_assessment_records`: no unique index on `[sensory_assessment_id, sensory_activity_id]`.
   - `therapy_rooms`: no unique index on `[therapy_station_id, name]`.
6. **Polymorphic Type/ID Mismatches & Legacy ID Types**
   - `active_storage_attachments.record_id` is `string` (to accommodate both `bigint` and `uuid` PKs), while `form_submissions.submittable_id` is `uuid` (preventing attachment to any `bigint` model such as `student_documents` or `users`).
   - Mixed PK types across domain tables (`bigint` on `users`, `role_assignments`, `abc_dropdown_options`, `form_configurations`, `student_documents`, `audit_logs`, `session_schedule_configs` vs `uuid` on most clinical tables).
7. **Inconsistent Soft-Delete (`discarded_at`) Coverage**
   - Core clinical tables (`students`, `assessment_cycles`, `iups`, `student_goals`, `therapy_sessions`, `trials`, `form_submissions`, etc.) use `discarded_at`, while related tables (`student_documents`, `sensory_assessments`, `sensory_assessment_records`, `behavior_incidents`, `session_summaries`, `parent_communications`, `home_observations`, `goal_mastery_checks`) do not.

### Low Severity

8. **Redundant Indexes**
   - `ablls_assessments`: both `index_ablls_assessments_on_assessment_cycle_id` (non-unique) and `index_ablls_assessments_on_assessment_cycle_id_unique` (unique) on the exact same column.
   - `form_submissions`: both `index_form_submissions_on_submittable` (non-unique) and `index_form_submissions_on_submittable_type_and_submittable_id` (unique) on `[submittable_type, submittable_id]`.
   - `ablls_responses`: `index_ablls_responses_on_ablls_assessment_id` is a redundant leftmost prefix of `idx_ablls_responses_unique_assessment_item` (`[ablls_assessment_id, ablls_skill_item_id]`).
   - `assessment_cycles`, `fast_assessments`, `mass_assessments`, `preference_observations`, `student_goal_steps`, `student_goals`, `student_guardians`, `task_analysis_step_templates`, `teacher_student_assignments`, `therapy_sessions`, `session_participants`: single-column indexes on the leading column of existing composite indexes.
9. **Dual Attachment Names on `Student`**
   - `Student` declares both `has_one_attached :headshot` and `has_one_attached :headshot_photo`.

---

## 5. Migration Check

- **Forward Migration (`RAILS_ENV=test bin/rails db:drop db:create db:migrate`):** **PASSED** (exit code `0`, 14s). All migrations from `20260727095107` through `20261026100000` applied cleanly from scratch.
- **Full Rollback (`RAILS_ENV=test bin/rails db:migrate VERSION=0`):** **FAILED** (exit code `1`) at `20260816173338 CreateBehaviorIncidents`:
  - `20260816195149 ChangeBehaviorIncidentColumnsToInteger` reverted by removing and re-adding `category`, `intensity`, and `frequency` without restoring the index on `:category` that had been dropped with the column.
  - Immediately after, `20260816173338 CreateBehaviorIncidents` attempted `remove_index(:behavior_incidents, :category)` and aborted with:
    `ArgumentError: No indexes found on behavior_incidents with the options provided.`
- **Re-Migration Up After Rollback:** Blocked by the `VERSION=0` rollback failure above.
- **Git Verification:** `git status --short melue-backend/db/` returned empty (no changes under `db/`).
- **Additional Static Observations:**
  - `20260805070035_populate_default_sensory_activities.rb` embeds seed data inside a schema migration.
  - `trials.student_goal_step_id` FK remains `validate: false` in `db/schema.rb`.

---

## 6. Proposed Follow-Up Issues

| Priority | Proposed Issue | Scope |
|---|---|---|
| **P0** | **Data Integrity & FK Hardening** | Add missing FKs/indexes (`goal_mastery_checks`, `goal_mastery_verifications`, `notifications`), validate `trials.student_goal_step_id` FK, enforce unique indexes (`staff_members.user_id`, `guardians.user_id`, `permissions`, `role_permissions`, `sensory_assessment_records`, `therapy_rooms`), drop redundant indexes. |
| **P0** | **Form Versioning & Snapshot Architecture (SRS 2.5, NFR-QUA-02)** | Separate immutable form revisions (`form_code`, `revision_number`, `effective_date`) from configurations, or snapshot revision metadata on `form_submissions`. |
| **P1** | **Role & Staff Track Alignment (FR-LEG-02, FR-FLS-04/05)** | Reconcile `Role::Names`, `StaffMember.role`, `User.role`, and `user_roles`; add teacher track (`Foundation`, `Transitional`, `1:1`) and structured student placement records. |
| **P1** | **Intake Consent & Agreement Schema (FR-INT-04..06)** | Add structured `consent_records` (media consent scope, granted/withdrawn timestamps, wording snapshot) and structured agreement fields (days, hours, signatures, expiry). |
| **P1** | **AFLS Assessment & Three-Step Sign-Off (FR-ASM-02..04)** | Design and migrate `afls_*` assessment tables and three-step sign-off workflow; reconcile `skills_assessments` vs `ablls_assessments` and `fast_assessments`/`mass_assessments` vs `behavior_target_assessments`. |
| **P2** | **Attendance, Daily Care, Weekly Notes & Sensory Tracking (FR-LEG-03, FR-CAR-01, FR-TRK-04/05, FR-SEN-01..03)** | Add attendance, toileting/water intake logs, weekly student notes, 4-field parent communication structure, and daily/weekly/monthly sensory tracking linked to `assessment_cycles`. |

---

## 7. Team Confirmation Required

> [!IMPORTANT]
> The BE-01 issue checklist currently includes **"write migrations and rollbacks"**. Because BE-01 was scoped to **review only** (no schema or code changes), please confirm updating the BE-01 checklist to move **"write migrations and rollbacks"** into the follow-up implementation issues above.
