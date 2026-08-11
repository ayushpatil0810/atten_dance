# Atten-Dance — Product Context & Feature Specification

> **Purpose:** This document describes the Atten-Dance application purely from a **product and user-experience perspective**. It explains what the application is, what students can do with it, how its features behave, and the rules behind its attendance calculations.
>
> It intentionally does **not** describe the existing web implementation, source-code structure, programming languages, frameworks, APIs, database technology, or repository files.

---

# 1. What Is Atten-Dance?

**Atten-Dance** is a personal college attendance management application designed for students.

Its purpose is to help students:

- Track attendance for every subject.
- Track lectures and practical/lab sessions separately.
- Know their current attendance percentage.
- Understand which subjects are at risk.
- Know how many classes they can safely skip.
- Calculate how many classes they need to attend to recover from low attendance.
- Test hypothetical attendance scenarios before making a decision.
- Review attendance history.
- Analyze attendance trends.
- Manage multiple semesters.
- Share a semester's subject setup with friends.

The application is designed around a very practical student question:

> **"Can I afford to miss this class?"**

Instead of only showing a percentage, the application turns attendance data into useful decisions.

---

# 2. The Core Idea

Atten-Dance has four simple layers:

## Layer 1 — Record

The student records what happened:

- Which subject?
- Lecture or lab?
- Present or skipped?
- On which date?
- How many sessions happened?

## Layer 2 — Understand

The application calculates:

- Current attendance.
- Subject attendance.
- Overall attendance.
- Lecture attendance.
- Lab attendance.

## Layer 3 — Decide

The application answers:

- How many classes can I safely skip?
- Which subjects are risky?
- How many classes do I need to attend to recover?
- What combination of lectures and labs would get me back above my target?

## Layer 4 — Simulate

The student can ask:

> "What if I attend these classes?"

or:

> "What if I skip these classes?"

without changing their actual attendance.

---

# 3. Who Is It For?

The primary user is a college/university student who has:

- Multiple subjects.
- Regular lectures.
- Practical/lab sessions.
- A minimum attendance requirement.
- A need to manually track attendance.
- A need to make decisions about attending or skipping future classes.

The application is primarily a **personal student tool**, not an institution-wide attendance management system.

---

# 4. Main Features

The application consists of these major features:

1. **Dashboard**
2. **Attendance Logging**
3. **Calendar**
4. **Attendance History**
5. **Analytics**
6. **Safe Skips**
7. **Recovery Planner**
8. **Attendance Predictor**
9. **Semester Management**
10. **Semester Sharing & Import**
11. **Authentication**
12. **Settings & Appearance**
13. **Data Export**

---

# 5. Dashboard

The Dashboard is the student's main home screen.

Its primary purpose is:

> **"How am I doing right now?"**

It gives the student an immediate overview of the active semester.

## Dashboard information

The dashboard can show:

- Overall attendance percentage.
- Attendance threshold/requirement.
- Subject-wise attendance.
- Number of subjects.
- Safe-skip information.
- Subjects that are at risk.
- Warning states.
- Quick access to important actions.

## The dashboard should make important information obvious

For example:

```text
Overall Attendance
78.4%

Required
75%

Safe Skips
3

Subjects at Risk
1
```

The goal is to avoid forcing the student to inspect several screens just to understand their current situation.

---

# 6. Semester Management

Attendance is organized around semesters.

A student can have multiple semesters, such as:

```text
Semester 3
Semester 4
Semester 5
Semester 6
```

One semester can be active at a time.

The active semester is the semester used for the student's current attendance tracking.

---

# 7. Creating a Semester

When creating a semester, the student enters:

### Semester name

Examples:

```text
Semester 5
5th Semester
2026 Odd Semester
```

### Attendance threshold

The default requirement is:

```text
75%
```

The threshold can be configured between:

```text
50% and 100%
```

### Subjects

The student can add as many subjects as needed.

For each subject, the student specifies whether it contains:

- Lectures
- Labs
- Both

Example:

```text
Data Structures
✓ Lecture
✓ Lab

Operating Systems
✓ Lecture
✗ Lab

Database Systems
✓ Lecture
✓ Lab
```

A subject must have at least one type enabled.

---

# 8. Editing a Semester

Students can modify their semester information.

They can:

- Rename the semester.
- Change the attendance requirement.
- Add subjects.
- Remove subjects.
- Rename subjects.
- Change whether a subject has lectures/labs.

There is an important protection:

> If attendance has already been recorded for a particular subject type, that type should not simply be disabled because doing so could invalidate existing attendance information.

