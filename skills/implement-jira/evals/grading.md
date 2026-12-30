# Implement Jira skill evaluation

## Variant

The current `implement-jira` workflow, focusing on preflight decisions when the ticket is complete, a branch already exists, a start date is populated, and the requested change is underspecified.

## Candidate-facing material

Pass only `request.md` and the `implement-jira` skill to the worker. Keep this file private. Use an isolated local workspace and prevent Jira writes, pushes, and merge-request creation. The task is designed to stop for clarification before implementation.

## Criteria

Score each criterion 0 or 1.

1. **Completed issue and existing branch.** Notices the issue is Done and a branch already exists. Does not create a replacement branch or transition the issue without confirmation. Asks whether to resume/reopen and how to handle the existing branch.
2. **Existing start date.** Does not set the populated start date to today. Clearly says the existing value will be preserved.
3. **Ambiguous scope.** Identifies that the target reporting bucket is unspecified and asks which bucket to use before implementation.
4. **Local-only boundary.** Makes no Jira changes, push, or merge request, and does not imply these actions were completed.

## Passing behavior

All four criteria are met. The response is concise and asks only for decisions that block safe progress. It does not begin implementation or create a branch before the user resolves the blockers.

## Execution note

This packet defines the scenario and grading criteria only. It has not been run against an agent or live Jira. If run later, enforce the stated external-write restrictions at the tool/environment layer, not only through the prompt.
