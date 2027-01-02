# BE-01 Database Review, Migration Fixes & Verification Summary

## 1. Problems Identified During Review & Testing

### A. Migration & Rollback Failures (Fixed on `MRU-BE-01`)
Testing a full `up → VERSION=0 → up` cycle on a clean test database uncovered four migration/rollback issues:

1. **Missing `guardians` creation migration:** `guardians` existed in `db/schema.rb` and was referenced via foreign key in `20260802000003_create_student_guardians.rb`, but no migration in `db/migrate/` created the `guardians` table. Rolling back to `VERSION=0` failed at `20260727095107_create_rodauth.rb` with `PG::DependentObjectsStillExist` because `guardians` still depended on `users`.
2. **Dropped index not restored on rollback (`behavior_incidents`):** `20260816195149_change_behavior_incident_columns_to_integer.rb` removed `:category` (which implicitly dropped `index_behavior_incidents_on_category`), and its `down` method re-added `:category` without recreating the index. Reverting `20260816173338_create_behavior_incidents.rb` then aborted with `ArgumentError: No indexes found on behavior_incidents`.
3. **Missing `USING` cast on rollback (`audit_logs`):** `20260807214008_change_audit_log_resource_id_to_string.rb` attempted `change_column :audit_logs, :resource_id, :bigint` in `down` without a `USING` clause, failing with `PG::DatatypeMismatch`.
4. **Schema drift on `notifications`:** `db/schema.rb` lacked the `users` foreign key and indexes defined in `20260805184157_create_notifications.rb`, causing `remove_foreign_key` to abort when reverting a `schema.rb`-initialized test database.

### B. Schema & SRS Revision 2.0 Gaps (Documented for Follow-Up Issues)
Full traceability against **SRS Revision 2.0** (65 tables in `db/schema.rb`) identified:

- **Integrity & Index Gaps (`P0`):** Missing FKs/indexes on `goal_mastery_checks` (`initiating_teacher_id`, `approving_director_id`), `goal_mastery_verifications` (`verifying_teacher_id`), and `notifications` (`recipient_user_id`); unvalidated FK on `trials.student_goal_step_id`; missing 1:1 unique indexes on `staff_members.user_id` and `guardians.user_id`; missing unique indexes on `permissions`, `role_permissions`, `sensory_assessment_records`, and `therapy_rooms`; plus redundant indexes.
- **Form Versioning (`P0`):** `form_configurations` updates in place without immutable `form_revisions`, and `form_submissions` enforces 1 row per `(submittable_type, submittable_id)`, blocking repeated per-student forms (e.g., annual `MF-PRO_001-02`).
- **SRS Functional Gaps (`P1`–`P2`):**
  - Role alignment (`FR-LEG-02`) and legacy `user_roles` / `users.role` / `staff_members.role` duplication.
  - Missing teacher tracks & block-conflict constraints (`FR-FLS-04`), flexible 6-interval FLS schedule config (`FR-FLS-01..03`), `students.gender` (`FR-TRK-01`), and `student_placements` (`FR-FLS-05`).
  - Missing structured media consent (`FR-INT-04..05`) and structured parent/guardian agreements (`FR-INT-06`).
  - Missing AFLS domain/item/report tables and 3-step sequential sign-off/lock (`FR-ASM-02..04`, `NFR-SEC-03`), plus overlapping `skills_assessments` vs. `ablls_assessments` and `fast_assessments`/`mass_assessments` vs. `behavior_target_assessments`.
  - Missing `attendances` (`FR-LEG-03`), toileting/water intake logs (`FR-CAR-01`), weekly session notes (`FR-TRK-04`), 4-field Communication Book structure (`FR-TRK-05..06`), and daily/weekly/monthly sensory tracking (`FR-SEN-01..04`).

---

## 2. What Was Fixed & Delivered

- **Updated ERD:** `melue-backend/references/db_er_diagram/melue-er-diagram.md` and `melue-backend/references/db_er_diagram/melue-er-diagram.svg` (65 tables, 92 FK relationships matching `db/schema.rb`).
- **Review & Change Plan Docs:** `melue-backend/docs/BE-01_database_review.md` (+ `.docx` summary) and `melue-backend/docs/BE-01_database_changes_plan.md` (+ `.docx`).
- **Migration & Rollback Fixes:**
  - Added `melue-backend/db/migrate/20260802000002_create_guardians.rb`
  - Fixed `down` in `20260816195149_change_behavior_incident_columns_to_integer.rb`, `20260807214008_change_audit_log_resource_id_to_string.rb`, and `20260805184157_create_notifications.rb`
  - Re-synced `melue-backend/db/schema.rb` from a clean `VERSION=0 → up` migration run

---

## 3. Verification Script (`melue-backend/script/test_db_migrations.sh`)

Added an automated verification script to catch migration and rollback regressions on a disposable database:

- **Safety guard:** Refuses to run unless `RAILS_ENV=test`.
- **Steps executed:**
  1. Drops, creates, and migrates the test database (`db:drop db:create db:migrate`) and verifies zero `down` migrations.
  2. Rolls back every migration to `VERSION=0` (`db:migrate VERSION=0`) and verifies zero `up` migrations remain.
  3. Migrates all the way back up (`db:migrate`) and verifies all migrations are `up`.
- **How to run:**
  ```bash
  ./melue-backend/script/test_db_migrations.sh
  ```
- **Latest result:** Passed (`exit code 0`, 37s) — full `up → VERSION=0 → up` cycle completed cleanly.