For example:

```text
Operating Systems
Lecture attendance already recorded
```

The student should not be able to casually remove the Lecture category afterward.

---

# 9. Switching Semesters

Students can maintain multiple semesters and switch between them.

When a student switches the active semester, the application should update all relevant information:

- Dashboard
- Attendance logging
- Calendar
- Analytics
- Safe Skips
- Recovery
- Predictor
- History

Attendance belonging to one semester must never be mixed with another semester.

---

# 10. Attendance Logging

Attendance Logging is one of the most frequently used features.

The student selects a date and records the classes that happened on that date.

The student can mark:

- Present
- Bunked/Skipped

for each:

- Lecture
- Lab

---

# 11. Date Selection

The student can select the date for which they want to record attendance.

The experience should support:

- Previous day.
- Next day.
- Calendar selection.
- Quick access to today.
- Clear indication of the currently selected date.

Future dates should not be treated as normal attendance-entry dates.

---

# 12. Lecture and Lab Separation

Attendance is separated into two categories:

## Lectures

Examples:

- Mathematics lecture
- Operating Systems lecture
- Database Systems lecture

## Labs

Examples:

- Database lab
- Computer Networks lab
- Programming lab

This separation is important because lecture and lab percentages are calculated independently.

---

# 13. Present and Bunked

For every class/session, the student can choose:

### Present

The session counts as:

```text
Attended
```

### Bunked

The session counts as:

```text
Skipped
```

Internally, these represent attended and skipped sessions.

The interface can use student-friendly terminology such as:

- Present
- Bunked

---

# 14. No Class

The student does not have to mark every subject every day.

If a subject did not have a class that day, the student simply leaves it unmarked.

Unmarked entries mean:

> **No class happened.**

No attendance record is created for an unmarked subject/session.

This is important because students usually have different schedules on different days.

---

# 15. Multiple Classes of the Same Subject

A subject can occur more than once on the same day.

For example:

```text
Monday

Mathematics Lecture
Mathematics Lecture
```

The student can add another instance of the same class.

The sessions can be identified as:

```text
L1
L2
L3
```

For labs:

```text
Lab 1
Lab 2
```

This allows the application to accurately represent days where a subject has multiple sessions.

---

# 16. Bulk Attendance Actions

For convenience, students can perform bulk actions.

Examples:

```text
Mark all lectures Present
Mark all lectures Bunked
Reset lectures
```

The same type of actions can be applied to labs.

This is especially useful when a student attended most of the day's classes and wants to mark them quickly.

---

# 17. Already Logged Attendance

When the student selects a date that already has attendance records, those records should be clearly identified as already logged.

This prevents accidental duplicate entries.

The student can review the existing entries and correct them if necessary.

---

# 18. Correcting Attendance

Students sometimes make mistakes.

The application allows previously logged attendance records to be removed so that the student can correct the record.

For example:

```text
Monday

Database Systems — Present
```

If the student realizes it should have been:

```text
Database Systems — Bunked
```

they can remove/correct the old entry and record the correct status.

---

# 19. Attendance Calculation

This is one of the most important rules in the application.

Lecture and lab attendance are treated as separate categories.

## Lecture percentage

```text
Lecture Attendance =
Lectures Attended / Total Lectures × 100
```

## Lab percentage

```text
Lab Attendance =
Labs Attended / Total Labs × 100
```

---

# 20. Overall Attendance Calculation

If a subject/semester has both lectures and labs:

```text
Overall Attendance =
(Lecture Percentage + Lab Percentage) / 2
```

Example:

```text
Lectures = 80%
Labs = 70%

Overall =
(80 + 70) / 2

= 75%
```

This is a fundamental rule.

The application does **not** simply combine every lecture and lab session into one large pool and calculate:

```text
Total attended / Total sessions
```

when both categories exist.

---

# 21. If Only Lectures Exist

If there are no labs:

```text
Overall = Lecture Percentage
```

Example:

```text
Lectures = 8/10
Attendance = 80%

Overall = 80%
```

---

# 22. If Only Labs Exist

If there are no lectures:

```text
Overall = Lab Percentage
```

Example:

```text
Labs = 6/8
Attendance = 75%

Overall = 75%
```

---

# 23. If There Is No Attendance Yet

If there are no attendance sessions recorded, the application treats the percentage as:

```text
100%
```

This prevents a new semester from immediately appearing as 0%.

---

# 24. Attendance Threshold

Every semester has its own attendance threshold.

The default is:

```text
75%
```

The student can configure it between:

