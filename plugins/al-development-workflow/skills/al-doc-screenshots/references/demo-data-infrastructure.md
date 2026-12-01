# Demo Data Infrastructure

Contract for committed demo data in the AL test app. Reference implementation: Empac "Base Extension", `test/src/DemoData` (interface, enum, API codeunit, scenario `1688-VRA` in `Demo1688BlanketProdOrder.Codeunit.al`) and `test/library/LibraryBlanketProdOrder.Codeunit.al`. Read those files when the repository is reachable; the shapes below are the contract, `<P>` is the repository's test object prefix (Empac: `CCOT`).

## Contract

| Part | Shape |
| ---- | ----- |
| Scenario interface `"<P> IDemo Scenario"` | `procedure Create(Result: JsonObject)`. Creates the scenario data without rollback and adds result keys. |
| Scenario enum `"<P> Demo Scenario"` | `implements` the interface, `Extensible = false`, `Access = Internal`. One value per work package named `<requirement-source-id>-<feature-code>` (`1688-VRA`), `Implementation` set to the demo codeunit. |
| Demo codeunit `"<P> Demo <id> <Feature>"` | `Access = Internal`, `implements` the interface. Setup only through test library codeunits. |
| API codeunit `"<P> Demo Data API"` | `procedure CreateScenario(scenarioId: Text): Text`. Rejects any company other than the demo company, resolves the enum value by name (unknown name error lists the available names), adds `scenarioId` and `company` to the result, calls `Create`, returns the JSON text. |
| Web service | The test app's install codeunit publishes the API codeunit as tenant web service in `OnInstallAppPerDatabase` through `Web Service Management.CreateTenantWebService(Codeunit, <API codeunit>, '<P>DemoData', true)`. |
| Test library codeunit `"<P> Library - <Topic>"` | `Access = Internal`, in `test/library`. Holds every Given as a procedure with `var` records, so a test and a demo codeunit call the same code. |

The demo company is a copy of the standard demo company (Empac: `DOKU`, copy of CRONUS DE) used only for documentation. Tests keep running in their own company and stay untouched. The guard constant lives in the API codeunit; read it, never hard-code another company elsewhere. There is no cleanup: reset means deleting and recopying the company.

## Demo company prerequisites

- A copied standard company does not carry the application areas of the repository's app. Enable them in the demo company (Empac: the COSMO application area), otherwise the app's fields and dialogs show empty and its logging and messages are wrong.
- Publish the app after the last translation (XLIFF) sync; otherwise captions appear in English in the screenshots.

## Demo codeunit rules

- Call the library for every setup step; add only cosmetic values on top, such as `Validate(Name, 'DEMO Rahmenkunde')`.
- Use readable `DEMO ...` names and setup codes that exist in the demo company, so screenshots need no explanation and no extra setup. Verify a code before hard-coding it, for example through `api/v2.0` (the German standard company uses `STÜCK`, not `STK`).
- Return a lowerCamelCase key for every record the When and Then steps open (`blanketOrderNo`, `itemNo`). When scenarios of one work package need different data, prefix keys with the scenario sequence.
- Two runs may create two data sets; number series keep keys unique.

## Extracting a Given

1. Copy the inline Given statements into a library procedure with `var` parameters for the records the test asserts on.
2. Replace the test's Given with a call and keep its `// [GIVEN]` comments.
3. Run the affected tests through `al-test-run-tdd`; behavior must not change.
4. Call the same procedure from the demo codeunit.

## Trigger over REST

```text
POST <base>rest/ODataV4/<P>DemoData_CreateScenario?company=<demo company>&tenant=default
Authorization: Bearer <token>
Content-Type: application/json

{"scenarioId": "1688-VRA"}
```

The response is `{"@odata.context": ..., "value": "<json string>"}`. `value` is a JSON string, not an object: parse the response, then parse `value` again.

Token source for AAD-backed containers (including Alpaca): `az account get-access-token --resource https://api.businesscentral.dynamics.com --tenant <AAD tenant>`. Keep the token in memory for the call only. Take base URL and tenant from the repository's launch configuration or the user; ask when either is unknown. For containers without AAD, ask the user for the supported authentication instead of inventing one.

## When the infrastructure is not there

State what exists and what is missing, then ask once with these options: build the contract above, adapt a named existing pattern in the repository (for example an existing setup codeunit or API page), or stop. Building authorizes the AL objects of the contract, one demo scenario for this work package, and the install-codeunit change; it does not authorize loosening the company guard or publishing outside the confirmed container.
