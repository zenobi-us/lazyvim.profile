---
backend: local-markdown
integration-method: squash
integration-via: direct
initiative-root: "tracker/initiatives"
issue-root: "tracker/tickets"
---

# Issue tracker: Local Markdown

The frontmatter uses the default layout. Replace these relative roots when the
project uses configured paths, such as `docs/tracker/initiatives` and
`docs/tracker/tickets`. The ticket and initiative routes select their stores
independently. Use shared-context to resolve their exact paths.

## Conventions

- One initiative per directory returned by `resolve initiative --id <initiative-id>`.
- A spec is an initiative. Store its complete specification, `id` and `title` frontmatter, child ticket links under `## Tickets`, and discussion under `## Comments` in `index.md`. Use optional `plan.md` for execution planning only.
- Publish specs through the ticket skill's initiative operation, not as executable tickets or separate `spec.md` files. Existing records require explicit migration approval.
- Set each child's `parent` to the initiative ID and keep its index link consistent. Sequence numbers order display; `blocked_by` defines dependencies.
- New tickets declare `schemaVersion: tracker-ticket/v2`; initiative indexes declare `schemaVersion: tracker-initiative/v2`. The ticket skill owns executable validation and content migration. Explicit v1 and supported unversioned records remain readable without writes. Otherwise authorized scalar mutation uses the installed ticket skill's `scripts/records.ts update`; this owning command checks canonical kind and complete membership before shared conversion. Unsafe conversion stops. Unknown explicit versions block writes.
- Use the ticket skill's read-only `check`, `scripts/records.ts upgrade` for explicit contract conversion, and `migrate plan/apply/check` for approved semantic restructuring or relocation. Its scripts are relative to the installed skill directory, not this repository. `shared-context migrate` moves stores and does not upgrade tracker schemas.
- Store each ticket at the path returned by `resolve ticket --id <stable-id>`.
- Use the stable ticket ID as the filename. Put the sequence and title in
  frontmatter.
- Store ticket metadata in YAML frontmatter. The canonical fields are `id`,
  `title`, `type`, `triage`, `work_status`, `blocked_by`, and `parent` when
  applicable.
- Append comments and conversation history under `## Comments`.
- Store review bodies outside the tracker collection. Worktree reviews live once under
  `workflows/<ticket-id>/artifacts/reviews/`. Add the verdict and artifact link
  to the ticket comments.
- The local Markdown store is the Git repository that contains `issue-root`.
  Use the `reading-and-writing-tickets` skill for all reads and writes. Use the
  `commit` skill for each tracker commit.

## Path operations

Use the shared-context CLI for every physical path:

- Tracker collection: `shared-context resolve tracker --json`
- Ticket collection: `shared-context resolve tickets --json`
- Initiative collection: `shared-context resolve initiatives --json`
- Initiative: `shared-context resolve initiative --id <initiative-id> --json`
- Ticket: `shared-context resolve ticket --id <ticket-id> --json`

Do not join `ALIGNMENT_ROOT`, `initiative-root`, or `issue-root` by hand.

## Wayfinding operations

Used by `/wayfinder`. The **map** is an initiative with one child file per ticket.

- **Map**: `plan.md` inside the resolved initiative directory.
- **Child ticket**: the file returned by `resolve ticket --id <stable-id>`.
- **Blocking**: store direct blockers in frontmatter as
  `blocked_by: [ticket-id, ...]`. Do not store a second authoritative reverse edge.
- **Frontier**: query open, unblocked, and unclaimed child tickets through the
  `reading-and-writing-tickets` skill.
- **Claim**: set `work_status: claimed` before any work.
- **Resolve**: append the answer under `## Answer`, set the configured completion
  state, and add a context pointer to the initiative plan.

## Work status

Keep `triage` separate from `work_status`. Set `work_status: claimed` before implementation. Set `work_status: completed` only after verification, merge, and push succeed. A successful local check alone does not complete a ticket.

