# Controlled PII Gateway Enterprise

Controlled PII Gateway Enterprise applies organization-defined disclosure rules to text and structured fields before an application shares them with an approved destination. It helps teams preserve information needed for a specific task while reducing unnecessary disclosure of personal data. For example, a support application can send a pseudonymized case description for AI-assisted summarization and separately request authorized restoration for internal follow-up.

Development of the product is complete. Development of the product was completed on 20 December 2026, following a collaborative human–AI engineering process involving architectural design, implementation, independent technical review and documented acceptance of the product scope and operating conditions.

## Architecture principles

- **Purpose-bound disclosure.** The gateway evaluates the application’s authority and operator-defined rules for the requested purpose and destination. The calling application selects and invokes the AI runtime and controls downstream use.
- **Validation before release.** Classification, policy, transformation, validation and the release decision have distinct responsibilities. Missing or inconclusive required checks, incompatible requirements and audit failures block release. The decision audit keeps limited records in memory without payloads or reversible mappings.
- **Scoped restoration.** Reversible pseudonymization uses a separate, application-bound operation with its own authorization for restoration and closure. An operation reference alone grants no authority.

## Supported capabilities and limits

- The evaluated scope covers German free text and flat fields containing strings. The gateway detects person names, email addresses, phone numbers and IBANs. Operator rules may keep, remove, mask, replace with a category marker or consistently substitute detected values while enforcing explicit, testable retention requirements.
- Detection can miss or misclassify information. Name detection and the output check can share blind spots because they use the same local model. Indirect identification from context remains possible. Pseudonymized data may still be personal data.
- Restoration replaces exact pseudonyms issued for the same operation. Altered or omitted pseudonyms can prevent restoration or reduce the usefulness of the result. The gateway does not assess the semantic accuracy of AI output.
- Reversible pseudonymization requires one state-owning process. Mappings are volatile. A process restart invalidates outstanding operations. Each restoration checks expiry, while automatic cleanup depends on the event loop running.
- Deployment suitability and applicable legal obligations depend on the organization, purpose, data and recipients.

## Architecture views

The [Structurizr DSL](workspace.dsl) defines the model. The `diagrams/` directory contains the five SVG views.

| View | What it shows |
| --- | --- |
| [System context](diagrams/01-system-context.svg) | The enterprise application, gateway and separate AI runtime |
| [Containers](diagrams/02-containers.svg) | The standalone gateway and its trust boundary |
| [Components](diagrams/03-components.svg) | Policy, detection, validation, audit and pseudonym management |
| [Controlled disclosure](diagrams/04-controlled-disclosure.svg) | The checks that govern release |
| [Reversible pseudonymization](diagrams/05-reversible-pseudonymization.svg) | Creation, restoration and closure of scoped operations |

## Repository scope

This repository publishes the architecture of Controlled PII Gateway Enterprise. The product implementation, source code, tests and internal acceptance documentation are not included.

## License

The architecture artifacts and documentation in this repository are licensed under the Creative Commons Attribution-NonCommercial 4.0 International License (CC BY-NC 4.0).

Commercial use requires separate permission from the rights holder.

See the LICENSE file for details.
