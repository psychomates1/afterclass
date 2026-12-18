# AFTERCLASS — Psychology Learning Platform

A responsive React + TypeScript + Vite application with local learning tools and an optional Netlify AI content-generation function.

## Run locally

```bash
npm install
npm run dev
```

## Build

```bash
npm run build
```

## AI generation

The UI calls `/.netlify/functions/generate-content`. Deploy on Netlify and set `OPENAI_API_KEY` in Site configuration → Environment variables. Optionally set `OPENAI_MODEL` (default `gpt-4.1-mini`). Never place the API key in frontend code or commit it to Git. For local function testing, install Netlify CLI and run `netlify dev`.

AI output is a draft. An academic editor must verify claims, syllabus alignment and every reference before publishing.

## Current capabilities

- Responsive dashboard and section navigation.
- Eight-semester MATS Applied Psychology curriculum seed (2026–27) based on the supplied syllabus list.
- Sample unit notes with learning outcomes, explanations, summaries, questions and references.
- Local AI-assisted generation workflow for notes, papers, flashcards, case studies, glossaries and guides when the Netlify function is configured.
- Hypothetical teaching case studies with frameworks, analysis questions and model answer guides.
- Searchable psychology glossary.
- Open-access/public-domain book catalogue with source-hosted reading and download links.
- Exam-paper generation workflow.
- Local bookmarks and generated-draft storage via browser localStorage.

## Important implementation limits

This release is a functional frontend foundation, not a finished multi-user production service. It does not yet include Supabase authentication, cloud progress sync, admin publishing workflow, community moderation, a server-side book catalogue, or a validated exam prediction model. AI generation requires a configured API key and Netlify Functions. Open-access book links are directed to lawful source hosts; copyrighted commercial books are not downloaded or rehosted.

## Phase 1 database foundation
See `docs/PHASE-1-DATABASE.md` and `supabase/migrations/0001_afterclass_core.sql`. The migration creates the core university-independent content model and row-level security policies. Apply and test it in a Supabase project before cloud features can work.
