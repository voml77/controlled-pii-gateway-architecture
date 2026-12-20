workspace "Controlled PII Gateway" "Architecture of the accepted Controlled PII Gateway Enterprise." {
    !impliedRelationships false

    model {
        caller = softwareSystem "Enterprise Application" "Authorizes the business process, directs released content to the approved target and retains the operation reference." "External"
        runtime = softwareSystem "AI Execution Environment" "Separate runtime selected and invoked by the enterprise application for the approved purpose." "External"
        gateway = softwareSystem "Controlled PII Gateway" "Controls disclosure for an authorized purpose. Uses local detection and supports scoped pseudonym restoration." "Implemented" {
            properties {
                "Status" "The core and reversible pseudonymization are part of the accepted product."
                "Deployment" "Standalone modular monolith. Reversible pseudonymization requires one state-owning process. The caller operates the separate AI execution environment."
            }

            app = container "Gateway Application" "One trust boundary for HTTP, local detection, policy, output validation, in-process audit and volatile pseudonym mappings." "HTTP/JSON" "Implemented" {
                properties {
                    "Operation" "HTTP/JSON. Operator-defined rules govern authorized purpose and target. Detection runs locally."
                    "Reversible" "Fixed configurable lifetime, 60 minutes by default. The timer needs a running event loop. Requests check expiry independently."
                }
                api = component "Application Interface" "Checks application authority, action, purpose and target against operator rules and controls HTTP output." "HTTP/JSON" "Interface"
                flow = component "Processing Coordinator" "Orders processing, handles failures and clears transient state. No release authority." "" "Control"
                detect = component "Classification" "Produces local findings and assessment completeness for the required categories." "Local detection" "Detection" {
                    properties {
                        "Scope" "German free text and flat fields. Person names, email, phone and IBAN."
                        "Model" "The independent output check reuses the same name detection model."
                        "Partial failures" "A finding or no finding cannot mask an incomplete required assessment. No findings do not establish PII absence."
                    }
                }
                policy = component "Disclosure Policy" "Determines the minimum viable representation and mandatory checks or finds no feasible plan." "Declarative rules" "Governance"
                transform = component "Transformation" "Applies only prescribed treatments. Produces an immutable candidate representation." "" "Processing" {
                    properties {
                        "Treatments" "Keep, remove, mask, type-mask or consistently substitute within the operation. Reversible substitution uses a separately authorized operation."
                    }
                }
                check = component "Independent Validation" "Checks actual content, treatments, protection and explicit, testable retention requirements." "" "Processing"
                decide = component "Disclosure Decision" "Sole release authority. Binds the decision to validated content and requires internal audit success." "" "Governance"
                audit = component "Decision Audit" "Keeps limited decision records in memory without payloads or mappings." "" "Governance"
                pseudo = component "Pseudonym Management" "Holds isolated mappings, enforces expiry and removes state on close or timer execution." "In-process memory" "Reversible" {
                    properties {
                        "Boundary" "Opaque references confer no rights. A process restart invalidates all existing operations."
                    }
                }
            }
        }

        // Explicit abstraction levels keep the optional downstream path outside the gateway.
        caller -> gateway "Requests purpose-bound disclosure with verifiable authority"
        gateway -> caller "Returns controlled outcome within delegated scope"
        caller -> runtime "Selects eligible runtime and sends only released content"
        caller -> app "Submits fields or text, purpose and verifiable policy context" "HTTP/JSON"
        app -> caller "Returns RELEASED, DENIED or ERROR" "HTTP/JSON"

        caller -> api "Requests processing within delegated scope" "HTTP/JSON"
        api -> caller "Returns controlled outcome only" "HTTP/JSON"
        api -> flow "Passes authorized input to the disclosure path"
        flow -> detect "Requests local assessment"
        flow -> policy "Supplies verified context, findings and rule version"
        flow -> transform "Supplies input and binding plan"
        flow -> check "Supplies source, findings, plan and immutable result"
        flow -> decide "Submits authority, evidence and candidate or failure"
        decide -> audit "Requires minimal decision record"
        decide -> api "Permits only audited output or a safe failure"
        api -> pseudo "opens, looks up and closes bound operations"
        api -> decide "submits restoration and closure outcomes for audit"
    }

    views {
        systemContext gateway "01Context" "The caller controls the AI runtime and downstream use." {
            include caller gateway runtime
            autoLayout lr 360 160
        }
        container gateway "02Containers" "One standalone process with local rules, detection and audit. Reversible pseudonymization requires one state-owning process." {
            include caller app
            autoLayout lr 400 180
        }
        component app "03Components" "Implemented control path, local detection, volatile pseudonym mappings and in-process decision audit." {
            include *
            autoLayout tb 220 100
        }
        dynamic app "04ControlledDisclosure" "Missing, failed or inconclusive prerequisites block disclosure, including detector and audit failures." {
            caller -> api "Submit untrusted input and authorized context"
            api -> flow "Check prerequisites and fix rule version"
            flow -> detect "Obtain findings and completeness per category"
            flow -> policy "Determine allowed treatments and checks"
            flow -> transform "Produce immutable candidate under plan"
            flow -> check "Verify actual result against source and plan"
            flow -> decide "Evaluate authority and validation deterministically"
            decide -> audit "Require successful internal record before release"
            decide -> api "Bind release to exact validated content"
            api -> caller "RELEASED with content. DENIED or ERROR without protected data"
            autoLayout tb 240 110
            properties {
                "plantuml.sequenceDiagram" "true"
            }
        }
        dynamic app "05ReversiblePseudonymization" "Reversible pseudonymization uses a fixed lifetime. Timer cleanup depends on the event loop. Each restore checks expiry independently." {
            caller -> api "Request pseudonymization with separate authority"
            api -> flow "Authorize and run controlled disclosure from view 04"
            flow -> transform "Apply the approved reversible substitutions"
            flow -> check "Validate content and determine verified mappings"
            flow -> decide "Assess pseudonymized disclosure"
            decide -> audit "Require disclosure record"
            decide -> api "Release only the validated content"
            api -> pseudo "Open bound operation and start expiry timer after release decision"
            api -> caller "Return pseudonymized content and opaque reference"
            caller -> api "Request restoration with result, reference and separate authority"
            api -> pseudo "Check recipient and expiry, then resolve only exact own tokens"
            api -> decide "Submit restoration decision without mapping table"
            decide -> audit "Require record for restoration grant or refusal"
            api -> pseudo "Recheck live state and expiry at response delivery"
            api -> caller "Return authorized content or safe failure"
            caller -> api "Request closure with separate authority"
            api -> pseudo "Serialize authorized closure with delivery and delete mappings"
            api -> decide "Submit closure outcome"
            decide -> audit "Record closure decision"
            api -> caller "Return closure outcome"
            autoLayout tb 280 140
            properties {
                "plantuml.sequenceDiagram" "true"
            }
        }

        styles {
            element "Element" {
                shape RoundedBox
                width 420
                height 235
                fontSize 21
                strokeWidth 2
            }
            element "External" {
                background #eceff1
                color #263238
                stroke #546e7a
            }
            element "Implemented" {
                background #1565c0
                color #ffffff
                stroke #0d47a1
            }
            element "Interface" {
                background #e3f2fd
                color #0d47a1
                stroke #1976d2
            }
            element "Control" {
                background #e8eaf6
                color #1a237e
                stroke #3949ab
            }
            element "Detection" {
                background #fff3e0
                color #e65100
                stroke #ef6c00
            }
            element "Processing" {
                background #e8f5e9
                color #1b5e20
                stroke #388e3c
            }
            element "Governance" {
                background #fce4ec
                color #880e4f
                stroke #c2185b
            }
            element "Reversible" {
                background #fff8e1
                color #8d6e00
                stroke #f9a825
                border solid
            }
            element "Boundary" {
                strokeWidth 3
            }
            relationship "Relationship" {
                thickness 2
                fontSize 18
                width 290
            }
        }
    }

    configuration {
        scope softwaresystem
    }
}
