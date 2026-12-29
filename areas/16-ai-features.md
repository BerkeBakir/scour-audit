---
area: 16
title: AI features
model: sonnet
double_check: false
quick_mode: false
---
# 16 — AI features

## Purpose
Verifies every place the app calls a language model or another AI service: what goes into the model, what the model is allowed to do, what is done with its output, and what it costs. Prompt injection, over-powered tools, unfiltered retrieval and unbounded usage turn an AI feature into a data leak, a code-execution path or an open bill.

## Where to look
- Every call to an LLM or AI SDK (OpenAI, Anthropic, Gemini, Vercel AI SDK, LangChain, local models)
- System prompts, prompt templates and where user or document text is inserted into them
- Tool/function definitions and agent loops
- RAG pipelines: embedding, vector store, retrieval queries
- Code that renders or executes model output
- Streaming endpoints and their auth and abort handling
- Privacy text and terms that mention AI providers

## Checks
- [ ] C-16-01 List every LLM call: does the input include user text, files or web content
- [ ] C-16-02 Prompt injection: can user/document content override the system instructions
- [ ] C-16-03 The model's tool/function-calling authority: data exfiltration or destructive actions via injection
- [ ] C-16-04 RAG/memory: is the retrieval query filtered by user/tenant
- [ ] C-16-05 Is model output used as HTML/Markdown/SQL/code without validation
- [ ] C-16-06 Does the system prompt contain secrets, internal URLs or business logic; what happens if it leaks
- [ ] C-16-07 Token/cost ceiling and conversation length limit (together with area 7)
- [ ] C-16-08 Personal data sent to the provider and whether the texts disclose it (together with area 9)
- [ ] C-16-09 Decisions based on model output (grades, approvals, moderation) without human review
- [ ] C-16-10 Is the API key used from the client
- [ ] C-16-11 Authentication and cancellation on streaming endpoints
- [ ] C-16-12 Risk of generating harmful or copyrighted content and of violating the provider's usage policy
- [ ] C-16-13 Indirect injection channels: are fetched web pages, uploaded documents, e-mails, tickets, image text (OCR) or tool results placed in the prompt without being marked as untrusted data
- [ ] C-16-14 Can the model's tools reach more than the current user may: shell, file system, database, internal network or HTTP fetch (SSRF), and is each tool call authorized as the user, not as the service
- [ ] C-16-15 Is the model output rendered as links, images or Markdown that can exfiltrate data through URLs (for example an image URL carrying conversation content)
- [ ] C-16-16 Are model names, parameters and keys configurable and pinned; what happens when the provider changes or removes a model, or returns an error or empty answer
- [ ] C-16-17 Are conversations, prompts and uploaded files stored; who can read them, are they shared across users, and are they logged in plain text (see area 28 for retention)
- [ ] C-16-18 If users can chat freely with an AI: is there a defined response to self-harm, suicide, abuse or medical emergencies (stop normal answering, point to local emergency or crisis help), and does it hold for all supported languages
- [ ] C-16-19 Is it clear to users that they are talking to an AI and that answers can be wrong, especially for health, legal or financial topics

## Suspicious patterns
- `\b(openai|anthropic|@google/generative-ai|GoogleGenerativeAI|generateText|streamText|streamObject|ChatCompletion|messages\.create|chat\.completions)\b`
- `\b(system|systemPrompt|system_prompt)\s*[:=]\s*['"]`
- `\$\{[^}]*(req|body|input|message|query|content|document|text)[^}]*\}`
- `\b(tools|functions|tool_choice|function_call)\s*:`
- `dangerouslySetInnerHTML|innerHTML\s*=|\beval\(|new Function\(`
- `\b(embedding|embeddings|similarity_search|match_documents|vectorStore|pgvector)\b`
- `\b(max_tokens|maxTokens|max_output_tokens|maxOutputTokens)\b`
- `(NEXT_PUBLIC|VITE|REACT_APP|EXPO_PUBLIC)_[A-Z_]*(OPENAI|ANTHROPIC|GEMINI|AI|LLM)[A-Z_]*KEY`
- `\b(exec|execSync|spawn|child_process|subprocess|os\.system)\b`
- `(self[-_ ]?harm|suicid|crisis|hotline|moderations?\.create|safetySettings)` (absence in a free-form chat feature is the signal)

## Live checks
None

## Not a finding
- A system prompt that contains only a persona or formatting instructions and nothing confidential
- Model calls whose input is fully developer-controlled and which cannot be influenced by users or external content
- Missing human review for low-stakes suggestions that the user can ignore or edit (drafts, summaries, autocomplete)
- Provider names appearing in code, docs or lockfiles without any live call path
- Tool definitions that are read-only and scoped to the current user's own data
- Missing crisis handling in AI features with no free-form conversation (fixed summarization, classification, extraction)
