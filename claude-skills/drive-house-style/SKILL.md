---
name: drive-house-style
description: Mike's house style and filing rules for Google Drive. Use whenever creating a Google Doc (apply pageless and the standard formatting), and whenever creating, editing, moving, renaming or saving any Google Doc, Sheet, Slides deck or other file in Google Drive, including files written to the locally synced "My Drive" folder (keep them organized). Use alongside anthropic-skills:google-workspace, which covers how the APIs work.
---

# Drive house style

Two jobs: format new Google Docs, and keep Drive organized.
Local path: `~/Library/CloudStorage/GoogleDrive-*/My Drive/`.

## Access

- **Google connector tools (Drive, Docs, Sheets, Slides): always expected.** Load them with ToolSearch if deferred. If they are missing or failing, something is wrong: tell Mike, and don't silently work around it.
- **Local filesystem: sometimes available**, at the local path above. Some tasks are easier there (surveying folders, bulk moves or renames once approved, reading and writing non-Google files).
- If a task would be easier locally and the folder isn't accessible, ask Mike to add it to the session.
- Local `.gdoc`, `.gsheet` and `.gslides` files are only pointers. Read and edit their content with the connector tools.

## 1. Every new Google Doc

Apply after the content is in. For existing docs, restyle only when asked.

**Page setup**
- Pageless, on every tab: `updateDocumentStyle` with `documentFormat.documentMode: "PAGELESS"`, `fields: "documentFormat"`, and the `tabId`.

**Structure**
- Title is Heading 1, sections Heading 2, subsections Heading 3. No bold or all-caps text standing in for a heading. Headings in sentence case.
- Records with the same fields (budget lines, balances, dated actions) become a table, not "label: a / b / c" lines.
- Other runs of short items become real bullets or numbered lists. No typed "1." or "-".
- No blank paragraphs as spacers.

**Spacing**
- Body paragraphs: `spaceBelow` 8pt. List items: `spaceBelow` 6pt, `lineSpacing` 115.
- Paragraph directly after a table: `spaceAbove` 10pt.

**Tables**
- Header row: fill navy `rgb(0.12, 0.23, 0.37)`, text white bold.
- All borders 0.75pt `rgb(0.80, 0.83, 0.88)`.
- Cell padding: 4pt top and bottom (3pt for tables over 8 rows), 6pt left and right.
- Cell text 10pt, no paragraph spacing.
- Total row: bold, fill `rgb(0.89, 0.92, 0.95)`.
- Total width 468pt; give the text column the room, keep date and number columns narrow.
- Over-budget or negative-status values: red `rgb(0.70, 0.15, 0.12)`. Use color for nothing else.

**Check:** export to PDF, render, and look at it. The export is paginated, so ignore page breaks.

## 2. Keeping Drive organized

Applies to Docs, Sheets, Slides, uploads and local files saved into My Drive.

**Before creating a file**
1. Search for an existing file with the same purpose. Update it instead of making a second copy.
2. Pick the destination folder first. Never leave a new file at the top level of My Drive.
3. Follow the naming pattern of the neighboring files in that folder.
4. If no folder fits, or two fit equally, ask.

The Drive connector creates files with `parentId`; set it at creation, because it may not be able to move files later.

**While working in a folder**
- Note loose, duplicate or "Untitled" files you come across and list them at the end. 
- Do not move, rename, trash or merge existing files without a yes. Give current path and proposed path.
- Moving a synced folder can break scripts and CLAUDE.md files that name its path. Check for references before proposing it.
- Project folders with their own CLAUDE.md follow that file's rules first.

## Folder map

The map is private and lives in Drive, not in this skill: `My Drive/.claude/drive-folder-map.md`. Read it before choosing a destination, through the local folder or the Drive connector. If you can't read it, ask where the file should go. Keep folder names and personal details out of this skill, which is in a public repo.