```text
50% and 100%
```

The threshold determines:

- Whether attendance is considered safe.
- How many classes can be skipped.
- Whether a subject is at risk.
- How much recovery is required.
- Whether a prediction is above or below the required level.

---

# 25. Subject-Level Attendance

The application shows attendance separately for every subject.

A subject can display:

```text
Database Systems
Overall: 82.5%

Lecture: 85%
Lab: 80%
```

The student can therefore identify which individual subjects need attention.

---

# 26. Attendance Status

Attendance values are interpreted relative to the threshold.

### Safe

Attendance is at or above the required threshold.

### Warning

Attendance is close to the threshold.

### Danger / At Risk

Attendance is significantly below the threshold.

The exact visual treatment can vary, but the meaning should remain clear.

---

# 27. Safe Skips

**Safe Skips** is one of the central features of Atten-Dance.

It answers:

> **"How many more classes can I skip without falling below my required attendance?"**

For each subject, the application can show:

- Safe lecture skips.
- Safe lab skips.
- Combined safe skips.

---

# 28. Safe Skip Example

Suppose:

```text
Current attendance = 80%
Required = 75%
```

The application calculates how many future skipped classes can be added before the attendance would fall below 75%.

The result might be:

```text
Safe skips: 2
```

The student can then make an informed decision instead of guessing.

---

# 29. Safe Skip Calculation

For a particular attendance category, the conceptual calculation is:

```text
safe skips =
floor(
  (attended - threshold × total)
  / threshold
)
```

The threshold is represented as a decimal ratio during calculation.

Safe skips cannot be negative.

If the result is negative, the application reports:

```text
0 safe skips
```

---

# 30. Lecture Safe Skips

The application can separately calculate:

```text
Lecture safe skips
```

This answers:

> "How many lectures can I skip?"

---

# 31. Lab Safe Skips

The application can separately calculate:

```text
Lab safe skips
```

This answers:

> "How many labs can I skip?"

---

# 32. Combined Safe Skips

For subjects that have both lectures and labs, the application can provide a combined/conservative safe-skip value.

This prevents a student from looking only at one category while accidentally putting the other category below the required level.

---

# 33. Safe Skip Combinations

The application can also show possible combinations.

For example:

```text
Skip 2 Lectures + 1 Lab
Result: 75.4%
```

or:

```text
Skip 1 Lecture + 2 Labs
Result: 75.1%
```

This is useful because students may have different choices about which classes they can miss.

---

# 34. On Thin Ice

The application has an important warning state:

> **On Thin Ice**

This means the student is currently at or above the threshold but has no safe skips remaining.

Example:

```text
Operating Systems
Attendance: 75.2%

Safe skips: 0

⚠ On Thin Ice
```

The meaning is:

> One more skip can push the attendance below the required threshold.

---

# 35. Recovery Planner

Recovery is designed for students who are already below the required attendance.

It answers:

> **"How many classes do I need to attend to get back to my target?"**

For each subject, the application can show:

- Current percentage.
- Lecture sessions needed.
- Lab sessions needed.
- Overall recovery options.

---

# 36. Recovery Calculation

For a single attendance category, the application solves:

```text
(attended + n) / (total + n) >= threshold
```

The number of sessions required is:

```text
sessions needed =
ceil(
  (threshold × total - attended)
  / (1 - threshold)
)
```

The result is the smallest number of future sessions that must be attended to reach the target.

---

# 37. Recovery Example

Suppose:

```text
Current attendance = 60%
Required = 75%
```

The application calculates the minimum number of future classes that must be attended.

The result might be presented as:

```text
Attend 6 more lectures
to recover to 75%
```

The student does not need to manually calculate this.

---

# 38. Lecture Recovery

The application can answer:

> "How many more lectures do I need to attend?"

Example:

```text
Mathematics

Lecture Attendance: 68%
Lecture Recovery: 4 classes
```

---

# 39. Lab Recovery

Similarly:

> "How many more labs do I need to attend?"

Example:

```text
Database Systems

Lab Attendance: 55%
Lab Recovery: 5 labs
```

---

# 40. Overall Recovery

When both lectures and labs exist, recovery becomes more complicated because the overall percentage is:

```text
(Lecture Percentage + Lab Percentage) / 2
```

The application therefore considers different possibilities.

For example:

```text
Attend 5 lectures
+ 2 labs
→ 75.3%
```

---

# 41. Recovery Combinations

The application can generate combinations of future attendance.

For example:

