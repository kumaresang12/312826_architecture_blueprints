# Enterprise Memory — Architecture Analysis

## Table of Contents

- [Introduction & Executive Summary](#introduction--executive-summary)
  - [Purpose of this analysis](#purpose-of-this-analysis)
  - [What EM is today](#what-em-is-today)
  - [What an Enterprise Memory system should be](#what-an-enterprise-memory-system-should-be)
  - [The yardstick: from similarity search to context graphs](#the-yardstick-from-similarity-search-to-context-graphs)
  - [What this implies: four things must be revamped](#what-this-implies-four-things-must-be-revamped)
  - [Summary](#summary)
- [Functional Architecture](#functional-architecture)
  - [EM's place in Reinvention.AI](#ems-place-in-reinventionai)
  - [The intended functional architecture ("as designed")](#the-intended-functional-architecture-as-designed)
  - [Grounding against the codebase ("as built")](#grounding-against-the-codebase-as-built)
  - [The target functional architecture (proposal)](#the-target-functional-architecture-proposal)
- [Technical Architecture](#technical-architecture)
  - [Current technical architecture (as built)](#current-technical-architecture-as-built)
  - [Target technical architecture (integration-centric Knowledge Layer)](#target-technical-architecture-integration-centric-knowledge-layer)
  - [A tactical path: stand on an existing knowledge engine](#a-tactical-path-stand-on-an-existing-knowledge-engine)
- [Application Architecture](#application-architecture)
  - [Current application architecture (as built)](#current-application-architecture-as-built)
  - [Target application architecture (a layered facade)](#target-application-architecture-a-layered-facade)
  - [Security and multitenancy (a platform concern EM must enforce)](#security-and-multitenancy-a-platform-concern-em-must-enforce)
- [Evals](#evals)
- [Agentic SDLC](#agentic-sdlc)

# Introduction & Executive Summary

## Purpose of this analysis

This document analyzes the **Enterprise Memory (EM)** module of the Reinvention.AI (RIAI) platform: what it is today, where it is solid, where it is fragile, and what it would take to become the system the platform actually needs. Throughout, UMP's requirements are used as the **yardstick** — not as the subject — to ground the assessment of EM's capabilities in concrete, near-term demand.

This first section sets the framing. The technical and architectural details referenced here are deliberately left shallow; each is developed in its own section later in the analysis.

## What EM is today

In its current form, **EM is a PostgreSQL + Milvus ETL/RAG service** — an ingestion-and-retrieval pipeline exposed as an API. It parses documents, chunks and embeds them, stores the vectors, and answers queries by similarity search with optional reranking.

That is a useful capability, and it is built competently. But it is important to be precise about the category: **EM is a retrieval service, not a memory platform.** The distinction is not cosmetic:

- A **retrieval service** is *stateless*. Each query embeds, searches an index, and returns results. Nothing accumulates, nothing connects, and the system does not get better between calls unless data is re-ingested.
- A **memory platform** is *stateful*. It accumulates knowledge, links new information to what it already holds, enriches and corrects itself over time, tracks where knowledge came from, and improves with every interaction.

EM today implements the first. The platform needs the second.

## What an Enterprise Memory system should be

An Enterprise Memory worthy of the name is the platform's **single, authoritative entry point for knowledge** — the place every module and agent goes to remember and to recall, regardless of how that knowledge is physically stored. It should improve and enrich what it knows on **every interaction**, and it should be **pleasant for agents to work with**: a clean, uniform interface rather than a set of storage backends to wire together.

Concretely, a system in this category provides capabilities such as:

- **Context Curation** — engineering the *right* context for each request, not just returning the most similar text.
- **Personalization** — tailoring what is recalled to the user, group, or agent, accumulated over time.
- **Ontology Mapping** — grounding knowledge in a formal model of entities, relationships, and meaning, so recall is structured rather than purely lexical.
- **Memory Management** — a genuine lifecycle: store, recall, enrich, and forget, with knowledge that evolves.
- **Session Management** — fast working memory for an interaction that consolidates into durable, long-term memory.
- **Agentic Isolation** — strong per-user, per-group, and per-tenant boundaries, enforced at the data and trace level.
- **Tool & Integration Management** — ingesting from many sources and serving many runtimes through one consistent surface.
- **Custom Data Model** — first-class, typed domain objects rather than anonymous chunks of text.

None of these exist in EM today. They are not enhancements to a RAG service; they are the substance of a memory platform, and EM has the first slice (chunk-and-embed retrieval) and none of the rest.

## The yardstick: from similarity search to context graphs

The platform's trajectory makes the gap sharper. The target is not better document search — it is a **graph-based** representation of enterprise knowledge:

- A **vector index** (where EM lives today) answers *"what text is similar to my query?"*
- A **knowledge graph** answers *"what is true, and how do things relate?"* — entities and typed relationships.
- A **context graph** — a higher-order abstraction over a knowledge graph — additionally captures *"what happened, why it happened, and how processes tend to unfold,"* storing entities **plus** events, actions, decision traces, and lineage, under deeper integration and governance.

Measured against this yardstick, EM sits at the lowest level. Closing the distance is not a matter of tuning retrieval; it requires building the layers above it.

## What this implies: four things must be revamped

Reaching that target is not an incremental upgrade to the existing service. Four dimensions need to be substantially revamped.

### 1. Technical architecture

Many of the underlying components a memory platform depends on simply **do not exist** in EM today — most visibly, anything beyond a relational store and a vector store. A memory platform needs graph storage, an ontology/knowledge layer, mechanisms for temporal and lineage tracking, and the connective tissue that lets these work as one system. These have to be designed and added, not retrofitted onto a vector-search pipeline.

### 2. Application architecture

**A RAG service exposed as an API will only take you so far.** The application layer — context curation, personalization, memory lifecycle, session handling, agentic isolation, and a clean agent-facing surface — is where a memory platform earns its keep. This layer is essentially absent today and has to be built as a deliberate architecture, not accreted as endpoints.

The defining design goal is **storage abstraction**. Agents and modules should *not* know — and should never need to choose — whether a given piece of knowledge lives in a vector database, a graph database, or a relational store. They ask EM to remember and to recall; EM decides where and how. In the same way that a managed application platform lets the apps built on it delegate all persistence to a built-in datastore without ever selecting or operating a database themselves, **every module and app running on RIAI should be able to delegate its persistence concerns entirely to EM.** That is the bar.

### 3. Testing

Today there is little assurance that what EM ingests is actually **useful** — only that it was technically chunked, embedded, and stored. A memory platform needs testing that validates *usefulness and correctness of knowledge*, not just pipeline mechanics: that ontologies are respected, that knowledge graphs and context graphs are well-formed and queryable, and that the storage abstraction holds across vector, graph, and relational backends so that callers genuinely never have to care which one served them.

### 4. Agentic SDLC and architecture governance

The three revamps above describe *where* EM needs to go. This fourth one is about *how* it will get there sustainably.

A review of the current codebase (detailed in a later section) shows reasonable architectural **intent** — a layered structure and sensible use of design patterns — but that intent is not consistently enforced, with significant business logic concentrated at the API layer rather than delegated cleanly through the layers beneath it. Just as telling is what is **absent**: there is no codified statement of architecture principles for the repository — no `CLAUDE.md`, no `AGENTS.md`, no architecture-principles document — to guide how the system should evolve.

This matters disproportionately now because of *how* software is increasingly built. In the agentic era, a large and growing share of changes are authored or drafted by AI agents. An agent's output is only as principled as the guidance it is given: with no codified architecture, an agent takes its cues from the surrounding code — and the surrounding code teaches it to add another branch to the 850-line handler. Anti-patterns are not just tolerated; they are **amplified** on every iteration. At the same time, human reviewers lose their leverage: without an explicit standard to review *against*, review degrades into line-by-line opinion rather than conformance to known principles.

A platform meant to be the backbone of RIAI therefore needs a **robust, architecture-guided SDLC** as a first-class deliverable, not an afterthought. Concretely:

- A **robust `CLAUDE.md` / `AGENTS.md`** at the repository root that states the architecture principles explicitly — layering and dependency rules (e.g., routes stay thin and delegate to services; storage details never leak past the adapter boundary), module size and responsibility expectations, the storage-abstraction contract, testing and definition-of-done expectations, and the conventions any contributor — human or agent — must follow.
- **Guardrails that make the principles enforceable** rather than aspirational: linting, architectural fitness checks, and CI gates that fail when boundaries are crossed.
- The dual purpose this serves: **agents know the principles to follow**, so each iteration reinforces the intended architecture instead of eroding it; and **humans can review against a shared standard**, so review scales and stays meaningful as more of the code is agent-generated.

Without this, every other revamp in this section is built on sand: the technical and application architectures will be re-eroded as fast as they are improved. With it, the architecture becomes self-reinforcing — the codebase teaches every future contributor, human or agent, how it is meant to be built.

## Summary

EM today is a competent **PostgreSQL + Milvus ETL/RAG service** — a stateless retrieval pipeline. The platform needs a **stateful Enterprise Memory**: a single entry point that curates context, personalizes, grounds knowledge in ontologies and graphs, manages a real memory lifecycle, isolates tenants, and abstracts storage so completely that the modules and agents built on RIAI can delegate persistence to it entirely. Getting there requires revamping the **technical architecture** (the missing components), the **application architecture** (beyond a RAG-over-API), **testing** (usefulness over mechanics), and the **agentic SDLC** (codified architecture principles that humans review against and agents build by). The sections that follow examine EM's current state in detail and develop each of these directions.

---

# Functional Architecture

This part examines EM's functional architecture from four angles: **where EM sits** within the wider Reinvention.AI (RIAI) platform; **what EM is designed to do** (the functional architecture as described in the platform materials); how that design **grounds against the reality of the codebase**; and finally **what the functional architecture should become**, building on the directions set in the Introduction.

## EM's place in Reinvention.AI

Reinvention.AI is organized as five modules around a central authoring surface:

![EM's place within the Reinvention.AI landscape](../../input/pics_and_slides/005_RIAI_landscape.png)

| # | Module | Role |
|---|---|---|
| 1 | **Construct** | The primary authoring/working surface where users and agents do the work (conversations, projects, canvases). |
| 2 | **Integration Hub (IH)** | Connects the platform to the external IT landscape and assembles context for agents (the "Context Builder"). |
| 3 | **Enterprise Memory (EM)** | The tenant-scoped memory layer — the subject of this analysis. |
| 4 | **Control Tower** | Cross-cutting governance, observability, and operational control. |
| 5 | **Marketplace** | Distribution of reusable assets and capabilities. |

EM's intended role is a **tenant-scoped memory layer that turns Construct conversations, internal systems, and project artifacts into institutional intelligence that survives sessions.** Its value proposition is "context that survives sessions": without it, every conversation starts cold; with it, the Integration Hub's Context Builder can hydrate an agent with the user's prior work, tenant policies, and project state on every request.

This positioning is worth pausing on, because it surfaces a recurring theme. In the higher-level RIAI architecture materials, EM is **not consistently represented as a first-class module** — it frequently appears only as a downstream dependency of the Integration Hub's Context Builder. Yet the platform's own description of EM ("institutional intelligence," the memory that makes agents persistent) is precisely the role this analysis argues must become a first-class, storage-abstracting backbone. There is a gap between how strategically EM is *described* and how peripherally it is *positioned* — and resolving it (e.g., whether EM is fronted by IH or is a peer that the whole platform delegates persistence to) is an architectural decision that shapes everything downstream.

## The intended functional architecture ("as designed")

Two authoritative sources now define what EM is *intended* to do, and they sit at different altitudes. **Product Management's _Key Context Usage Requirements_** (EM-01 – EM-18) state *what* EM must do; the **engineering architecture materials** sketch *how* an early design would deliver a slice of it. We lead with the requirements — they are the authoritative baseline and the reference frame for the rest of this analysis — and then show the engineering design view beneath, because the gap between the two is itself a finding.

### The authoritative requirements baseline (EM-01 – EM-18)

Product groups eighteen requirements under five themes. These `EM-NN` identifiers are the **canonical traceability IDs** used from here on (they supersede the ad-hoc IDs used in earlier drafts of this section).

| Theme | ID | Requirement | In one line |
|---|---|---|---|
| **Architecture** | EM-01 | Flexible Source Integration | Internal vectorised collections **and** external vector stores via MCP tools, both first-class, blended in one query |
| | EM-02 | Two-Tier Memory (STM / LTM) | Ephemeral session memory **and** persistent versioned long-term memory; writes routed, reads draw from both in precedence |
| | EM-03 | Hierarchical Context Scoping | Retrieval bounded to the active level — session → step → workstream → journey → project → tenant (additive) |
| | EM-04 | Composite Context | Context spans sourced knowledge **plus** chat history **plus** in-session generated content ("the doc we just generated") |
| | EM-05 | Knowledge Graph for Traversal | Persistent KG of typed enterprise entities under tenant ontologies, **plus a session-scoped context graph**; graph traversal as an alternative/complement to vector search |
| **Data characteristics** | EM-06 | Multimodal Retrieval & Rendering | Ingest/parse/retrieve text, tables, images, diagrams, audio, code, BPMN — and render each modality appropriately |
| | EM-07 | Multilingual Data & Prompt Support | Language-appropriate embedding, cross-lingual retrieval, answer in the prompt's language |
| **Data sovereignty & governance** | EM-08 | Source-Level RBAC End to End | Source RBAC honoured at retrieval; a user who can't see a doc at source never receives it, even via a chunk |
| | EM-09 | Consent, Data Residency & Privacy | Consent-gated ingestion; region-isolated stores (no cross-region); right-to-erasure propagated across vector/index/cache/LTM |
| | EM-10 | Content Safety Filtering on Retrieval | Tenant safety policies gate retrieved content before the LLM, after RBAC and dedup; suppressions logged |
| **Retrieval mechanics** | EM-11 | Source Prioritisation & Ranking | Configurable ranking (trust, quality, recency, similarity) into a token-budgeted, deterministically-pruned window |
| | EM-12 | Sub-Question Retrieval & Parallel Access | Handle a decomposed sub-question as a discrete, self-contained, rankable retrieval |
| | EM-13 | Graceful Degradation | If an external source is unreachable, serve from what's available and report what was/wasn't consulted |
| **Accountability & observability** | EM-14 | Full Source Traceability | Every response traceable to chunk → document → section, with confidence and navigation to source |
| | EM-15 | Immutable Response History | Capture the exact chunks/versions used at generation time; later doc updates don't alter past responses |
| | EM-16 | Knowledge Quality Feedback Loop | User quality flags tag the grounding objects for admin review; the mechanism by which EM improves over time |
| | EM-17 | Audit Trail for Source Access | Immutable record of who queried, what was consulted/returned/suppressed — for compliance and investigation |
| | EM-18 | Operational Observability | Ingestion/retrieval/store/cost health metrics in real time; anomalous-access detection in the security view |

A single observation dominates: **Product's requirements already mandate the things this analysis has been arguing for.** EM-05 requires a *persistent knowledge graph plus a session-scoped context graph* — the context-graph thesis is now a hard requirement, not a recommendation. EM-02 requires *two-tier (short-term / long-term) memory* — a genuine stateful memory lifecycle. And an entire theme — *data sovereignty & governance* (EM-08/09/10) — introduces consent, data residency, right-to-erasure, end-to-end source RBAC, and content-safety filtering that the engineering design barely touches.

### The engineering design view

For contrast, the platform's engineering materials describe an initial design as a **left-to-right memory pipeline** — Sources → Ingestion → Processing → Memory Services → Consumers — over shared Infrastructure, with cross-cutting "enterprise posture" guarantees:

| Lane | Designed functions |
|---|---|
| **A · Sources & Connectors** | Construct-chat / internal-API / project-context ingestion; external connectors (SharePoint, Drive, Jira) |
| **B · Ingestion** | Connector service (pull·push·sync); normalization (parse·dedupe·clean); identity & ACL; PII & policy (pre-store) |
| **C · Processing** | Enrichment (entities·summaries·tags); embedding (chunk·vectorize); model-version tagging; DLQ & retry |
| **D · Memory Services** | Memory store (versioned objects); retrieval API (search·rank·recall); prompt library; vector cache; PII & policy (query); governance & audit |
| **E · Consumers** | Canvas/chat context; IH Context Builder; Tools Pod |
| **F · Enterprise Posture** | Tenant + residency; auditability; deletion + compliance; reproducibility |

This design is an **impeccably specified RAG-with-governance pipeline** — but, measured against *both* §3 and Product's EM-01–EM-18, it is *still a retrieval pipeline*. Its "Memory Store" holds versioned chunks; its "Enrichment" stops at tags; and it has **no knowledge graph (EM-05), no two-tier memory (EM-02), no hierarchical or composite context (EM-03/04), and none of the sovereignty theme (EM-08/09/10)**. The design is the best version of layers 0–1; it does not reach the context-graph layers — and now Product's own requirements, not just this analysis, say so.

## Grounding against the codebase ("as built")

The sharpest test is not against the engineering slides but against **Product's eighteen requirements**: how much of each does today's codebase actually deliver? The matrix scores each as **Real** (fully delivered), **Partial** (a building block exists but narrower than required), or **Aspirational** (not found in code).

| ID | Requirement | Status | What exists in the codebase |
|---|---|---|---|
| EM-01 | Flexible Source Integration | ◐ Partial | Internal vectorised ingestion is solid; **no MCP / external-vector-store federation** |
| EM-02 | Two-Tier Memory (STM/LTM) | ◐ Partial | A versioned, LTM-like store exists (`document_version_service`, `is_latest`); **no short-term/session tier**, and it models documents/chunks, not memory objects |
| EM-03 | Hierarchical Context Scoping | ◐ Partial | Tenant + `classification_context` + project scoping exist; the **session/step/workstream/journey levels are absent** |
| EM-04 | Composite Context | ○ Aspirational | No assembly of chat history + in-session generated content; ingestion is document-centric |
| EM-05 | Knowledge Graph + context graph | ○ Aspirational | **No graph of any kind** — the headline gap; ARC offers entity-aware retrieval over *pre-curated* data, not a KG |
| EM-06 | Multimodal Retrieval & Rendering | ◐ Partial | Rich parsers (PDF/XLSX/PPTX/HTML/BPMN/OCR/vision) extract multimodal input; **modality-appropriate rendering back** to the user is not evidenced |
| EM-07 | Multilingual Support | ◐ Partial | `language` is part of per-tenant table naming; **cross-lingual retrieval / language-appropriate embedding / query translation** not evidenced |
| EM-08 | Source-Level RBAC End to End | ○ Aspirational | No ACL-filtered retrieval (`access_control`/`permission` = 0); source RBAC not honoured at query time |
| EM-09 | Consent, Residency & Right-to-Erasure | ○ Aspirational | No consent gating; residency is only AWS-region config; `purge_*` exists but cross-store erasure propagation is unverified |
| EM-10 | Content Safety Filtering | ○ Aspirational | No content-safety gate on retrieval |
| EM-11 | Source Prioritisation & Ranking | ◐ Partial | LLM rerank + `retrieval_multiplication_factor` exist; **multi-source trust ranking + deterministic token-budget pruning** not evidenced |
| EM-12 | Sub-Question / Parallel Retrieval | ◐ Partial | The retrieval endpoint is stateless and returns self-contained, rankable chunks (a building block); **no explicit sub-question decomposition support** |
| EM-13 | Graceful Degradation | ○ Aspirational | Single internal source today; no multi-source fallback or availability reporting |
| EM-14 | Full Source Traceability | ◐ Partial | Chunk results carry `source_id`/document refs; **page/section, confidence, navigation, and chat/generated origin** not fully present |
| EM-15 | Immutable Response History | ○ Aspirational | Redis caches results, but there is no immutable capture of the exact chunks/versions used at generation time |
| EM-16 | Knowledge Quality Feedback Loop | ○ Aspirational | No flag/feedback mechanism; no "improve" path |
| EM-17 | Audit Trail for Source Access | ○ Aspirational | No structured audit events (0 references) |
| EM-18 | Operational Observability | ◐ Partial | Cache-metrics endpoints exist; **ingestion throughput/backlog, retrieval latency/relevance, store utilisation, embedding cost, anomaly detection** are not |

**Verdict — measured against Product's own requirements, not one of the eighteen is fully delivered today.** Nine are **Partial** — and tellingly, they are all facets of the **vector-RAG core** EM already does well (ingestion, multimodal extraction, ranking/rerank, stateless retrieval, basic scoping, cache metrics). The other nine are **Aspirational** — and they cluster precisely where the platform's value lives: the **knowledge/context graph** (EM-05), **composite/hierarchical context** (EM-04, and the upper levels of EM-03), the **entire data-sovereignty theme** (EM-08/09/10), and the **accountability layer** (EM-15/16/17). EM today is a competent retrieval core sitting beneath a requirements set whose hardest and most distinctive half does not yet exist in code.

## The target functional architecture (proposal)

The designed architecture is the right *shape* for a governed RAG service and the wrong *altitude* for an Enterprise Memory. Re-anchoring on the Introduction — the memory-platform capabilities, the vector → knowledge-graph → context-graph yardstick, and the storage-abstraction goal — the target functional architecture reorganizes EM around **memory and knowledge**, not around a retrieval pipeline. It is best expressed as functional **domains** rather than a single left-to-right lane, because several of them are cross-cutting and bidirectional (agents both read from and write to memory).

Every one of Product's eighteen requirements lands in one of these ten domains (the requirement IDs each domain carries are noted inline).

**1. Unified Ingestion & Connectors** — *EM-01, EM-06, EM-07.* Both **batch** (documents, artifacts — EM's current strength) *and* **stream** (the conversation/event feed the context graph needs); internal vectorised collections **and** external stores federated via **MCP**, both first-class (EM-01); multimodal ingestion/parsing/rendering (EM-06) and multilingual, cross-lingual handling (EM-07). *Reuses:* the parser/chunker/dedup/embedding core largely as-is.

**2. Knowledge Construction** — *EM-05.* The decisive net-new domain: entity & relationship **extraction into a persistent knowledge graph** under tenant-governed ontologies, a **session-scoped context graph**, and capture of **events, decisions, and lineage** to raise the KG to a **context graph**. This is Product's EM-05 — promoting "enrichment" from tagging to knowledge-building.

**3. Multi-Store Persistence Abstraction.** A single contract over **vector + graph + relational** stores so callers never choose or even know the backend — the substrate EM-05 (graph + vector) and EM-02 (tiered memory) ride on, and the embodiment of the Introduction's storage-abstraction goal.

**4. Memory Lifecycle** — *EM-02, EM-16.* Genuine **two-tier short-term / long-term memory** (EM-02) over first-class memory objects, with store / recall / **improve** / forget; the knowledge-quality feedback loop (EM-16) drives improvement. Replaces "stateless retrieval" with "stateful memory."

**5. Context Curation & Personalization** — *EM-03, EM-04.* **Hierarchical context scoping** (session → step → workstream → journey → project → tenant; EM-03) and **composite context** assembly across knowledge, chat history, and in-session generated content (EM-04), plus personalization over time — assembling the *right* context, not just the most similar chunks.

**6. Retrieval & Reasoning Plane** — *EM-11, EM-12, EM-13.* Recall **auto-routed** across vector, graph, and hybrid strategies, with **source prioritisation and token-budget ranking** (EM-11), **sub-question / parallel retrieval** returning self-contained rankable results (EM-12), and **graceful degradation** when sources are unavailable (EM-13).

**7. Agent Interface / SDK.** A single, clean, well-documented REST + SDK entry point (today there is none) through which modules and agents `remember` and `recall` without touching storage details — the surface a memory platform lives or dies by.

**8. Evaluation & Knowledge Quality** — *EM-16.* Continuous evaluation that what EM holds is *useful and correct* — well-formed graphs, respected ontologies, intact storage abstraction — with the knowledge-quality feedback loop as a standing capability, not a one-off QA pass.

**9. Observability & Accountability** — *EM-14, EM-15, EM-17, EM-18.* **Full source traceability** on every response (collection → document → section, with confidence; EM-14), **immutable response history** capturing the exact chunks/versions used (EM-15), an **immutable audit trail** of every retrieval and suppression (EM-17), and **operational observability** of throughput, latency, utilisation, cost, and anomalous access (EM-18).

**10. Data Sovereignty & Governance** *(net-new, first-class)* — *EM-08, EM-09, EM-10.* The theme the engineering design barely touched and Product now mandates: **source-level RBAC preserved end to end** so a user never receives content they cannot access at source (EM-08); **consent, data residency, and right-to-erasure** with region-isolated stores and cross-store erasure propagation (EM-09); **content-safety filtering** on retrieval (EM-10); and strong tenant/residency isolation that no longer rests on naming conventions.

Cross-cutting all ten, per the Introduction's fourth revamp, is an **architecture-guided SDLC**: the principles (layering, the storage-abstraction contract, isolation rules) codified so that humans review against them and agents build by them.

The mapping makes the path concrete and traceable to Product's requirements. Domains **1, 6** *re-frame and extend* what EM does **Partially** today (ingestion, ranking, stateless retrieval — EM-01/06/07/11/12). Domains **2, 4, 5, 9, 10** are the **Aspirational** half made real — knowledge construction (EM-05), two-tier memory (EM-02), hierarchical and composite context (EM-03/04), accountability (EM-14/15/17/18), and data sovereignty (EM-08/09/10). Domains **3, 7, 8** are the connective architecture (storage abstraction, agent surface, evaluation) that lets the rest hold together. That set — not better document search — is what separates a retrieval service from the Enterprise Memory Product requires. The remainder of this analysis develops the technical architecture, application architecture, testing, and SDLC needed to build it.

---

# Technical Architecture

Where the Functional Architecture asked *what* EM does, this part asks *how it is built* — the runtime components, stores, and frameworks. It proceeds in three steps: the **current** technical architecture (as built), the **target** technical architecture (an integration-centric Knowledge Layer derived from the proposed functional architecture), and a **tactical path** to get there quickly by standing on an existing open-source knowledge engine.

> The diagrams below are authored as diagram-as-code (Mermaid) so they live in version control alongside the text; the presentation render produces brand-styled versions of the same diagrams.

## Current technical architecture (as built)

EM today is a **single FastAPI service** backed by a conventional polyglot persistence stack. The technology choices are individually sound and modern, but two characteristics define the architecture: it is a **monolith at the API layer** (as noted in the Introduction), and its **storage engines are hardwired into the application** rather than sitting behind a swappable boundary.

**Stack at a glance:** Python 3.11+ · FastAPI · Uvicorn · Pydantic; PostgreSQL + pgvector, Milvus (with etcd + MinIO internals), MinIO object storage, Redis; Kafka (Confluent) for events + FastAPI background tasks for async jobs; LiteLLM proxy to AWS Bedrock / Cohere embeddings, with sentence-transformers, tiktoken, scikit-learn; PyMuPDF / python-pptx / openpyxl / BeautifulSoup / pdf2image / pytesseract for parsing; JWT + Keycloak for auth; Docker / Kubernetes / uv / Nx for platform; pytest / ruff / mypy for quality.

> **⚖️ License risk — three dependencies fall under copyleft / source-available licenses that are red flags under Accenture's OSS policy** (the same policy that excluded FalkorDB for SSPL — see the graph-backend note). These must be reviewed before any production or client delivery:
>
> | Dependency | Role | License | Concern | Clean swap |
> |---|---|---|---|---|
> | **PyMuPDF** (`fitz`) | PDF parsing | **AGPL-3.0** or paid commercial (Artifex) | AGPL network-copyleft can compel source disclosure of the whole service; commercial license is a per-product cost | `pypdf` / `pdfplumber` / `pdfminer.six` (MIT/BSD); or buy the Artifex commercial license |
> | **MinIO** | Object storage | **AGPL-3.0** (since 2021) | Same AGPL network-copyleft exposure | On AWS, use **S3** directly (MinIO is largely a self-host/dev S3 stand-in); any S3-compatible store behind the adapter |
> | **Redis** | Cache / short-term store | **RSALv2 / SSPLv1 / AGPLv3** (tri-licensed since Redis 8, 2025) | **SSPL is the exact license that excluded FalkorDB**; AGPL is also flagged | **Valkey** (BSD, the Linux Foundation fork created for this reason) — drop-in; or AWS ElastiCache / MemoryDB |
>
> All three sit at the **infrastructure layer** and each has a license-clean replacement, so the risk is contained *provided* the integration-centric target architecture (which puts storage and parsing behind adapters) is adopted — the swap is then a configuration change, not a rewrite. Note also that `pdf2image` shells out to **poppler** (GPL); invoking it as a separate binary is generally lower-risk than linking, but it is worth confirming in the same review.

```mermaid
flowchart TB
  subgraph CONS[Consumers]
    C1[Construct Chat]
    C2[IH Context Builder]
    C3[Tools / Agents]
  end

  subgraph SVC[FastAPI service — monolithic app.py]
    AUTH[Auth Shim · Keycloak / JWT]
    EP[Endpoints: /v1/ingestions · /v1/retrieval · /v1/projects · /metrics]
    subgraph ING[Ingestion pipeline]
      ORCH[Ingestion / Batch orchestrators]
      PAR[Parsers: PDF · PPTX · XLSX · HTML · OCR · vision]
      CHK[11 chunker strategies + hybrid dedup]
      EMB[LiteLLM embedding]
    end
    subgraph RET[Retrieval pipeline]
      RS[Retrieval service]
      HS[Milvus semantic + BM25 hybrid]
      RR[LLM rerank]
      ARC[ARC entity-aware retrieval]
      ANS[LLM answer]
    end
  end

  subgraph ASY[Async]
    KAF[Kafka consumer + DLQ]
    BG[FastAPI background tasks]
  end

  subgraph STORE[Stores — hardwired into the app]
    PG[(PostgreSQL + pgvector · per-tenant tables)]
    MV[(Milvus + etcd + MinIO · collection-name isolation)]
    OBJ[(MinIO object store)]
    RED[(Redis cache)]
  end

  subgraph AI[Models]
    LL[LiteLLM proxy] --> BR[AWS Bedrock / Cohere]
  end

  CONS --> AUTH --> EP
  EP --> ING
  EP --> RET
  KAF --> ORCH
  BG --> ORCH
  EMB --> MV
  ORCH --> PG
  PAR --> OBJ
  HS --> MV
  RS --> RED
  EMB --> LL
  RR --> LL
  ANS --> LL
```

The picture matches the as-built findings from the Functional Architecture part: a competent **vector-RAG runtime** (parse → chunk → embed → store → hybrid-search → rerank → answer, with Kafka async ingestion and Redis caching) and **no graph, no ontology, no knowledge-construction tier**. Critically for what follows, **Milvus and PostgreSQL are not abstracted** — adapters exist, but the application is written *to* these engines. Swapping a store, or porting to a different cloud's managed equivalents, is a code change, not a configuration change.

For the concrete deployment view, the detailed **AWS L0 architecture** below shows how this runs in practice: EM on **Amazon EKS** (namespace `enterprise-memory` = the app + purge CronJob only), with shared platform services each in **their own namespace** (LiteLLM, Milvus, MinIO, Redis, Kafka, Keycloak, OPA, KEDA), **Aurora PostgreSQL (RDS)** in dedicated DB subnets, S3-backed Milvus/MinIO, and LiteLLM → **Amazon Bedrock**.

![Enterprise Memory — Detailed AWS Architecture (L0)](../diagrams/EM_AWS_L0_architecture.png)

## Target technical architecture (integration-centric Knowledge Layer)

The target inverts the relationship between the platform and its infrastructure. **Enterprise Memory becomes the core of RIAI's Knowledge Layer** — a set of capability blocks that *are* the product — while **every technical underpinning (databases, data sources, models, frameworks) becomes a swappable integration** behind an adapter boundary, not a load-bearing part of the platform.

This is the decisive architectural principle: **the platform owns capabilities; it integrates infrastructure.** The payoff is portability and longevity — if RIAI moves from one cloud provider to another, or a better graph/vector database arrives, or an LLM gateway changes, those are **integration swaps** that leave the capability core and its callers untouched. It is also exactly what makes the storage-abstraction promise from the Introduction real: agents call `remember`/`recall` and never know whether a fact landed in a vector, graph, or relational store.

```mermaid
flowchart TB
  subgraph SRC[Data and Ingestion Integrations — swappable]
    direction LR
    S1[Construct chat / events]
    S2[Internal APIs]
    S3[Project artifacts / files]
    S4[Connectors: SharePoint · Drive · Jira]
    S5[Data warehouse: Databricks · BigQuery]
  end

  subgraph CORE[Enterprise Memory — Knowledge Layer Core — capability domains]
    direction TB
    K1[Unified Ingestion and Connectors<br/>batch + stream · multimodal · multilingual]
    K2[Knowledge Construction<br/>entities · relations · ontology]
    K3[Context Graph<br/>events · decisions · lineage · process]
    K4[Multi-Store Persistence Abstraction]
    K5[Memory Lifecycle<br/>two-tier STM/LTM · improve · forget]
    K6[Context Curation and Personalization<br/>hierarchical + composite context]
    K7[Retrieval and Reasoning<br/>auto-routed vector / graph / hybrid]
    K8[Evaluation and Knowledge Quality]
    K9[Observability and Accountability<br/>traceability · audit · metrics]
    K10[Data Sovereignty and Governance<br/>RBAC · consent · residency · safety]
  end

  SDK[[Agent Interface / SDK<br/>remember · recall]]

  subgraph CONSUM[Consumers / Agentic Frameworks]
    direction LR
    A1[Construct]
    A2[Integration Hub]
    A3[Agents / Tools]
  end

  subgraph PERSIST[Persistence Integrations — behind adapters, swappable]
    direction LR
    P1[(Vector: Milvus · pgvector · Qdrant)]
    P2[(Graph: Amazon Neptune · Memgraph · Kùzu-dev)]
    P3[(Relational: PostgreSQL)]
    P4[(Object / Cache: MinIO · S3 · Redis)]
  end

  subgraph MODELS[Model Integrations — swappable]
    direction LR
    M1[LiteLLM / enterprise gateway]
    M2[Bedrock · Cohere · OpenAI · Gemini · Ollama]
  end

  SRC --> CORE
  CONSUM -->|remember / recall| SDK
  SDK --> CORE
  CORE --> PERSIST
  CORE --> MODELS
```

The capability blocks map directly to the nine functional domains and the Introduction's capability set; the four integration bands (sources, consumers, persistence, models) are deliberately drawn *outside* the core. Compared with the current architecture, the change is not cosmetic: today the store engines sit *inside* the service; in the target they sit *outside* the capability core, reachable only through adapters. This is the same shape the broader industry is converging on for memory/knowledge engines — a capability engine over pluggable graph + vector + relational backends.

## A tactical path: stand on an existing knowledge engine

Building the entire target core from scratch in the R1 window is not realistic — the net-new domains (knowledge construction, ontology mapping, auto-routed recall, memory lifecycle) are exactly the hardest. There is, however, a mature-enough **open-source knowledge engine — [Cognee](https://github.com/topoteretes/cognee)** (Apache-2.0) whose architecture is *already* the integration-centric model described above: a central knowledge engine exposing Context Curation, Personalization, Ontology Mapper, Custom Data Model, Memory Management, Session Management, Agentic Isolation, and Tool Management, sitting over pluggable vector databases, graph databases, and model providers. Its functional architecture is, in effect, the same one this analysis proposes for EM — which makes it a natural tactical starting point rather than a detour.

The parallel is hard to miss. Set side by side, **Cognee's own technical architecture is, almost block for block, the integration-centric Knowledge Layer proposed in the target architecture above** — a central knowledge engine of capability blocks, over swappable data sources, vector databases, graph databases, and model providers. Cognee's own materials even note the equivalence to Enterprise Memory's intended shape.

![Cognee technical architecture — a central knowledge engine (Context Curation, Personalization, Ontology Mapper, Custom Data Model, Memory/Session Management, Agentic Isolation, Tool Management) over swappable data warehouse/ingestion, vector DBs, models, and graph DBs. The same integration-centric shape as the proposed EM target architecture.](../../input/pics_and_slides/011_COGNEE_Tech_arch.png)

**What it gives us (maps to 6 of 7 UMP requirements — "GraphRAG out of the box"):**

| UMP requirement | What the engine provides | Verdict |
|---|---|---|
| Hybrid vector + graph search | Auto-routing recall picks graph / vector / hybrid per query; a co-located graph+vector backend is available as a managed service (Neptune Analytics) | ● Strong |
| Multi-tenant knowledge isolation | User/tenant isolation in core; per-user dataset namespacing at the API | ● Strong |
| Persistent agent memory across sessions | Permanent graph memory; session cache syncs to the permanent graph in background | ● Strong |
| Enterprise-grade licensing | Apache 2.0, OSI-approved, no service-provider obligations | ● Strong |
| Storage backend flexibility | Swap graph (Neptune ↔ Memgraph ↔ Kùzu), vector, and relational backends via config, no app-code change | ● Strong |
| Temporal validity & decision traces | `improve()` + session→permanent sync + audit traits are building blocks; a full **bitemporal** model needs app-layer design | ◐ Partial |
| Python SDK maturity & dev velocity | Clean async API, fast first query, active community; **but** stale docs, gateway monkey-patching | ◐ Partial |

**Why it will not work as-is — eyes wide open.** It is **early-stage OSS and very memory-intensive**, and is unlikely to withstand production workloads in its current form. The known risks:

- **Codebase maturity (Medium):** rapidly evolving, breaking changes between versions, broken docs/examples — pin versions, test every upgrade.
- **LLM routing (Medium):** all calls route through LiteLLM; non-default and enterprise gateways can silently fail or require a custom OpenAI-compatible endpoint / monkey-patching.
- **Graph backend & licensing (Medium):** the obvious co-located graph+vector adapter (FalkorDB) is **SSPL-licensed — a non-starter under Accenture's OSS policy** — and is a *community* package besides. Avoid it. The engine's **core** providers include **Amazon Neptune / Neptune Analytics** (managed AWS, license-clean, and Neptune Analytics supplies the same hybrid graph+vector as a service), with **Memgraph** (BSL 1.1, source-available — needs legal sign-off) as a portable self-hosted alternative and **Kùzu** (MIT) for local/dev only, given it was archived by its owner in late 2025. Neo4j works but is heavyweight with GPL/commercial licensing. See the graph-backend note below.
- **Temporal model (Partial):** no native bitemporal graph semantics — the context-graph layers (validity, confidence, decision/event lineage) must be built at the app layer (an explicit R1 backlog item).
- **Hosted maturity (Low–Med):** the SaaS is in beta with undocumented enterprise compliance (SOC 2, residency, SLA) — **on-prem/self-hosted is the safer enterprise path**.
- **Enterprise support (Low):** no OSS-tier SLA; seed-stage vendor — responsiveness at scale is not guaranteed.
- **Resource footprint:** memory-hungry pipelines that need profiling and hard resource controls before any production workload.

**The proposal: EM as Adapter + Enrichment over the engine.** Rather than adopt it raw or rebuild from zero, EM **wraps** the engine: an **Adapter layer** mediates the RIAI contract, tenant/auth context, the enterprise LLM gateway, and backend selection; an **Enrichment layer** supplies precisely what the engine lacks for enterprise and context-graph use — the bitemporal/decision-trace model (context-graph layers 2–3), isolation hardening, residency/audit/evidence/right-to-forget, the fast-path, evals, and production ops/scale/memory controls. The engine is delegated the heavy knowledge-engine lifting (ECL pipeline, ontology mapping, auto-routed recall, session→permanent memory) it already does well. Because the platform only ever talks to EM's adapter boundary, **the engine can be hardened, forked, or swapped out later without disturbing callers** — the tactical dependency never becomes a strategic lock-in.

```mermaid
flowchart TB
  subgraph RIAI[RIAI Platform]
    AG[Agents · Construct · Integration Hub]
  end

  subgraph EM[Enterprise Memory]
    direction TB
    subgraph ADP[EM Adapter layer]
      D1[RIAI API contract / SDK]
      D2[Tenant and auth context]
      D3[Enterprise LLM gateway shim]
      D4[Storage backend selection]
    end
    subgraph ENR[EM Enrichment layer — what the engine lacks]
      E1[Bitemporal model + decision traces<br/>context-graph layers 2–3]
      E2[Enterprise isolation hardening]
      E3[Residency · audit · evidence · right-to-forget]
      E4[Fast-path RAG]
      E5[Evals and knowledge quality]
      E6[Prod ops · scale · memory controls]
    end
  end

  subgraph COG[Open-source knowledge engine — delegated, tactical]
    direction TB
    G1[ECL pipeline: extract · cognify · load]
    G2[Ontology mapper]
    G3[Auto-routed recall — graph / vector / hybrid · GraphRAG]
    G4[Session → permanent memory]
    G5[Agentic isolation — baseline]
  end

  subgraph BK[Pluggable backends — swappable]
    direction LR
    B1[(Graph: Neptune Analytics / Memgraph)]
    B2[(Vector: Milvus / pgvector)]
    B3[(Relational: PostgreSQL)]
  end

  AG --> ADP
  ADP --> ENR
  ENR --> COG
  COG --> BK
```

In short: the engine gives EM **GraphRAG and the integration-centric core for free**, collapsing months of the hardest net-new work into an integration exercise; EM's Adapter + Enrichment layers turn that early-stage core into something enterprise-grade and context-graph-capable, while preserving the freedom to replace it. It is a tactical accelerant under a strategic boundary — not a bet on the engine itself.

### Choosing the graph backend

The graph database is the one integration where the *default* community choices are problematic, so it deserves an explicit decision. The good news is that the engine treats the graph backend as a swappable provider, and its **core** (non-community) providers already include AWS-managed options — which means the choice can be made on **licensing and operational fit**, not on what happens to be the demo default.

| Graph backend | Engine support | License | Fit for RIAI |
|---|---|---|---|
| **Amazon Neptune / Neptune Analytics** | ● Core (`cognee[neptune]`) | Managed AWS — no OSS-license exposure | **Recommended.** Aligns with EM's existing AWS stack; **Neptune Analytics** provides managed hybrid graph+vector (the FalkorDB value, without FalkorDB). Trade-off: AWS coupling — acceptable behind the adapter boundary |
| **Memgraph** | ◐ Community adapter | BSL 1.1 (source-available; converts to Apache 2.0) | **Portable alternative**, pending Accenture legal sign-off. Far friendlier than SSPL; main restriction is offering it as a hosted service. In-memory → fast but memory-hungry |
| **Kùzu** | ● Core (default, embedded) | MIT (cleanest) | **Local/dev only** — archived by its owner in late 2025, so it carries abandonment risk for a strategic production dependency |
| **Neo4j** | ● Core (prod-recommended) | GPLv3 / commercial | Viable fallback, but heavyweight and license-encumbered — the profile we are explicitly moving away from |
| **FalkorDB** | ◐ Community hybrid | **SSPL** | **Excluded** — SSPL is a red flag under Accenture's OSS policy |

The recommendation: **Neptune Analytics as the primary graph+vector backend, Memgraph as the license-portable self-hosted option, Kùzu for local development only.** Because the backend sits behind the adapter boundary, this is a configuration decision the platform can revisit — exactly the portability the target architecture is designed to preserve.

#### Cloud portability caveat

The Neptune recommendation is deliberately **AWS-specific**, and the graph backend is the one integration where **hyperscaler parity does not hold for the engine**: only AWS Neptune has a native (core) adapter. The managed-graph equivalents on the other clouds exist, but the engine cannot talk to them out of the box:

- **Azure — Cosmos DB for Apache Gremlin:** a fully managed graph service, but it speaks **Gremlin / TinkerPop**, whereas the engine's adapters speak **Bolt / openCypher**. No adapter exists — integration would have to be built.
- **GCP — Spanner Graph** (GA 2025, ISO-GQL): managed graph on Spanner, but again **no engine adapter** — custom integration required.

| Cloud | Native managed graph DB | Works with the engine today? | Portable option that does |
|---|---|---|---|
| **AWS** | Neptune / Neptune Analytics | ✅ Native core adapter | Neptune (native) |
| **Azure** | Cosmos DB (Gremlin) | ❌ No adapter (Gremlin, not Bolt/openCypher) | Neo4j Aura on Azure; or self-hosted Memgraph |
| **GCP** | Spanner Graph (GQL) | ❌ No adapter | Neo4j Aura on GCP; or self-hosted Memgraph |

So if **multi-cloud portability is a hard requirement**, the graph backend that works with the engine on *all three* clouds today is **Neo4j Aura** — Neo4j's managed service, offered on AWS, Azure, and GCP, reachable through the engine's existing Neo4j (Bolt) adapter. Crucially, *as a managed service Aura neutralizes the two reasons we moved away from Neo4j*: the operational weight becomes the vendor's problem, and the GPLv3/commercial licensing concern does not transfer to a SaaS consumer. **Memgraph** is cloud-portable only by self-hosting on Azure/GCP VMs (its managed cloud is AWS-only today).

Net guidance, then: **AWS-default → Neptune Analytics; hard multi-cloud requirement → Neo4j Aura as the portable managed primary; Azure/GCP-native (Cosmos Gremlin / Spanner Graph) only if there is appetite to fund and maintain a custom engine adapter.** In every case the adapter boundary is what keeps this a *configuration* decision rather than a rewrite — changing cloud changes one graph adapter, not the capability core.

---

# Application Architecture

The Technical Architecture asked *how EM is built*; this part asks *how EM is used* — the contract it exposes to modules and agents, how they authenticate and are isolated, and how work is requested and returned. As before, it moves from the as-built reality to a target, this time taking inspiration from the application constructs of the open-source knowledge engine.

## Current application architecture (as built)

EM today presents a **thin REST veneer over the ingestion/retrieval pipeline** — competent plumbing, but not the application architecture of a memory platform.

**API surface.** Seven REST endpoints, all in the monolithic service: a health check (`/`), ingestion (`POST /v1/ingestions`) and its **status poll** (`GET /v1/ingestions/{id}`), retrieval (`POST /v1/retrieval`), project initialization (`POST /v1/projects`), and two cache-metrics endpoints. JSON over HTTP, with OpenAPI docs at `/docs`.

**No SDK.** There is no client library, no typed contract package, and no agent-memory helper. Every module or agent integrates by hand-rolling HTTP calls and re-implementing auth, headers, and polling. For a component meant to be the platform's shared memory, the absence of an ergonomic surface is a significant gap.

**Interaction model is polling-based.** Ingestion is fire-and-poll: the caller submits a job, receives an id, and then **polls** the status endpoint until completion. Kafka exists, but only *internally* (it distributes ingestion work, partitioned by `tenant_id`); there is no webhook, callback, event, or stream back to the caller. Polling couples every consumer to a wait-loop and trades latency for request volume — an old-fashioned default for an event-driven platform.

**Security — solid scaffolding, incomplete enforcement.** An `AuthShim` middleware fronts the service:

- **Authentication** is real: Bearer **JWT** validated against Keycloak; realm and subject (user) extracted into token claims.
- **On-behalf-of** is real: an OAuth 2.0 **token-exchange** flow lets EM exchange the caller's token for a downstream audience (e.g., the Integration Hub) — a proper OBO building block.
- **Authorization is a stub.** The policy-enforcement hook (`check_decision(resource="enterprise-memory", action="access")`) is wired in, but the decision client currently **allows all authenticated users** ("Decision API integration pending"). So in practice access is *authentication-only* — any valid token is admitted.

> **A note on PEP / PDP.** These come from the standard authorization model that separates *enforcing* a decision from *making* it. The **PEP (Policy Enforcement Point)** is the code that intercepts a request and enforces the verdict — here, EM's `AuthShim` middleware. The **PDP (Policy Decision Point)** is the component that actually evaluates the policy and returns allow/deny — here, the external "Decision API". The split keeps application code free of authorization rules (the PEP just asks "may this caller do this?") and centralizes those rules in one auditable place. It is the *authorization* ("are you allowed?") counterpart to *authentication* ("who are you?", established by the JWT). EM has the PEP and the call to a PDP wired, but the PDP itself is not yet connected — which is why authorization is currently a no-op.

**Tenant isolation — the critical finding.** Tenant identity (`tenant_id`, `classification_context`) is **supplied by the caller as HTTP headers and is not bound to the validated token** (which only carries realm and user). Yet those header values directly key the data-isolation scheme — dynamic per-tenant tables and collections named `{tenant_id}_{classification_context}_..._Ingestions`. The consequence is stark: **an authenticated caller can set any `tenant_id` header and read or write another tenant's partition.** This is the *application-layer* root of the "flaky tenant isolation" concern noted earlier — and it compounds the *storage-layer* weakness (Milvus isolation by naming convention) from the Technical Architecture part. Isolation that depends on a client-asserted header is not isolation.

```mermaid
sequenceDiagram
  autonumber
  participant M as Module / Agent (e.g. UMP)
  participant AS as EM AuthShim
  participant API as EM monolith (FastAPI)
  participant K as Kafka (internal, by tenant_id)
  participant ST as Stores (Postgres / Milvus)

  M->>AS: POST /v1/ingestions — Bearer JWT + headers tenant_id, classification_context
  AS->>AS: validate JWT (realm + sub)
  AS->>AS: check_decision()  ⚠ STUB: allows all
  AS->>API: forward
  API->>API: ⚠ tenant_id read from HEADER, not from token
  API->>K: publish ingestion job
  API-->>M: 202 + ingestion_id
  K->>ST: async parse · chunk · embed · store
  loop ⚠ polling until done
    M->>API: GET /v1/ingestions/{id}
    API-->>M: status
  end
```

**Verdict.** The auth *scaffolding* (JWT + OBO + a PEP/PDP shape) is the right skeleton, but **authorization is unenforced and tenancy is client-asserted**; there is **no SDK**; the interaction model is **polling**; and it is all bolted to a monolith. This is acceptable for an internal RAG service and inadequate as the application architecture of a platform-wide memory.

## Target application architecture (a layered facade)

The target gives EM a real application architecture: a **stable, EM-owned contract** exposed to modules and agents, sitting on a layered set of building blocks, over an **adapter that hides the underlying engine**. The non-negotiable principle: **never expose the knowledge engine directly.** Callers must couple to *EM's* contract, not to the engine's — otherwise the tactical dependency becomes a strategic lock-in, and the freedom to harden or swap the engine (Technical Architecture) is lost. EM is a **facade**, in the precise sense: a stable face over a substitutable interior.

**Borrowing the engine's constructs as inspiration (not 1:1).** The open-source engine offers a clean application model worth adopting in spirit:

- a high-level **Memory API** — `remember` / `recall` / `improve` / `forget` — that hides all pipeline complexity (with lower-level `add` / `cognify` / `search` beneath);
- three extensibility primitives — **DataPoints** (typed knowledge units → a custom data model), **Tasks** (executable processing units), and **Pipelines** (orchestrated workflows): *DataPoints define what to store, Tasks how to process it, Pipelines when and in what order*;
- and organizing concepts — **Node Sets** (tag-based namespacing for tenant/domain partitioning), **Ontologies** (RDF/OWL grounding), pluggable **Loaders/Chunkers**, and an **agent-memory decorator** for ergonomic integration.

EM should adopt this *layering and these constructs* — but expose them through its **own REST API and SDK**, not only as Python functions, so any module (not just Python agents) can consume it.

```mermaid
flowchart TB
  subgraph CLIENTS[Modules and Agents]
    direction LR
    U[UMP]
    O[Other RIAI modules]
    AGT[Agents]
  end

  subgraph SURFACE[EM API Surface — stable, EM-owned contract]
    direction LR
    REST[REST API<br/>remember · recall · improve · forget · admin]
    SDK[SDK + agent-memory helper]
  end

  subgraph GATE[Security and Tenancy Gateway]
    direction LR
    AZ[AuthN JWT · AuthZ via PDP]
    TEN[Tenant + realm from TOKEN claims]
    OBO[OBO token-exchange downstream]
  end

  subgraph APP[EM Application Layer — facade owned by EM]
    direction LR
    CC[Context Curation]
    PERS[Personalization]
    SESS[Session → long-term memory]
    ONT[Ontology Mapping]
    CDM[Custom Data Model — DataPoints]
    ORCH[Pipelines and Tasks]
    NS[Node Sets · tenant namespacing]
    GOV[Governance · Evidence · Eval]
  end

  ACL[Engine Adapter — anti-corruption layer<br/>the only layer that knows the engine]

  subgraph ENGINE[Delegated knowledge engine]
    E[ECL · ontology · auto-routed recall · session → permanent]
  end

  subgraph STORES[Pluggable stores]
    direction LR
    G[(Graph)]
    V[(Vector)]
    R[(Relational)]
  end

  CLIENTS --> SURFACE --> GATE --> APP --> ACL --> ENGINE --> STORES
  SURFACE -. async events · webhooks · SSE .-> CLIENTS
```

**Interaction model upgrade.** Replace polling with **async-plus-push**: a request is accepted immediately, and completion is signaled by an **event / webhook / SSE callback** (a status endpoint remains for reconciliation). Recall can stream. This removes the wait-loops and fits an event-driven platform.

## Security and multitenancy (a platform concern EM must enforce)

A clarification first: identity, token issuance, the policy decision point, and the tenant model are **RIAI-platform concerns**, shared across Construct, the Integration Hub, and EM — not things EM should define alone. EM's job is to **conform to and rigorously enforce** that shared model, closing the two gaps found above. The target rules:

- **Tenant and user come from the validated token, never from client headers.** The realm/tenant claim drives every store operation's scope; the spoofable `tenant_id` header is removed from the trust path.
- **Authorization runs through a real PDP** — the `check_decision` stub wired to the platform Decision API, evaluating resource/action policies — so access is authorized, not merely authenticated.
- **OBO** is used whenever EM must act for the user downstream (e.g., calling the Integration Hub) — already scaffolded and reused as-is.
- **Defense in depth:** tenant scoping is enforced *both* at the facade *and* inside the engine/stores (per-tenant Node Sets, per-tenant graph/collection), so isolation never again rests on a naming convention or a header.

The diagram below shows a **UMP-delegates-to-EM** scenario end to end — the storage-abstraction promise in action: UMP asks EM to recall and to remember, and EM handles identity, tenancy, the engine, and the stores, returning curated context and pushing completion rather than being polled.

```mermaid
sequenceDiagram
  autonumber
  participant U as UMP (agent / module)
  participant IDP as Identity Provider (Keycloak)
  participant EM as EM Facade (AuthN/Z + tenancy)
  participant ENG as Engine (via adapter)
  participant DS as Downstream (Integration Hub)

  U->>IDP: obtain user access token (OAuth)
  U->>EM: recall("…") + Bearer JWT  (no tenant header)
  EM->>EM: validate JWT · derive tenant + user FROM CLAIMS
  EM->>EM: AuthZ via PDP (resource, action)
  EM->>ENG: scoped recall — tenant Node-Set enforced
  ENG-->>EM: candidate knowledge
  EM-->>U: curated, personalized context
  U->>EM: remember(data) + Bearer JWT
  EM->>ENG: scoped write (tenant-isolated)
  EM-->>U: 202 accepted + job id
  EM--)U: push — completion event / webhook  (no polling)
  Note over EM,DS: when EM must act for the user downstream
  EM->>IDP: OBO token-exchange (audience = downstream)
  EM->>DS: call with exchanged token
```

Taken together, the application architecture turns EM from a *callable pipeline* into a *delegable memory*: a stable façade any RIAI module can hand its persistence and recall to — securely, in its own tenant, through one ergonomic contract — while the engine and stores remain hidden, swappable implementation detail.

---

# Evals

> **🚧 Placeholder — to be populated.**

Per the Introduction's third revamp (*testing*), this part will define how EM proves that what it stores and recalls is **useful and correct**, not merely that it was technically chunked, embedded, and stored. It is expected to cover:

- **What to evaluate** — retrieval quality (relevance, grounding, answer faithfulness), knowledge-construction quality (well-formed knowledge/context graphs, respected ontologies, correct entity/relationship extraction), and lifecycle correctness (deletion/right-to-forget, reproducibility, freshness).
- **Isolation & security evals** — tenant-isolation tests that would have caught the client-asserted-tenant gap; policy/PDP enforcement tests.
- **Storage-abstraction evals** — confirming callers get correct results regardless of which backend (vector / graph / relational) served them.
- **Methodology** — golden datasets, regression suites, LLM-as-judge where appropriate, and continuous evaluation wired into the SDLC rather than run as a one-off QA pass.
- **Baselines & targets** — establishing current EM performance and the bar for R1.

---

# Agentic SDLC

> **🚧 Placeholder — to be populated.**

Per the Introduction's fourth revamp (*agentic SDLC and architecture governance*), this part will detail how EM is built and evolved sustainably in an era where much of the code is authored or drafted by agents. It is expected to cover:

- **Codified architecture principles** — a robust root `CLAUDE.md` / `AGENTS.md` stating layering and dependency rules (thin routes delegate to services; storage details never leak past the adapter boundary), the storage-abstraction contract, module-size and responsibility expectations, and definition-of-done.
- **Enforceable guardrails** — linting, architectural fitness functions, and CI gates that fail when boundaries are crossed, so principles are enforced rather than aspirational.
- **Human + agent workflow** — how reviewers review *against* a shared standard, and how agents build *by* it, so quality scales as more code becomes agent-generated.
- **Remediation of current debt** — a concrete path from today's monolithic, principle-less codebase (the 1,777-line `app.py`, the ~850-line handler) toward the layered facade and target architectures defined earlier in this analysis.
