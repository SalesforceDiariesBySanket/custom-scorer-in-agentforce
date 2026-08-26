# Custom Scorer in Agentforce

A working Salesforce DX implementation of **custom scorers** for an Agentforce agent — the metadata, prompt-based judges, and Apex/Flow tooling needed to evaluate real agent sessions against business-specific criteria, end to end.

Everything here deploys as one SFDX source tree (`force-app/`) onto an org that has the `Lead_Insights_Agent` agent (included) and Agentforce Testing enabled.

## What's in it

**The agent under test** — `Lead_Insights_Agent` (`aiAuthoringBundles/`): an Agentforce service agent that looks up a Lead by name/revenue/status and renders a rich summary card back into Enhanced Web Chat via a custom Lightning type, backed by an Apex action (`LeadSummaryAction`) and two LWCs (`leadFilterForm`, `leadSummaryCard`).

**Three custom scorers** (`aiAgentScorerDefinitions/`) — each an `AiAgentScorerDefinition` bound to `Lead_Insights_Agent`, engine type `PromptTemplate`, scope `Session`:

| Scorer | Output | What it judges |
|---|---|---|
| `Field_Completeness` | Number 0–10 (pass ≥ 7) | How completely the returned lead summary card was populated |
| `Friction_Eval_Lead_Insight_Agent` | `Smooth` / `Minor_Friction` / `Major_Friction` | How much difficulty the user had filling in the lead filter form |
| `Lead_Insight_Multi_Dimensions_Eval` | Structured text | Filter usability, result relevance, hallucination risk, and out-of-scope signal, in one pass |

**Their judges** (`genAiPromptTemplates/`) — one `GenAiPromptTemplate` per scorer (type `agentforce_session_tracing__scorerMeasurement`), each taking the full session trace as input (`agentforce_session_tracing__stdmDetailViewType`) and returning a rubric-scored verdict. These are the `engineRef` each scorer definition points at.

**Retroactive scoring** (`classes/AgentScorerRunner.cls`, `flows/Run_Agent_Scorers.flow-meta.xml`) — a scorer only evaluates traffic that arrives *after* it goes active, so sessions that ran earlier never get scored on their own. `AgentScorerRunner` wraps the standard `triggerAgentBulkScoring` invocable action to close that gap: it validates input (same-agent scorers, ≤10 scorers, ≤500 IDs, 1–180 day lookback), chunks large ID lists, and exposes Apex, Queueable (async), and `@InvocableMethod` (Flow) entry points. `Run_Agent_Scorers` is the autolaunched Flow wrapper — call it with session IDs and it defaults to running all three scorers above if none are specified. `AgentScorerRunnerTest` covers the validation/chunking logic against a stub executor.

## Background: the two platform pieces this implements

- **[Custom Scorers](https://developer.salesforce.com/docs/ai/agentforce/guide/testing-api-custom-scorers.html)** — the `AiAgentScorerDefinition` metadata type: LLM-driven evaluation (engine type `PromptTemplate`, referencing a prompt template by API name), scoped to `Session`, `Interaction`, or `Moment`, producing an output value that maps to a pass/fail/not-applicable outcome via configurable rules. The three definitions under `aiAgentScorerDefinitions/` in this repo are a direct, deployable example.
- **[Scorer Actions](https://developer.salesforce.com/docs/ai/agentforce/guide/testing-api-scorer-actions.html)** — the invocable operations that run scorers: `triggerAgentBulkScoring` (async, up to 500 sessions/intents × 10 scorers, via REST/Flow/Apex) and `ingestManualAgentScores` (human-reviewer scores, REST only, for `Manual` engine-type scorers). `AgentScorerRunner.cls` is a hardened Apex wrapper around the first one.

## Deploy

```bash
sf org login web -a myOrg
sf project deploy start -o myOrg
```

Requirements on the target org: Agentforce + Testing Center enabled, and Data Cloud session tracing turned on for `Lead_Insights_Agent` (scores land in `ssot__AiAgentTagAssociation__dlm`). Prompt templates deploy as `Published`; scorer definitions deploy `Available` and already agent-associated, so once deployed they start scoring new sessions immediately.

## Run the tests

```bash
sf apex run test --class-names AgentScorerRunnerTest -o myOrg -r human
```

## Run retroactive scoring

Once deployed, backfill scores for sessions that ran before the scorers existed by invoking the Flow (`Run Agent Scorers`) or calling Apex directly:

```apex
AgentScorerRunner.runForSessions(
    new List<String>{ '01a02c2e-fa27-75b3-8f59-616c97d510a1' },
    new List<String>{ 'Field_Completeness', 'Friction_Eval_Lead_Insight_Agent', 'Lead_Insight_Multi_Dimensions_Eval' }
);
```
