# AFTERCLASS Phase 1 — Database foundation

## Included
- University-independent curriculum: universities → programs → semesters → subjects → units.
- Academic resources with provenance, review status, references and Markdown body.
- Question bank with marks, difficulty and explanations.
- Book catalogue with licence and rights-verification fields.
- Per-user bookmarks and learning progress.
- AI-generation job queue with mandatory review states.
- Row-level security policies and student/editor/admin roles.

## Apply
1. Create a Supabase project.
2. Open SQL Editor.
3. Review and run `supabase/migrations/0001_afterclass_core.sql`.
4. Add `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` to frontend environment variables.
5. Never place the Supabase service-role key or OpenAI API key in browser code.

## Important
This is the database foundation, not a fully wired production backend. The frontend still needs integration with these tables. Test policies in a non-production project. Assign editor/admin roles only through a trusted administrative process. Do not expose private student data or unpublished AI drafts.