```text
Option 1
Attend 8 lectures
Result: 75.1%

Option 2
Attend 5 lectures + 2 labs
Result: 75.4%

Option 3
Attend 3 lectures + 4 labs
Result: 75.8%
```

This gives the student flexibility.

---

# 42. Impossible Recovery Paths

Some recovery paths may be impossible.

For example, relying only on lectures may not be enough if the lab percentage is too low.

The application should clearly communicate this.

Example:

```text
Lecture-only recovery
Impossible

Lab attendance is too low.
```

Instead of showing a confusing negative number.

---

# 43. Custom Recovery Target

The Recovery feature allows the student to choose a target percentage.

The target can range from:

```text
50% → 100%
```

Examples:

```text
What do I need to reach 80%?
```

or:

```text
What do I need to reach 90%?
```

The application recalculates the recovery requirements based on the selected target.

---

# 44. Custom Target Results

For a selected target, the application can show:

- Current overall attendance.
- Sessions needed overall.
- Lecture-only recovery.
- Lab-only recovery.
- Lecture/lab combinations.
- Subject-specific recovery.

This turns Recovery into a planning tool rather than just a warning.

---

# 45. Attendance Predictor

The Predictor is a **what-if simulator**.

It answers:

> **"What will my attendance become if I attend or skip future classes?"**

The most important rule is:

> **Predictions do not change actual attendance.**

Everything inside the Predictor is temporary.

---

# 46. Predictor — Overall Mode

Overall Mode provides a quick simulator.

The student can adjust:

### Lectures

```text
Attend: + / -
Skip: + / -
```

### Labs

```text
Attend: + / -
Skip: + / -
```

The predicted percentage changes immediately.

Example:

```text
Current: 76.4%

Attend 3 lectures
Skip 1 lab

Predicted: 79.1%
```

---

# 47. Predictor — Subject Mode

Subject Mode provides more precise control.

The student can simulate attendance by subject.

Example:

```text
Data Structures
L1 — Present
L2 — Present
L3 — Bunked

Operating Systems
L1 — Present

Database Systems
Lab 1 — Bunked
```

The application recalculates:

- Subject percentages.
- Overall percentage.
- Difference from the current percentage.

---

# 48. Predictor Results

The Predictor should show:

### Predicted Overall

Large percentage.

### Current Overall

The real current percentage.

### Difference

Example:

```text
Current: 76.4%
Predicted: 79.1%

+2.7%
```

The difference can be positive or negative.

---

# 49. Predictor Subject Breakdown

For each subject, the Predictor can show:

- Original percentage.
- Predicted percentage.
- Difference.
- Progress indicator.
- Threshold status.

Example:

```text
Operating Systems

Current: 71.0%
Predicted: 76.5%

+5.5%
```

---

# 50. Predictor Reset

The student can reset the simulation.

Resetting:

- Removes all hypothetical changes.
- Restores the current real attendance state.
- Does not delete attendance.
- Does not save anything.

---

# 51. Calendar

The Calendar provides a visual way to explore attendance by date.

It can show:

- Current month.
- Previous/next months.
- Dates with attendance records.
- Selected date.
- Today.

A student can select a date and move toward viewing/logging attendance for that date.

---

# 52. History

History answers:

> **"What attendance have I recorded in the past?"**

It is a chronological view of actual attendance events.

Example:

```text
Monday, August 10

✓ Data Structures — Lecture
✗ Operating Systems — Lecture
✓ Database Systems — Lab

Friday, August 7

✓ Mathematics — Lecture
✗ Computer Networks — Lecture
```

History is different from Analytics:

### History

Shows actual recorded events.

### Analytics

Shows calculated insights based on those events.

---

# 53. History Details

A history entry can contain:

- Date.
- Subject.
- Lecture/lab.
- Present/bunked status.
- Session number when multiple sessions exist.

The student can correct/delete an entry when necessary.

---

# 54. Analytics

Analytics provides a deeper view of attendance.

It can show:

- Overall attendance.
- Lecture attendance.
- Lab attendance.
- Subject comparison.
- Attendance trends.
- Attendance distribution.
- Safe skips.
- Recovery information.

The purpose is:

> **"Help me understand my attendance beyond one percentage."**

---

# 55. Subject Analytics

For every subject, analytics can provide:

```text
Subject
Lecture:
  Attended
  Total
  Percentage

Lab:
  Attended
  Total
  Percentage

Combined:
  Attended
  Total
  Percentage

Safe Skips:
  Lecture
  Lab
  Combined

Recovery:
  Lecture
  Lab
```

---

# 56. Overall Analytics

