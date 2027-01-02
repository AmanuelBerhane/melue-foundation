# Melue Foundation — Entity Relationship Diagram

> Generated from `db/schema.rb` (ActiveRecord::Schema[8.1], version `2026_10_26_100000`).
> Notation: `PK` = primary key, `FK` = foreign key (enforced in DB), `UK` = unique key/index.

```mermaid
erDiagram

    %% =========================================================
    %% 1. IDENTITY, ACCESS, RODAUGH & AUDIT
    %% =========================================================

    users {
        bigint id PK
        citext email UK
        string password_hash
        integer role
        integer status
    }

    user_jwt_refresh_keys {
        bigint id PK
        bigint user_id FK
        string key
        datetime deadline
    }

    user_lockouts {
        bigint id PK,FK
        string key
        datetime deadline
        datetime email_last_sent
    }

    user_login_change_keys {
        bigint id PK,FK
        string key
        string login
        datetime deadline
    }

    user_login_failures {
        bigint id PK,FK
        integer number
    }

    user_password_reset_keys {
        bigint id PK,FK
        string key
        datetime deadline
        datetime email_last_sent
    }

    user_verification_keys {
        bigint id PK,FK
        string key
        datetime requested_at
        datetime email_last_sent
    }

    staff_members {
        uuid id PK
        bigint user_id FK
        string full_name
        string staff_number UK
        string role
        string phone
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    guardians {
        uuid id PK
        bigint user_id FK
        string full_name
        string phone
        datetime created_at
        datetime updated_at
    }

    roles {
        uuid id PK
        string name UK
        text description
        boolean is_system_critical
        boolean is_active
        datetime created_at
        datetime updated_at
    }

    role_assignments {
        bigint id PK
        bigint user_id FK
        uuid role_id FK
        datetime assigned_at
        datetime revoked_at
        datetime created_at
        datetime updated_at
    }

    user_roles {
        uuid id PK
        bigint user_id FK
        uuid role_id FK
        datetime created_at
        datetime updated_at
    }

    permissions {
        uuid id PK
        string resource
        string action
        text description
        datetime created_at
        datetime updated_at
    }

    role_permissions {
        uuid id PK
        uuid role_id FK
        uuid permission_id FK
        datetime created_at
        datetime updated_at
    }

    audit_logs {
        bigint id PK
        bigint user_id FK
        string action
        string resource_type
        string resource_id
        jsonb change_data
        jsonb metadata
        datetime created_at
    }

    %% =========================================================
    %% 2. CLINICAL CONFIGURATION, FORMS & STORAGE
    %% =========================================================

    therapy_stations {
        uuid id PK
        string name UK
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    therapy_rooms {
        uuid id PK
        uuid therapy_station_id FK
        string name
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    session_block_definitions {
        uuid id PK
        string name
        string round
        time start_time
        time end_time
        boolean is_active
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    session_schedule_configs {
        bigint id PK
        integer staff_to_student_capacity
        integer draft_expiry_days
        integer pre_therapy_duration_minutes
        integer station_1_duration_minutes
        integer station_2_duration_minutes
        time morning_start_time
        time morning_end_time
        time afternoon_start_time
        time afternoon_end_time
        datetime created_at
        datetime updated_at
    }

    prompt_levels {
        uuid id PK
        string label UK
        string color
        integer display_order
        boolean is_active
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    abc_dropdown_options {
        bigint id PK
        integer category
        string label
        integer display_order
        boolean is_active
        boolean is_other
        datetime created_at
        datetime updated_at
    }

    form_configurations {
        bigint id PK
        string form_name
        integer form_type
        string organization_name
        integer revision_number
        date revision_date
        boolean is_default
        jsonb field_schema
        datetime created_at
        datetime updated_at
    }

    form_submissions {
        uuid id PK
        bigint form_configuration_id FK
        string submittable_type UK
        uuid submittable_id UK
        string status
        jsonb values
        datetime submitted_at
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    active_storage_blobs {
        bigint id PK
        string key UK
        string filename
        string content_type
        text metadata
        string service_name
        bigint byte_size
        string checksum
        datetime created_at
    }

    active_storage_attachments {
        bigint id PK
        string name UK
        string record_type UK
        string record_id UK
        bigint blob_id FK,UK
        datetime created_at
    }

    active_storage_variant_records {
        bigint id PK
        bigint blob_id FK,UK
        string variation_digest UK
    }

    %% =========================================================
    %% 3. STUDENTS, GUARDIANS, DOCUMENTS & NOTES
    %% =========================================================

    students {
        uuid id PK
        string student_id UK
        string first_name
        string middle_name
        string last_name
        date date_of_birth
        string diagnosis
        string program_type
        string therapy_group
        string status
        string guardian_name
        string guardian_phone
        string guardian_email
        jsonb custom_fields
        datetime assessment_started_at
        datetime enrolled_at
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    student_guardians {
        uuid id PK
        uuid student_id FK,UK
        uuid guardian_id FK,UK
        string relationship
        boolean is_primary_contact
        datetime created_at
        datetime updated_at
    }

    student_documents {
        bigint id PK
        uuid student_id FK
        string document_type
        text description
        datetime created_at
        datetime updated_at
    }

    internal_student_notes {
        uuid id PK
        uuid student_id FK
        bigint author_id FK
        text content
        boolean internal_flag
        datetime recorded_at
        datetime created_at
        datetime updated_at
    }

    %% =========================================================
    %% 4. SIX-WEEK ASSESSMENT & SENSORY
    %% =========================================================

    assessment_cycles {
        uuid id PK
        uuid student_id FK
        string status
        date started_on
        date completed_on
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    skills_assessments {
        uuid id PK
        uuid assessment_cycle_id FK,UK
        string status
        integer progress_percent
        datetime started_at
        datetime submitted_at
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    ablls_domains {
        uuid id PK
        string code UK
        string name
        text description
        integer position
        boolean is_active
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    ablls_skill_items {
        uuid id PK
        uuid ablls_domain_id FK
        string identifier UK
        text description
        integer position
        boolean is_active
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    ablls_assessments {
        uuid id PK
        uuid assessment_cycle_id FK,UK
        uuid staff_member_id FK
        string status
        datetime started_at
        datetime completed_at
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    ablls_responses {
        uuid id PK
        uuid ablls_assessment_id FK,UK
        uuid ablls_skill_item_id FK,UK
        string score
        text note
        datetime created_at
        datetime updated_at
    }

    behavior_assessments {
        uuid id PK
        uuid assessment_cycle_id FK,UK
        string status
        datetime started_at
        datetime submitted_at
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    behavior_target_assessments {
        uuid id PK
        uuid behavior_assessment_id FK
        string behavior_name
        string status
        string dominant_function
        string hypothesized_function
        jsonb fast_responses
        jsonb mass_responses
        jsonb function_scores
        jsonb risk_indicators
        datetime completed_at
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    fast_assessments {
        uuid id PK
        uuid student_id FK
        uuid assessment_cycle_id FK
        uuid teacher_id FK
        string status
        jsonb responses
        jsonb risk_indicators
        datetime completed_at
        datetime created_at
        datetime updated_at
    }

    mass_assessments {
        uuid id PK
        uuid student_id FK
        uuid assessment_cycle_id FK
        uuid teacher_id FK
        string status
        jsonb responses
        jsonb scores
        datetime completed_at
        datetime created_at
        datetime updated_at
    }

    preference_assessments {
        uuid id PK
        uuid assessment_cycle_id FK,UK
        string status
        datetime submitted_at
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    preference_inventory_items {
        uuid id PK
        string name UK
        string category UK
        boolean is_active
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    preference_observations {
        uuid id PK
        uuid preference_assessment_id FK,UK
        uuid preference_inventory_item_id FK,UK
        string context UK
        string custom_item_name UK
        string custom_item_category
        boolean approached
        integer duration_seconds
        integer frequency_count
        decimal combined_score
        integer rank
        string tier
        text notes
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    sensory_assessments {
        uuid id PK
        uuid student_id FK
        string status
        datetime created_at
        datetime updated_at
    }

    sensory_activities {
        uuid id PK
        string activity_code UK
        string name
        text description
        integer display_order
        boolean is_active
        datetime created_at
        datetime updated_at
    }

    sensory_assessment_records {
        uuid id PK
        uuid sensory_assessment_id FK
        uuid sensory_activity_id FK
        string engagement_level
        string response_reaction
        text remark
        datetime created_at
        datetime updated_at
    }

    %% =========================================================
    %% 5. IUP, GOAL BANK & MASTERY GOVERNANCE
    %% =========================================================

    goal_domains {
        uuid id PK
        string name UK
        text description
        integer display_order
        boolean is_active
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    goals {
        uuid id PK
        uuid goal_domain_id FK
        string name
        string goal_type
        text description
        jsonb mastery_criteria
        string suggested_age_range
        string applicable_therapy_groups
        boolean is_active
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    task_analysis_step_templates {
        uuid id PK
        uuid goal_id FK,UK
        integer step_number UK
        string name
        text description
        jsonb mastery_criteria
        datetime created_at
        datetime updated_at
    }

    iups {
        uuid id PK
        uuid student_id FK
        uuid assessment_cycle_id FK
        bigint created_by_user_id FK
        bigint finalized_by_user_id FK
        string status
        date finalized_on
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    iup_signatures {
        uuid id PK
        uuid iup_id FK,UK
        bigint signer_user_id FK
        string signer_role UK
        datetime signed_at
        text signature_evidence
        datetime created_at
        datetime updated_at
    }

    student_goals {
        uuid id PK
        uuid iup_id FK
        uuid student_id FK
        uuid goal_id FK
        uuid therapy_station_id FK
        string status
        decimal progress_percent
        text clinical_note
        datetime archived_at
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    student_goal_steps {
        uuid id PK
        uuid student_goal_id FK,UK
        uuid task_analysis_step_template_id FK
        integer step_number UK
        string name
        text description
        decimal independence_percent
        string status
        datetime created_at
        datetime updated_at
    }

    goal_mastery_checks {
        uuid id PK
        uuid student_goal_id FK
        uuid initiating_teacher_id
        uuid approving_director_id
        string status
        text rejection_reason
        datetime created_at
        datetime updated_at
    }

    goal_mastery_verifications {
        uuid id PK
        uuid goal_mastery_check_id FK
        uuid verifying_teacher_id
        string outcome
        string prompt_used
        text notes
        datetime created_at
        datetime updated_at
    }

    %% =========================================================
    %% 6. SCHEDULING, ACTIVE THERAPY & SESSION SUMMARY
    %% =========================================================

    teacher_student_assignments {
        uuid id PK
        uuid teacher_id FK
        uuid student_id FK,UK
        uuid session_block_definition_id FK,UK
        uuid therapy_station_id FK
        uuid therapy_room_id FK
        date scheduled_date UK
        string status
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    staff_availabilities {
        uuid id PK
        uuid staff_member_id FK,UK
        uuid session_block_definition_id FK,UK
        date unavailable_date UK
        text reason
        datetime created_at
        datetime updated_at
    }

    therapy_sessions {
        uuid id PK
        uuid teacher_id FK
        uuid session_block_definition_id FK
        uuid therapy_station_id FK
        uuid therapy_room_id FK
        string status
        datetime started_at
        datetime ended_at
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    session_participants {
        uuid id PK
        uuid therapy_session_id FK,UK
        uuid student_id FK,UK
        uuid teacher_student_assignment_id FK
        uuid current_focus_student_goal_id FK
        integer card_position UK
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    trials {
        uuid id PK
        string client_event_id UK
        uuid therapy_session_id FK
        uuid session_participant_id FK
        uuid student_goal_id FK
        uuid student_goal_step_id FK
        uuid prompt_level_id FK
        string outcome
        string prompt_label_snapshot
        datetime logged_at
        datetime discarded_at
        datetime created_at
        datetime updated_at
    }

    behavior_incidents {
        uuid id PK
        uuid student_id FK
        uuid staff_member_id FK
        uuid therapy_session_id FK
        uuid student_goal_id FK
        string behavior_name
        text behavior_definition
        integer category
        integer frequency
        integer intensity
        string location
        text antecedent
        text consequence
        text additional_notes
        datetime occurred_at
        datetime created_at
        datetime updated_at
    }

    session_summaries {
        uuid id PK
        uuid therapy_session_id FK,UK
        bigint reviewed_by_user_id FK
        text qualitative_notes
        string status
        datetime submitted_at
        datetime reviewed_at
        datetime created_at
        datetime updated_at
    }

    %% =========================================================
    %% 7. COMMUNICATION & NOTIFICATIONS
    %% =========================================================

    parent_communications {
        uuid id PK
        uuid student_id FK
        uuid guardian_id FK
        bigint sender_user_id FK
        string direction
        string kind
        text content
        datetime sent_at
        datetime read_at
        datetime created_at
        datetime updated_at
    }

    home_observations {
        uuid id PK
        uuid student_id FK
        uuid guardian_id FK
        text content
        date observed_on
        datetime submitted_at
        datetime created_at
        datetime updated_at
    }

    notifications {
        uuid id PK
        bigint recipient_user_id
        string type
        text payload_reference
        datetime read_at
        datetime created_at
        datetime updated_at
    }

    %% =========================================================
    %% RELATIONSHIPS (matching db/schema.rb foreign keys)
    %% =========================================================

    %% Identity, Rodauth & Audit
    users ||--o{ user_jwt_refresh_keys : "has"
    users ||--o| user_lockouts : "has"
    users ||--o| user_login_change_keys : "has"
    users ||--o| user_login_failures : "has"
    users ||--o| user_password_reset_keys : "has"
    users ||--o| user_verification_keys : "has"
    users ||--o{ staff_members : "profile"
    users ||--o{ guardians : "portal account"
    users ||--o{ role_assignments : "assigned"
    roles ||--o{ role_assignments : "assigned to"
    users ||--o{ user_roles : "legacy role"
    roles ||--o{ user_roles : "legacy role"
    roles ||--o{ role_permissions : "grants"
    permissions ||--o{ role_permissions : "granted to"
    users ||--o{ audit_logs : "actor"

    %% Facilities, Forms & Storage
    therapy_stations ||--o{ therapy_rooms : "contains"
    form_configurations ||--o{ form_submissions : "configures"
    active_storage_blobs ||--o{ active_storage_attachments : "attached via"
    active_storage_blobs ||--o{ active_storage_variant_records : "has variants"

    %% Students, Guardians & Notes
    students ||--o{ student_guardians : "linked to"
    guardians ||--o{ student_guardians : "linked to"
    students ||--o{ student_documents : "owns"
    students ||--o{ internal_student_notes : "noted in"
    users ||--o{ internal_student_notes : "authored by"

    %% Assessment & Sensory
    students ||--o{ assessment_cycles : "undergoes"
    assessment_cycles ||--o| skills_assessments : "has"
    assessment_cycles ||--o| ablls_assessments : "has"
    staff_members ||--o{ ablls_assessments : "conducts"
    ablls_assessments ||--o{ ablls_responses : "records"
    ablls_skill_items ||--o{ ablls_responses : "scored in"
    ablls_domains ||--o{ ablls_skill_items : "contains"
    assessment_cycles ||--o| behavior_assessments : "has"
    behavior_assessments ||--o{ behavior_target_assessments : "targets"
    students ||--o{ fast_assessments : "undergoes"
    assessment_cycles ||--o{ fast_assessments : "informs"
    staff_members ||--o{ fast_assessments : "conducts"
    students ||--o{ mass_assessments : "undergoes"
    assessment_cycles ||--o{ mass_assessments : "informs"
    staff_members ||--o{ mass_assessments : "conducts"
    assessment_cycles ||--o| preference_assessments : "has"
    preference_assessments ||--o{ preference_observations : "observes"
    preference_inventory_items ||--o{ preference_observations : "item"
    students ||--o{ sensory_assessments : "undergoes"
    sensory_assessments ||--o{ sensory_assessment_records : "records"
    sensory_activities ||--o{ sensory_assessment_records : "activity"

    %% IUP, Goals & Mastery
    goal_domains ||--o{ goals : "groups"
    goals ||--o{ task_analysis_step_templates : "defines steps"
    students ||--o{ iups : "has"
    assessment_cycles ||--o{ iups : "informs"
    users ||--o{ iups : "created_by"
    users ||--o{ iups : "finalized_by"
    iups ||--o{ iup_signatures : "signed by"
    users ||--o{ iup_signatures : "signer"
    iups ||--o{ student_goals : "owns"
    students ||--o{ student_goals : "has"
    goals ||--o{ student_goals : "selected"
    therapy_stations ||--o{ student_goals : "practiced at"
    student_goals ||--o{ student_goal_steps : "instantiates"
    task_analysis_step_templates ||--o{ student_goal_steps : "from template"
    student_goals ||--o{ goal_mastery_checks : "submits"
    goal_mastery_checks ||--o{ goal_mastery_verifications : "verified by"

    %% Scheduling, Active Therapy & Session Summary
    staff_members ||--o{ teacher_student_assignments : "teacher"
    students ||--o{ teacher_student_assignments : "student"
    session_block_definitions ||--o{ teacher_student_assignments : "scheduled in"
    therapy_stations ||--o{ teacher_student_assignments : "at station"
    therapy_rooms ||--o{ teacher_student_assignments : "in room"
    staff_members ||--o{ staff_availabilities : "marks unavailable"
    session_block_definitions ||--o{ staff_availabilities : "for block"
    staff_members ||--o{ therapy_sessions : "teacher"
    session_block_definitions ||--o{ therapy_sessions : "block"
    therapy_stations ||--o{ therapy_sessions : "at station"
    therapy_rooms ||--o{ therapy_sessions : "in room"
    therapy_sessions ||--o{ session_participants : "includes"
    students ||--o{ session_participants : "participates"
    teacher_student_assignments ||--o{ session_participants : "fulfills"
    student_goals ||--o{ session_participants : "current focus"
    therapy_sessions ||--o{ trials : "records"
    session_participants ||--o{ trials : "for participant"
    student_goals ||--o{ trials : "against goal"
    student_goal_steps ||--o{ trials : "step"
    prompt_levels ||--o{ trials : "prompt"
    students ||--o{ behavior_incidents : "for"
    staff_members ||--o{ behavior_incidents : "recorded by"
    therapy_sessions ||--o{ behavior_incidents : "in session"
    student_goals ||--o{ behavior_incidents : "active goal"
    therapy_sessions ||--o| session_summaries : "summarized by"
    users ||--o{ session_summaries : "reviewed by"

    %% Communication
    students ||--o{ parent_communications : "concerns"
    guardians ||--o{ parent_communications : "communicates"
    users ||--o{ parent_communications : "sender"
    students ||--o{ home_observations : "for"
    guardians ||--o{ home_observations : "submitted by"
```
