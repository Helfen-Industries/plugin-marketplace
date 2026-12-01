# Document Scenarios With Screenshots

Documents an implemented work package with screenshots on its Azure DevOps Task, without the agent clicking test data together.

```text
/al-development-workflow:al-doc-screenshots <plan folder, scenario document, or Task, and optional scenario IDs>
```

The Given of each scenario lives once in a test library codeunit. Tests (with rollback) and demo scenarios call it. A demo scenario is an enum value per work package (`<requirement-source-id>-<feature-code>`) whose codeunit creates committed demo data in a guarded demo company and returns its record keys. The skill triggers it through a tenant web service, deep-links the pages in the signed-in web client, replays the When steps, captures the Then results into `plans/<id>-<slug>/screenshots/`, and writes `doku-<Task ID>.html` beside them. After your approval, `scripts/Post-AdoDoc.ps1` uploads the screenshots and posts the document as one HTML comment on the Task using your Azure CLI sign-in.

When the test app lacks the infrastructure, the skill asks before building it or adapts an existing repository pattern. It never enters credentials, never prints the access token, never loosens the company guard, and posts to the Task only after you approve the document. The demo company needs the app's application areas enabled and the app published after the last translation sync; it is reset by deleting and recopying it, and the skill performs no cleanup.

Reference implementation: Empac "Base Extension", `test/src/DemoData` and `test/library/LibraryBlanketProdOrder.Codeunit.al`.