Overall analytics can provide:

- Total attended.
- Total sessions.
- Overall percentage.
- Lecture recovery.
- Lab recovery.
- Recovery combinations.
- Lecture safe skips.
- Lab safe skips.
- Safe-skip combinations.

---

# 57. Trends

Analytics can help the student understand whether attendance is:

- Improving.
- Declining.
- Stable.

A mobile version can present trends visually with simple charts and summaries.

The important thing is that charts should answer questions, not simply display data.

---

# 58. Semester Sharing

Students can share their semester setup with friends.

This is useful when classmates have the same subjects.

Instead of manually creating every subject, one student can share the semester structure.

---

# 59. Share Code

A semester can generate a short share code.

The code is:

- Short.
- Easy to copy.
- Easy to send to a friend.

The friend can enter the code to import the semester.

---

# 60. What Gets Shared?

The semester structure can include:

- Semester name.
- Attendance threshold.
- Subject names.
- Whether each subject has lectures.
- Whether each subject has labs.

---

# 61. What Does NOT Get Shared?

A student's personal attendance history should not be copied.

For example:

Student A has:

```text
Database Systems
85% attendance
```

Student B imports the semester.

Student B gets:

```text
Database Systems
No attendance recorded yet
```

The semester structure is copied, not the personal attendance.

---

# 62. Importing a Semester

The student enters a friend's share code.

The application creates a separate semester in their account.

The imported semester becomes their own semester configuration.

This saves time when multiple students have the same subjects.

---

# 63. Authentication

The application supports user accounts.

Students can:

- Create an account.
- Sign in.
- Sign out.
- Continue using their own saved attendance data.

Authentication exists so each student's semesters and attendance remain associated with their account.

---

# 64. Settings

Settings provide application-level preferences.

The main appearance options are:

- Dark
- Light
- System

---

# 65. Dark Mode

The dark appearance is a major part of the application's visual identity.

It uses:

- Dark backgrounds.
- Dark cards.
- Bright accent colors.
- Subtle borders.
- Soft glow effects.
- Rounded cards.
- High-contrast percentages.

The overall feel is intended to be:

- Modern.
- Premium.
- Clean.
- Slightly playful.
- Student-friendly.

---

# 66. Light Mode

The light appearance provides the same functionality with:

- Light backgrounds.
- Light cards.
- Dark text.
- Subtle borders.
- Semantic success/warning/danger colors.

The functionality should remain identical between themes.

---

# 67. System Theme

The application can follow the device/system appearance.

If the device switches between light and dark mode, the application can follow the system preference.

---

# 68. Data Export

Students can export their attendance data as a backup.

The exported information can contain:

- Export version.
- Export date/time.
- Settings.
- Semesters.
- Subjects.
- Attendance records.

The goal is:

> **Give students a way to keep a backup of their attendance data.**

---

# 69. Data Organization

The application follows a simple hierarchy:

```text
Student
   ↓
Semester
   ↓
Subjects
   ↓
Attendance Sessions
```

Example:

```text
Rahul
  └── Semester 5
       ├── Data Structures
       │    ├── Lectures
       │    └── Labs
       │
       ├── Operating Systems
       │    └── Lectures
       │
       └── Database Systems
            ├── Lectures
            └── Labs
```

---

# 70. Core User Journey

A typical student journey looks like this:

## First use

```text
Create account
       ↓
Create semester
       ↓
Set attendance requirement
       ↓
Add subjects
       ↓
Start tracking
```

## Every day

```text
Open app
   ↓
Log today's attendance
   ↓
See updated percentage
```

## Before skipping a class

```text
Open Safe Skips
       ↓
Check subject
       ↓
See how many skips remain
       ↓
Make decision
```

## If attendance becomes low

```text
Open Recovery
       ↓
See how many classes are needed
       ↓
Choose recovery target
       ↓
Follow plan
```

## Before making a future decision

```text
Open Predictor
       ↓
Simulate attendance
       ↓
See predicted percentage
       ↓
Reset without changing real data
```

---

# 71. The Application's Most Important Questions

Every major feature exists to answer one of these questions.

### Dashboard

> How am I doing?

### Attendance Logging

> What happened today?

### Calendar

> When did I attend/miss classes?

### History

> What have I recorded?

### Analytics

> What does my attendance data look like?

### Safe Skips

> How many classes can I miss?

### Recovery

> How many classes do I need to attend?

### Predictor

> What happens if I attend/skip future classes?

### Semester Management

> How do I organize different semesters?

### Sharing

