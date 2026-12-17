# AL Test Execution Protocol

## Execution surface

Use the first route the host offers and name it in the report. Both routes need the same evidence.

**VS Code Testing panel** (GitHub Copilot in VS Code):

- Use the Testing panel to discover, run, and validate AL tests.
- Run all discovered tests with the built-in `testing.runAll` command before completion.
- Open the latest Test Results output with `testing.showMostRecentOutput` after a run.

**AL MCP server** (hosts without the Testing panel, such as Claude Code or Copilot CLI):

- Run tests with the AL MCP server's `al_run_tests` tool, narrowed to the focused codeunit or method first. Read [AL Container Publish](al-container-publish.md) for build and publish through `al_build` and `al_publish`.
- Treat the tool's returned per-test results, failure messages, and call stacks as Test Results. A test counts as discovered when the result names it.
- For the full-app run, run the test app without a filter and compare the named tests against every expected test codeunit and method.

For both routes:

- Run the smallest scenario or method during red-green-refactor.
- Run the complete feature suite after focused green.
- Do not substitute a generic terminal test command unless the repository explicitly defines it as the same AL test runner and result source.
- If neither route is available, stop and report the missing test runner; never report green without a result source.

## Evidence states

### Not red

The test cannot establish red when:

- AL compilation fails
- the app cannot publish
- Test Hub or TestRunnerHub cannot connect
- the test is not discovered by the execution route
- setup fails before the intended behavior is exercised

Repair the minimum scaffolding required to execute the behavioral assertion, then rerun. Build, publish, and runner problems follow [AL Container Publish](al-container-publish.md).

### Valid red

Red requires all of the following:

- the test is discovered
- the test executes
- Test Results report a failure
- the message or AL call stack proves the documented missing or incorrect behavior caused the failure

### Valid green

Green requires Test Results evidence. Successful command invocation alone is insufficient. Treat every `<testFailure>` entry, failure message, and AL call stack as a failed test.

A complete successful run confirms:

- the test app built and published successfully
- Test Hub and TestRunnerHub connections were established
- every expected new test was discovered
- no test remains failed or undiscovered
- Test Results contain no `<testFailure>` entries

## Diagnosis order

For each failure, classify it before editing:

1. infrastructure or connection
2. compile or publish
3. discovery or metadata
4. fixture or setup
5. assertion or expected-error contract
6. production behavior
7. unrelated pre-existing failure

Use the failure message and first relevant project frame in the AL call stack to identify the controlling code path. Change one local cause, rerun the same focused test, and only widen scope after focused green.

## TDD integrity

- Do not implement production behavior before a valid red result for new behavior.
- Do not count a test that passed before the production change as red-green evidence.
- Do not delete, skip, weaken, or broaden assertions merely to get green.
- Do not make tests depend on execution order.
- Do not fold unrelated cleanup or unrelated failing tests into the behavior slice.