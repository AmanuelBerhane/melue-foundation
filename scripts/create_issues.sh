#!/usr/bin/env bash
# Creates the 18 Melu'e backend issues with the GitHub CLI. Safe to run more than once.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./create_issues.sh [options] OWNER/REPO
  -n          dry run: check everything and list what would be created
  -p NUMBER   also add the issues to this existing GitHub Projects board
  -o OWNER    owner of that board (default: the repository owner)
  -h          show this help
EOF
}
die() { echo "ERROR: $*" >&2; exit 1; }

DRY_RUN=0 PROJECT="" PROJECT_OWNER=""
while getopts ':np:o:h' opt; do
  case $opt in
    n) DRY_RUN=1 ;;
    p) PROJECT=$OPTARG ;;
    o) PROJECT_OWNER=$OPTARG ;;
    h) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
[[ $# -eq 1 && $1 == */* ]] || { usage >&2; exit 2; }
REPO=$1
PROJECT_OWNER=${PROJECT_OWNER:-${REPO%%/*}}

# ---- Team (edit here) ----
DB=AmanuelBerhane
AM=amoori01
YG=YonadaG
ZM=z-mahlet

M_P0="P0 — Foundation, Security and Access"
M_P1="P1 — Core Backend Functionality"
M_P2="P2 — Later Backend Functionality"

# ---- Checks ----
command -v gh >/dev/null 2>&1 || die "GitHub CLI not found. Install it: sudo dnf install gh"
gh auth status >/dev/null 2>&1 || die "Not logged in. Run: gh auth login"
gh repo view "$REPO" >/dev/null || die "Cannot access repository $REPO"

missing=()
for user in "$DB" "$AM" "$YG" "$ZM"; do
  gh api "repos/$REPO/assignees/$user" --silent >/dev/null 2>&1 || missing+=("$user")
done
((${#missing[@]} == 0)) || die "Cannot be assigned in $REPO: ${missing[*]}. Add them as collaborators, have them accept the invitation, then run again."

if [[ -n $PROJECT ]]; then
  gh project view "$PROJECT" --owner "$PROJECT_OWNER" >/dev/null \
    || die "Cannot open project $PROJECT of $PROJECT_OWNER. Try: gh auth refresh -s project"
fi

# ---- Labels ----
existing_labels=$(gh label list --repo "$REPO" --limit 1000 --json name --jq '.[].name') \
  || die "Could not list labels"
while IFS='|' read -r name color desc; do
  grep -Fxiq -- "$name" <<<"$existing_labels" && continue
  if ((DRY_RUN)); then echo "[dry run] create label: $name"; continue; fi
  gh label create "$name" --repo "$REPO" --color "$color" --description "$desc" </dev/null \
    || die "Could not create label $name"
done <<'EOF'
P0|b60205|Foundation priority
P1|d93f0b|Core priority
P2|fbca04|Later priority
backend|1d76db|Backend work
database|5319e7|Schema, migrations, persistence
api|0e8a16|API endpoints
security|b60205|Security and privacy
authorization|c2e0c6|Roles and permissions
scheduling|006b75|Schedules and placement
testing|bfd4f2|Tests required
documentation|0075ca|Documentation required
reporting|d4c5f9|Reports and exports
EOF

# ---- Milestones ----
existing_milestones=$(gh api --paginate "repos/$REPO/milestones?state=all&per_page=100" --jq '.[].title') \
  || die "Could not list milestones"
for title in "$M_P0" "$M_P1" "$M_P2"; do
  grep -Fxq -- "$title" <<<"$existing_milestones" && continue
  if ((DRY_RUN)); then echo "[dry run] create milestone: $title"; continue; fi
  gh api "repos/$REPO/milestones" -f title="$title" --silent || die "Could not create milestone $title"
done

# ---- Issues ----
# Fetched once; if this fails we stop, so duplicates are never created blindly.
existing_issues=$(gh issue list --repo "$REPO" --state all --limit 10000 \
  --json url,title --jq '.[] | [.url, .title] | @tsv') || die "Could not list existing issues"

declare -A NUMBER
created=0 skipped=0 failed=0

add_to_project() {
  [[ -n $PROJECT ]] && ((!DRY_RUN)) || return 0
  gh project item-add "$PROJECT" --owner "$PROJECT_OWNER" --url "$1" >/dev/null </dev/null \
    || { echo "  WARNING: could not add $1 to the project" >&2; failed=$((failed + 1)); }
}

# create_issue NUM "Title" PRIORITY "labels" LEAD "dependency numbers"   (body on stdin)
create_issue() {
  local id="MRU-BE-$1" title="[MRU-BE-$1] $2" prio=$3 labels="$3,backend,$4" lead=$5 deps=$6
  local body found url milestone dep line="" assignees=$5
  body=$(cat)

  found=$(grep -F -m1 -- "[$id]" <<<"$existing_issues" || true)
  if [[ -n $found ]]; then
    url=${found%%$'\t'*}
    NUMBER[$1]=${url##*/}
    echo "SKIP    $id already exists: $url"
    skipped=$((skipped + 1))
    add_to_project "$url"
    return 0
  fi

  case $prio in P0) milestone=$M_P0 ;; P1) milestone=$M_P1 ;; *) milestone=$M_P2 ;; esac

  for dep in $deps; do
    line+="${line:+, }MRU-BE-$dep${NUMBER[$dep]:+ (#${NUMBER[$dep]})}"
  done
  body+=$'\n\n## Dependencies (proposed)\n'"${line:-None}"

  if [[ $lead != "$DB" && $labels == *database* ]]; then
    assignees="$lead,$DB"
    body+=$'\n\n'"**Lead:** @$lead. **Database work** (schema, migrations, constraints, indexes): @$DB."
  fi

  if ((DRY_RUN)); then echo "[dry run] $title -> $assignees"; return 0; fi

  if url=$(gh issue create --repo "$REPO" --title "$title" --body "$body" \
      --label "$labels" --assignee "$assignees" --milestone "$milestone" </dev/null); then
    url=${url##*$'\n'}
    NUMBER[$1]=${url##*/}
    echo "CREATED $id: $url"
    created=$((created + 1))
    add_to_project "$url"
    sleep 2  # stay under GitHub's content creation limits
  else
    echo "FAILED  $id" >&2
    failed=$((failed + 1))
  fi
}

# Listed in dependency order so that issue numbers can be linked.

create_issue 01 "Core Data Model and Migrations" P0 "database,testing,documentation" "$DB" "" <<'EOF'
## Overview
Design the database that every other backend task builds on.

**Related:** BE-07, BE-24 | **SRS:** v2 2.1, 2.5, FR-LEG-01; v1 FR-019–033

## Scope and requirements
- Entities for students, guardians, staff, roles, programs, sessions, stations, goals and clinical form records.
- Form code, revision and effective date stored on each record.
- Check the existing codebase and reuse or migrate tables already there.

## Technical considerations
Define table relationships, constraints and indexes.

## Checklist
- [ ] Review existing tables and decide reuse or migration
- [ ] Draft the ERD with relationships and constraints
- [ ] Review the ERD with the team
- [ ] Write migrations and rollbacks
- [ ] Test run and rollback on a clean database

## Acceptance criteria
- [ ] The ERD is reviewed
- [ ] Migrations run cleanly
- [ ] Migrations roll back cleanly

## Confirm
- New build or upgrade of a deployed database?
EOF

create_issue 03 "Roles, Permissions and Staff API" P0 "api,database,security,authorization,testing" "$AM" "01" <<'EOF'
## Overview
Manage staff accounts and enforce role-based permissions.

**Related:** BE-02, FE-01 | **SRS:** v2 FR-LEG-02, 2.3; v1 FR-007–018

## Scope and requirements
- Staff create, update, activate and deactivate endpoints.
- Six roles: System Administrator, One-to-One Teacher, FLS Rotational Teacher, Assessor / Observer, Therapy Coordinator, Program Coordinator.
- View, create, edit, delete and approve permissions per module, enforced on every request.

## Database
Staff, role and permission records.

## Checklist
- [ ] Define staff, role and permission schema
- [ ] Seed the six roles
- [ ] Build the four staff endpoints
- [ ] Define the permission matrix per module
- [ ] Enforce permissions on every request
- [ ] Block sign-off roles for inactive users
- [ ] Write allow and deny tests

## Acceptance criteria
- [ ] Unauthorised requests are refused
- [ ] An inactive user cannot get a sign-off role

## Confirm
- Who takes over the duties of the old director and admin roles?
EOF

create_issue 04 "Audit Log and Sensitive-Data Access" P0 "database,security,authorization,testing" "$AM" "01 03" <<'EOF'
## Overview
Protect sensitive records and make actions traceable.

**Related:** BE-02, BE-05 | **SRS:** v2 NFR-SEC-02, NFR-QUA-01

## Scope and requirements
- Restrict medical histories, behaviour profiles and safeguarding records by role.
- Log submissions, status changes and edits with user, role, time and record ID.
- Log every denied access attempt.

## Database
Audit log storage.

## Checklist
- [ ] Design audit log schema and indexes
- [ ] Add role restrictions for the three record types
- [ ] Log submissions, status changes and edits
- [ ] Log denied access attempts
- [ ] Test restrictions and log contents

## Acceptance criteria
- [ ] Each logged event can be traced to a user and record
- [ ] Submissions, status changes and edits record user, role, time and record ID
- [ ] Every denied access attempt is logged
- [ ] The three sensitive record types are restricted by role

## Confirm
- May teachers see diagnoses?
- How long are logs kept?
EOF

create_issue 06 "PDF Export Engine" P1 "reporting,testing" "$ZM" "01" <<'EOF'
## Overview
One shared service that renders each official form to PDF, plus tabular export.

**Related:** BE-05, BE-25 | **SRS:** v2 IF-UI-04, IF-SW-02, 2.5

## Scope and requirements
- Foundation header, form code, revision, effective date, Page X of Y and sign-off blocks.
- Embedded Ge’ez fonts.

## Technical considerations
Use one shared rendering service with a template per form. Templates for P2 forms are added with their own issues.

## Checklist
- [ ] Choose a PDF library that embeds Ge’ez fonts
- [ ] Build the shared rendering service
- [ ] Add header, form details, page numbering and sign-off blocks
- [ ] Add form templates
- [ ] Add tabular export
- [ ] Compare printed exports with paper forms

## Acceptance criteria
- [ ] A printed export matches the paper form
- [ ] Amharic renders correctly
- [ ] Every export shows the required header, form details, page numbers and sign-off blocks

## Confirm
- What are the exact layouts?
- Is DOCX or XLSX needed?
EOF

create_issue 09 "FLS Schedule, Rotation and Conflict API" P1 "api,database,scheduling,testing" "$YG" "01 03" <<'EOF'
## Overview
Configure sessions and rotations and prevent scheduling conflicts.

**Related:** BE-08, BE-26 | **SRS:** v2 FR-FLS-01–04

## Scope and requirements
- Configurable Morning (2:00–6:10) and Afternoon (7:10–11:00) sessions.
- Six therapy intervals each, plus shared non-rotation blocks, stored as configuration rather than code.
- Assign Teacher 1–3 to Foundation, Transitional and 1:1 / Support tracks.

## Expected API
Schedule configuration, track assignment and conflict checking.

## Technical considerations
Confirm with the client how session times should be stored (they may be Ethiopian clock time).

## Checklist
- [ ] Model sessions, intervals, blocks and tracks
- [ ] Seed the default configuration
- [ ] Build schedule and assignment endpoints
- [ ] Add conflict detection
- [ ] Write conflict tests

## Acceptance criteria
- [ ] A teacher cannot hold two tracks in the same slot
- [ ] Tests cover this rule
- [ ] Sessions, intervals and blocks can be changed through configuration
EOF

create_issue 11 "Parent Intake Forms API" P1 "api,database,testing" "$DB" "01 03 04" <<'EOF'
## Overview
Store parent intake forms linked to students.

**Related:** BE-07 | **SRS:** v2 FR-INT-01–03

## Scope and requirements
- Store MF-PRO_001-01 (new students) and MF-PRO_001-02 (annual, Sections A–I).
- Draft and submitted states, linked to the student.
- Validate student identification and assessment date on submit.

## Expected API
Save drafts, submit and retrieve forms.

## Checklist
- [ ] Design schema for both forms
- [ ] Write migrations
- [ ] Build draft, submit and retrieve endpoints
- [ ] Add submit validation
- [ ] Test draft and submitted behaviour

## Acceptance criteria
- [ ] Incomplete records can only exist as drafts
- [ ] Submit is refused without valid student identification and assessment date
- [ ] Each record is linked to a student
EOF

create_issue 12 "Media Consent and Enforcement" P1 "api,database,security,authorization,testing" "$AM" "01 03 04" <<'EOF'
## Overview
Record media consent and enforce it.

**Related:** BE-05, BE-07, BE-27 | **SRS:** v2 FR-INT-04–05, NFR-SEC-04

## Scope and requirements
- Store consent separately for internal documentation and for social media, partner and archive use, including siblings.
- Check consent before any media is tagged or exported for external use.

## Expected API
Record and read consent; consent check used by tagging and export.

## Checklist
- [ ] Define consent schema, including siblings
- [ ] Build consent endpoints
- [ ] Add the check to tagging and external export
- [ ] Test granted, refused and missing consent

## Acceptance criteria
- [ ] Export is blocked when consent is refused
- [ ] Export is blocked when consent is missing
- [ ] Consent is checked before media is tagged or exported for external use
EOF

create_issue 13 "Parent/Guardian Agreement API" P1 "api,database,testing" "$ZM" "01 03" <<'EOF'
## Overview
Store parent agreements and track expiry.

**Related:** BE-05, BE-07 | **SRS:** v2 FR-INT-06

## Scope and requirements
- Store the 4-TC-006 agreement: names, centre, program, days, hours, responsibilities and confirmation.
- Parent and Program Coordinator signatures and dates.
- Track the one-year term and expiry.

## Expected API
Create, retrieve and check agreement status.

## Checklist
- [ ] Define agreement schema
- [ ] Build agreement endpoints
- [ ] Capture both signatures and dates
- [ ] Calculate term and flag expiry
- [ ] Test expiry boundaries

## Acceptance criteria
- [ ] Expired agreements are flagged automatically
- [ ] The one-year term is tracked for every agreement

## Confirm
- Are absence or waitlist alerts required?
EOF

create_issue 14 "Skill Acquisition and Mastery Engine" P1 "api,database,testing" "$YG" "01 03" <<'EOF'
## Overview
Record trials and determine mastery.

**Related:** BE-24, BE-25 | **SRS:** v2 FR-TRK-01–03, 2.5

## Scope and requirements
- Store goal blocks and each Y or N trial by date.
- Daily result = count of Y / total trials × 100.
- Configurable mastery rule, default 3 consecutive sessions at 80% across 2 instructors.

## Expected API
Record trials, read daily results and mastery status.

## Checklist
- [ ] Define goal block and trial schema
- [ ] Build trial recording with validation
- [ ] Calculate daily results
- [ ] Implement the configurable mastery rule
- [ ] Unit test boundary cases

## Acceptance criteria
- [ ] Unit tests cover the boundary cases
- [ ] Invalid values are rejected
- [ ] Daily result equals Y count divided by total trials, times 100
- [ ] The default mastery rule can be changed by configuration

## Confirm
- What are the rules for goals measured by frequency rather than percentage?
EOF

create_issue 15 "Weekly Notes and Communication Book API" P1 "api,database,testing" "$YG" "01 03" <<'EOF'
## Overview
Record weekly notes and Communication Book entries.

**Related:** BE-25, BE-27 | **SRS:** v2 FR-TRK-04–06

## Scope and requirements
- Weekly note with date range, per-date entries and teacher signature.
- Communication Book entry with activity, performance, help level and improvement or difficulty.
- Reconcile with existing parent-communication tables.

## Expected API
Create, edit, finalise and retrieve both record types.

## Checklist
- [ ] Review existing parent-communication tables
- [ ] Define or adapt schema
- [ ] Build weekly note endpoints
- [ ] Build Communication Book endpoints
- [ ] Add finalisation validation and tests

## Acceptance criteria
- [ ] An entry with any blank field cannot be finalised
EOF

create_issue 16 "Sensory Daily, Weekly and Monthly API" P1 "api,database,reporting,testing" "$ZM" "01 03" <<'EOF'
## Overview
Record sensory engagement and reviews.

**Related:** BE-23 | **SRS:** v2 FR-SEN-01–04

## Scope and requirements
- Daily engagement rows, weekly quick check and monthly review (MF-PRO_001-05 and 001-07).
- Monthly pattern summary across the seven sensory areas.

## Expected API
Record daily, weekly and monthly data; return the monthly summary.

## Checklist
- [ ] Define sensory schema
- [ ] Build daily, weekly and monthly endpoints
- [ ] Build the seven-area summary
- [ ] Validate change decisions
- [ ] Write tests

## Acceptance criteria
- [ ] A change decision without a reason is rejected
- [ ] A change decision without a new plan is rejected
EOF

create_issue 10 "Placement and Teacher Assignment" P1 "api,database,scheduling,testing" "$YG" "01 09 13" <<'EOF'
## Overview
Place students and assign their primary teachers.

**Related:** BE-07, BE-08 | **SRS:** v2 FR-FLS-05, 2.7

## Scope and requirements
- Store each student’s session, program type, days, station and primary One-to-One Teacher.
- Handle capacity, teacher unavailability and reassignment.
- Return warnings for unassigned students and missing or expired agreements.

## Expected API
Placement, reassignment and placement review.

## Checklist
- [ ] Define placement and assignment schema
- [ ] Build placement and reassignment endpoints
- [ ] Handle capacity and teacher unavailability
- [ ] Add unassigned and agreement warnings
- [ ] Build and test placement review

## Acceptance criteria
- [ ] Placement review lists every student with an agreement problem
- [ ] Missing and expired agreements both appear
- [ ] Unassigned students produce a warning
EOF

create_issue 21 "Sign-off Workflow and Record Locking" P1 "database,security,authorization,testing" "$AM" "01 03 04 16" <<'EOF'
## Overview
A reusable approval workflow with locked records.

**Related:** BE-24, BE-25 | **SRS:** v2 FR-ASM-04, NFR-SEC-03

## Scope and requirements
- Reusable Draft, Submitted, Checked, Approved states with role attribution.
- Apply to sensory monthly reviews and AFLS reports.
- Lock approved records; later changes need an authorised, audited path.

## Database
Workflow state, attribution and history.

## Checklist
- [ ] Define workflow schema
- [ ] Implement allowed state changes by role
- [ ] Lock approved records
- [ ] Add the authorised, audited change path
- [ ] Apply to sensory monthly reviews
- [ ] Apply to AFLS reports (together with MRU-BE-20)
- [ ] Test skipped steps and edits after approval

## Acceptance criteria
- [ ] Skipping a step is refused
- [ ] Editing an approved record is refused
- [ ] Changes through the authorised path are audited
EOF

create_issue 17 "Preference Assessment API" P2 "api,database,testing" "$ZM" "01 03" <<'EOF'
## Overview
Record and summarise student preferences.

**Related:** BE-23 | **SRS:** v2 FR-PRF-01

## Scope and requirements
- Record item, approach, engagement and duration per date.
- Summaries by Highest, Moderately and Low Preferred, with a configurable item list.

## Expected API
Record observations, retrieve history and summaries.

## Checklist
- [ ] Define item and observation schema
- [ ] Make the item list configurable
- [ ] Build record and history endpoints
- [ ] Build summaries and tests

## Acceptance criteria
- [ ] A student’s preference history can be retrieved by date
EOF

create_issue 18 "Toileting and Water Intake API" P2 "api,database,testing" "$ZM" "01 03" <<'EOF'
## Overview
Record toileting and water intake.

**Related:** BE-07 | **SRS:** v2 FR-CAR-01

## Scope and requirements
- Timed interval entries with codes.
- Water intake in ml with daily totals and validation limits.

## Expected API
Record entries and read daily totals.

## Checklist
- [ ] Define entry schema
- [ ] Build recording endpoints
- [ ] Validate codes and limits
- [ ] Calculate daily totals and test

## Acceptance criteria
- [ ] Daily totals are correct
- [ ] Invalid codes are refused

## Confirm
- What is the code list?
- What are the limits?
EOF

create_issue 19 "Social Skills Questionnaire API" P2 "api,database,testing" "$DB" "01 03" <<'EOF'
## Overview
Store social skills questionnaires.

**Related:** BE-23 | **SRS:** v2 FR-ASM-01

## Scope and requirements
- Seed the item bank for MF-PRO_004-01 and 004-02 by domain.
- Store YES, NO or N/A and notes, with assessor, signature and date.

## Expected API
List items, save and retrieve questionnaires.

## Checklist
- [ ] Design a versioned item bank
- [ ] Obtain item lists and seed them
- [ ] Build questionnaire endpoints
- [ ] Test reading old records after item changes

## Acceptance criteria
- [ ] Past questionnaires remain readable after items change

## Confirm
- Obtain the item lists.
EOF

create_issue 20 "AFLS Tracking and Report Forms API" P2 "api,database,reporting,testing" "$DB" "01 03 21" <<'EOF'
## Overview
Track AFLS skills and report forms.

**Related:** BE-23 | **SRS:** v2 FR-ASM-02–03

## Scope and requirements
- Skill items for six areas with status per learner over time.
- Narrative and item-coded report forms MF-PRO_007-03 to 007-08.

## Expected API
Update skill status, query history, manage report forms.

## Checklist
- [ ] Confirm permission to digitise AFLS content
- [ ] Design skill item and status history schema
- [ ] Build status and history endpoints
- [ ] Build the report forms
- [ ] Connect reports to the sign-off workflow
- [ ] Write tests

## Acceptance criteria
- [ ] A learner’s status history can be queried per skill area

## Confirm
- What is the colour legend?
- Is there permission to digitise AFLS content?
EOF

create_issue 22 "Core Administrative Reports" P2 "api,database,reporting,testing" "$DB" "01 10 14 15" <<'EOF'
## Overview
Provide core administrative reporting.

**Related:** BE-08, BE-25 | **SRS:** v2 1.2, 2.2; v1 FR-126–132

## Scope and requirements
- Enrollment, attendance, progress and longitudinal tracking endpoints.
- Filters by date, student and program.

## Database
Reporting queries and indexing.

## Checklist
- [ ] Confirm the baseline reports
- [ ] Identify the source of attendance data
- [ ] Write report queries and indexes
- [ ] Build endpoints and filters
- [ ] Compare results with source records

## Acceptance criteria
- [ ] Report figures match the source records
- [ ] Reports can be filtered by date, student and program

## Confirm
- Which old reports are in the baseline?
EOF

echo
echo "Done. Created: $created, skipped: $skipped, failed: $failed"
((failed == 0))