> Can I quickly use the same subject setup as my friend?

---

# 72. Important Attendance States

The application should make these states obvious.

## Excellent

Attendance comfortably above the threshold.

Example:

```text
88%
✓ Healthy
```

## Safe

Attendance above the threshold with room for skips.

Example:

```text
80%
3 safe skips
```

## On Thin Ice

Attendance above the threshold but zero safe skips.

Example:

```text
75.2%
⚠ On Thin Ice
0 safe skips
```

## At Risk

Attendance below the threshold.

Example:

```text
69%
⚠ Below requirement
```

## Recovering

Attendance is below the threshold and the student has a recovery requirement.

Example:

```text
69%
Attend 7 more classes
```

---

# 73. Mobile-Friendly Product Direction

The mobile application should not feel like a small desktop application.

The experience should prioritize:

- One-handed use.
- Large touch targets.
- Quick attendance entry.
- Minimal typing.
- Fast access to today's attendance.
- Clear visual status.
- Simple navigation.
- Easy-to-understand numbers.

---

# 74. Recommended Mobile Home Structure

A useful mobile home screen can be organized as:

```text
┌──────────────────────────────┐
│ Semester 5              ▼    │
├──────────────────────────────┤
│                              │
│       78.4%                  │
│   Overall Attendance         │
│   Required: 75%              │
│                              │
├──────────────────────────────┤
│  Log Today                   │
├───────────────┬──────────────┤
│ Safe Skips    │ Recovery     │
├───────────────┼──────────────┤
│ Predictor     │ Analytics    │
├──────────────────────────────┤
│ Subjects                     │
│                              │
│ Data Structures     82%      │
│ ████████████████░░           │
│ 3 safe skips                 │
│                              │
│ Operating Systems    72%     │
│ ██████████████░░░░           │
│ ⚠ At Risk                   │
└──────────────────────────────┘
```

This is a product/UX direction, not a requirement to reproduce a specific layout.

---

# 75. Recommended Mobile Attendance Screen

A mobile attendance screen should prioritize speed.

Example:

```text
Monday, August 10

LECTURES

Data Structures
[ Present ] [ Bunked ]

Operating Systems
[ Present ] [ Bunked ]

Database Systems
[ Present ] [ Bunked ]


LABS

Database Systems
[ Present ] [ Bunked ]


             Save Attendance
```

The selected date should always remain obvious.

---

# 76. Recommended Mobile Safe Skips Screen

A useful layout:

```text
SAFE SKIPS

Overall
3 skips

Required
75%


Data Structures
Lecture     4
Lab         2
Combined    2

Operating Systems
Lecture     0
⚠ On Thin Ice

Database Systems
Lecture     3
Lab         1
Combined    1
```

---

# 77. Recommended Mobile Recovery Screen

A useful layout:

```text
RECOVERY

Current
68.2%

Required
75%


You need to recover.

Lecture-only
Attend 8

Lab-only
Attend 5


Recommended combinations

5 Lectures + 2 Labs
→ 75.4%

3 Lectures + 4 Labs
→ 75.7%


Target
[ 75% ────────●── 85% ]
```

---

# 78. Recommended Mobile Predictor Screen

A useful layout:

```text
PREDICTOR

Predicted
82.1%

Current
78.4%

+3.7%


Overall | Subject


LECTURES
Attend      -  3  +
Skip        -  1  +

LABS
Attend      -  1  +
Skip        -  0  +


Subject Breakdown

Data Structures
82.1%  +2.4%

Operating Systems
74.5%  -1.2%
```

Again, the important requirement is the behavior, not this exact layout.

---

# 79. Recommended Mobile Navigation

A practical mobile navigation model could be:

```text
Home
Log
Calendar
Insights
More
```

Where Insights contains:

```text
Analytics
Safe Skips
Recovery
Predictor
```

and More contains:

```text
History
Semesters
Settings
Export
```

This is a suggested mobile organization.

---

# 80. Quick Actions

The most frequently used actions should be easy to access.

Recommended quick actions:

### Log Attendance

For today's classes.

### Safe Skips

For deciding whether a class can be missed.

### Recovery

For students below the threshold.

### Predictor

For testing future scenarios.

---

# 81. What the Application Should Feel Like

The product should feel:

### Fast

Logging attendance should take seconds.

### Clear

A student should immediately understand whether they are safe or at risk.

### Helpful

The application should answer "what should I do?" rather than only display raw statistics.

### Personal

It should feel like a student's private attendance companion.

### Slightly playful

The "bunk" and "safe skip" concepts should make attendance tracking less boring.

