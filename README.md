# Custom Scorer in Agentforce

An interactive, single-file walkthrough of how **Agentforce session tracing** and **custom scorers** fit together in Data Cloud — thirteen objects, one real conversation, click-through detail on every table.

**[→ Open the explorer](./session-trace-explorer.html)** (download/clone and open in a browser — no build step, no dependencies)

## What this is

`session-trace-explorer.html` is a self-contained interactive doc built around a single real Agentforce session (a portfolio agent on embedded messaging, 4 turns, 21 reasoning steps, 3 scorer results). It exists to make one thing concrete: **trace data and scorer data are two separate layers that get written at different times, by different systems, and joined back together through foreign keys** — not something you can casually infer from the Testing Center UI alone.

It covers:

- **The thirteen DLM objects**, split into two layers:
  - *Trace layer* (written by the runtime as the agent runs): `AiAgentSession`, `AiAgentSessionParticipant`, `AiAgentInteraction`, `AiAgentInteractionStep`, `AiAgentInteractionMessage`, `AiAgentMoment`, `AiAgentMomentInteraction`, `AiAgentAction`, `AiAgentTopic`
  - *Scorer layer* (written later by evaluation): `AiAgentTagDefinition`, `AiAgentTagDefinitionAssociation`, `AiAgentTagAssociation`, `AiAgentTag`
- **One real session, end to end** — the conversation, the per-turn step skeleton (state update → guardrail classifier → `agent_router` → topic LLM step → adherence/groundedness checks), and the single turn where an action actually fired.
- **Why a "moment" sits sideways** — it's an intent spanning turns through a junction table, not a level you can reach by walking down from the session.
- **How a score points back to a session** — three scorers wrote three `AiAgentTagAssociation` rows against the same session, and the *populated foreign key* (`SessionId` vs. `MomentId`) is what tells you the scorer's actual scope, not its config.
- **Query recipes** — ready-to-run `POST /services/data/v67.0/ssot/query-sql` SQL for reading the conversation, walking the reasoning steps, resolving which agent owns a session, and joining every score back to its scorer definition.

## Background: custom scorers and scorer actions

This explorer is a companion to two concepts from the Agentforce Testing API:

- **[Custom Scorers](https://developer.salesforce.com/docs/ai/agentforce/guide/testing-api-custom-scorers.html)** — an `AiAgentScorerDefinition` metadata component that evaluates agent behavior against business-specific criteria and produces a pass/fail/not-applicable outcome. Scorers are LLM-driven (engine type `PromptTemplate`, referencing a prompt template by API name — not Apex), scoped to evaluate a `Session`, `Interaction`, or `Moment`, and deployed via Salesforce CLI with a `package.xml` manifest.
- **[Scorer Actions](https://developer.salesforce.com/docs/ai/agentforce/guide/testing-api-scorer-actions.html)** — the invocable operations that actually run scorers against agent traffic: `triggerAgentBulkScoring` (asynchronously scores up to 500 sessions/intents across up to 10 scorers, available via REST, Flow, and Apex) and `ingestManualAgentScores` (records human-reviewer scores for `Manual` engine-type scorers, REST only). A scorer must have an `AiAgentScorerDefinition` with status `Available` and an active agent association before either action can run it.

Every `AiAgentTagAssociation` row you see in the explorer is the output of exactly this pipeline: a defined scorer, invoked by a scorer action, writing its verdict back onto a trace row.

## How to view it

There's no build step — it's one HTML file with inline CSS/JS and Google Fonts as the only external reference.

- **Locally:** clone the repo and open `session-trace-explorer.html` in any browser.
- **Hosted:** enable GitHub Pages on this repo (Settings → Pages → Deploy from branch `main` / root) and it'll serve directly at `https://salesforcediariesbysanket.github.io/custom-scorer-in-agentforce/session-trace-explorer.html`.

## Source

Built from a real Agentforce session (`Personal_Portfolio_Agent`, embedded messaging channel) queried directly out of Data Cloud via `ssot__query-sql`. Session and identifiers in the explorer are from that one trace, used purely to illustrate the data model.
