---
description: How to perform a deep-dive analysis on industrial automation scripts (Batch, Shell, AWK).
---

When analyzing a legacy industrial script for @bianhaiming, follow these steps:

### 1. Identify Core Operations
- Locate every call to external binaries (`.exe`, `.tsk`, `.ksh`).
- Search for redirection operators (`>`, `>>`, `>nul`) to understand data flow and logging strategies.

### 2. Context-First Analysis
- For each external program, perform a dual-layer explanation:
    - **In-Context**: Explain precisely what Line X is doing in the current business logic (e.g., "Line 130 is rotating the old CSA backup").
    - **General Expansion**: Provide the standard syntax and common parameters for that tool as a reference.

### 3. Logic Mapping
- Use **Mermaid diagrams** to visualize the flow of control, especially for complex conditional branches (`IF`) and loops (`FOR /F`).
- For `FOR /F` loops, explicitly document the `tokens` and `delims` mapping to variables.

### 4. Safety & Integrity Check
- Identify any `start /wait` commands or `ping` delays and explain their role in ensuring data integrity (e.g., waiting for I/O buffers).
- Flag any destructive commands (`rmdir /s /q`, `del`) and explain their "pre-cleaning" or "cleanup" role.

### 5. Artifact Delivery
- Create high-density, concise markdown artifacts.
- Use carousels for comparing sequential states or multiple configuration options.