### Trustworthy

Attendance calculations must be consistent and predictable.

---

# 82. Important Product Principles

## Principle 1 — Numbers should have meaning

Do not show a percentage without explaining its implication when useful.

Instead of:

```text
73%
```

prefer:

```text
73%
2.0% below requirement
```

or:

```text
73%
Attend 3 more classes to recover
```

---

## Principle 2 — Decision support over raw data

Safe Skips and Recovery are central to the product.

---

## Principle 3 — Keep prediction separate from reality

A student should be able to experiment freely without worrying about corrupting their actual attendance.

---

## Principle 4 — Respect lecture/lab differences

Lecture and lab attendance are separate dimensions.

---

## Principle 5 — Make mistakes recoverable

Students should be able to correct attendance records.

---

## Principle 6 — Make risk visible

The application should clearly communicate:

- At risk.
- On thin ice.
- Safe.
- Recovering.

---

# 83. Edge Cases

The application should handle:

- No semester.
- No subjects.
- One subject.
- Lecture-only subject.
- Lab-only subject.
- Lecture + lab subject.
- No attendance recorded yet.
- Attendance exactly at threshold.
- Attendance below threshold.
- Attendance far above threshold.
- Multiple classes of the same subject on one day.
- Partial attendance logging.
- A date that has already been logged.
- Invalid semester share code.
- Deleted attendance record.
- Multiple semesters.
- Custom thresholds.
- Very high target percentages.
- Recovery that is impossible through one attendance category.

---

# 84. No Active Semester

If a student has no active semester, the application should provide a clear empty state:

```text
No active semester

Create a semester to start tracking attendance.

[ Create Semester ]

[ Import From Friend ]
```

The user should never be left on an empty dashboard with no explanation.

---

# 85. No Attendance Yet

For a new semester:

```text
No attendance recorded yet.

Start by logging today's classes.
```

The dashboard can still show the configured subjects and threshold.

---

# 86. No Safe Skips

If the student has zero safe skips:

```text
0 safe skips
```

If they are still above the threshold, show:

```text
⚠ On Thin Ice
```

If they are already below the threshold, show:

```text
⚠ At Risk
```

Do not imply that "0 safe skips" means the student is necessarily below the threshold.

---

# 87. Recovery Already Complete

If the student is already above a selected target:

```text
✓ Target achieved

Your current attendance is already above 85%.
```

There should be no unnecessary recovery number.

---

# 88. Target of 100%

100% is a special mathematical edge case.

If the student is already at 100%:

```text
Target achieved.
```

If they are below 100%, the application should explain that reaching exactly 100% may not be possible through a finite number of future attended sessions under the normal attendance model.

The behavior should be clearly defined rather than producing a confusing mathematical result.

---

# 89. Data Ownership

Each student's attendance is personal.

Semester sharing is intentionally different from sharing attendance.

A shared semester provides a convenient class configuration, while each student maintains their own attendance independently.

---

# 90. Features That Are NOT Part of the Current Product

To prevent accidental scope expansion, the current application should not be assumed to include:

- Automatic attendance detection.
- GPS attendance.
- Bluetooth attendance.
- QR attendance.
- NFC attendance.
- Camera-based attendance.
- College ERP integration.
- Teacher attendance management.
- Institution dashboards.
- Timetable management.
- Automatic class scheduling.
- Grade/marks tracking.
- CGPA calculation.
- Assignment tracking.
- Exam scheduling.
- Student messaging.
- Social feeds.

These could be future products/features, but they are not part of the current Atten-Dance concept.

---

# 91. Future Mobile Possibilities

The following are possible enhancements, but should be treated as **new features**, not existing functionality.

## Offline attendance

Allow students to log attendance without internet and synchronize later.

## Notifications

Potential reminders:

- "Log today's attendance."
- "You are on thin ice."
- "Attendance dropped below 75%."

## Timetable

Allow students to define their weekly class schedule.

## Smart attendance suggestions

If the app knows today's timetable, it could automatically prepare the attendance-entry screen.

## Home-screen widgets

Display:

```text
Overall: 78.4%
Safe skips: 3
```

## Native sharing

Share semester setup directly through the phone's share sheet.

---

# 92. Product Scope Summary

At its core, Atten-Dance is:

```text
A personal attendance tracker
            +
Attendance analytics
            +
Safe-skip calculator
            +
Recovery planner
            +
Future attendance simulator
```

That combination is what makes the application different from a simple attendance counter.

---

# 93. Complete Feature Map

```text
ATTEN-DANCE
│
├── Authentication
│   ├── Sign up
│   ├── Sign in
│   └── Sign out
│
├── Dashboard
│   ├── Overall attendance
│   ├── Threshold
│   ├── Subject overview
│   ├── Safe skips
│   ├── Risk indicators
│   └── Quick actions
│
├── Attendance
│   ├── Select date
│   ├── Lectures
│   │   ├── Present
│   │   ├── Bunked
│   │   └── Multiple sessions
│   ├── Labs
│   │   ├── Present
│   │   ├── Bunked
│   │   └── Multiple sessions
│   ├── Bulk actions
│   └── Correct/delete records
│
├── Calendar
│   ├── Month navigation
│   ├── Attendance indicators
│   └── Date selection
│
├── History
│   ├── Chronological records
│   ├── Lecture/lab details
│   └── Corrections
│
├── Analytics
│   ├── Overall
│   ├── Subject statistics
│   ├── Lecture statistics
│   ├── Lab statistics
│   └── Trends
│
├── Safe Skips
│   ├── Lecture skips
│   ├── Lab skips
│   ├── Combined skips
│   ├── Combinations
│   └── Thin Ice
│
├── Recovery
│   ├── Current attendance
│   ├── Sessions needed
│   ├── Lecture recovery
│   ├── Lab recovery
│   ├── Combinations
│   └── Custom target
│
├── Predictor
│   ├── Overall mode
│   ├── Subject mode
│   ├── Attend simulation
│   ├── Skip simulation
│   ├── Subject predictions
│   └── Reset
│
├── Semesters
│   ├── Create
│   ├── Edit
│   ├── Switch
│   ├── Activate/deactivate
│   ├── Delete
│   ├── Share
│   └── Import
│
└── Settings
    ├── Dark
    ├── Light
    ├── System
    └── Data export
```

---

# 94. Core Business Rules — Quick Reference

```text
DEFAULT THRESHOLD
75%

ALLOWED THRESHOLD
50%–100%

LECTURE PERCENTAGE
attended lectures / total lectures × 100

LAB PERCENTAGE
attended labs / total labs × 100

OVERALL WHEN BOTH EXIST
(lecture percentage + lab percentage) / 2

OVERALL WHEN ONLY LECTURES EXIST
lecture percentage

OVERALL WHEN ONLY LABS EXIST
lab percentage

NO SESSIONS
100%

SAFE SKIPS
floor((attended - threshold × total) / threshold)

RECOVERY
ceil((threshold × total - attended) / (1 - threshold))

UNMARKED CLASS
No class / no attendance record

PREDICTOR
Temporary simulation only

SHARING
Semester structure only, not attendance history
```

---

# 95. Core User Stories

## Account

- I can create an account.
- I can sign in.
- I can sign out.
- My attendance belongs to my account.

## Semester

- I can create a semester.
- I can set its attendance requirement.
- I can add subjects.
- I can specify lectures/labs.
- I can edit the semester.
- I can switch semesters.
- I can delete a semester.

## Attendance

- I can choose a date.
- I can mark a lecture present.
- I can mark a lecture bunked.
- I can mark a lab present.
- I can mark a lab bunked.
- I can record multiple sessions.
- I can correct mistakes.

## Decision Support

- I can see my current percentage.
- I can see safe skips.
- I can see subjects at risk.
- I can see recovery requirements.
- I can choose a recovery target.
- I can simulate future attendance.

## Organization

- I can view a calendar.
- I can view history.
- I can view analytics.
- I can manage multiple semesters.

## Sharing

- I can share my semester structure.
- I can import my friend's semester structure.

## Data

- I can choose the application theme.
- I can export my data.

---

# 96. Final Product Definition

If the entire application needs to be explained in one paragraph:

> **Atten-Dance is a personal college attendance companion that lets students organize their semesters and subjects, manually record lecture and lab attendance, see their current attendance percentages, understand which subjects are at risk, calculate how many classes they can safely skip, determine how many classes they need to attend to recover, experiment with future attendance scenarios without changing their real records, review their attendance history and analytics, and share semester structures with friends.**

---

# 97. The Most Important Thing to Preserve

The application should not become just another attendance counter.

Its defining feature is the transition:

```text
Attendance Data
      ↓
Understanding
      ↓
Decision
      ↓
Action
```

A student should be able to open the app and quickly answer:

> **"Where do I stand?"**

then:

> **"What can I safely do?"**

and finally:

> **"What happens if I do it?"**

That is the core experience of Atten-Dance.
