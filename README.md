# ABAP AI Bridge: On-Premise

Lets the [agent](https://github.com/abap-ai-bridge/ai-bridge-agent) of the ABAP AI Bridge call a language model from an on-premise system: SM59 destination, encrypted API key and two reports. The package is in Standard ABAP and does not run in ABAP Cloud.

**Status:** in development, not for production. Runs on ABAP Platform 2023. The syntax is checked against 7.50, but nothing has run below 2023. All repositories: [overview](https://github.com/abap-ai-bridge/ai-bridge-base#repositories).

**Data leaves the system:** questions and tool results go to the model provider. There is no data filter yet, use demo data only.

| Object in `ZAIB_AGENT_ONPREM` | Content |
| --- | --- |
| `ZCL_AIB_AGENT_ONPREM` | entry point for own programs |
| `ZCL_AIB_LLM_HTTP` | call through an SM59 destination |
| `ZCL_AIB_LLM_KEY`, `ZAIB_LLM_KEY` | API key, encrypted with SSF |
| `ZAIB_LLM_KEY_SET` | report: enter an API key |
| `ZAIB_AGENT_RUN` | report: run a process |
| `ZCL_AIB_AGENT_SETUP` | writes a first connection and model |

| Object in `ZAIB_ADMIN_ONPREM` | Content |
| --- | --- |
| `ZCL_AIB_SERVICE_READER_OP` | lets the [maintenance app](https://github.com/abap-ai-bridge/ai-bridge-fiori/blob/main/docs/maintenance-app.md#create-tools-from-a-service-definition) create tools from service definitions in normal customer packages and from those of SAP |

`ZAIB_ADMIN_ONPREM` is optional and only for release 2023 and later. It needs [ai-bridge-fiori](https://github.com/abap-ai-bridge/ai-bridge-fiori), and the class cannot be activated without it. **On older releases leave this package out.**

Standard ABAP is needed for the call because S/4HANA 2023 has no released class that supplies an HTTP destination. Needs [ai-bridge-base](https://github.com/abap-ai-bridge/ai-bridge-base) and [ai-bridge-agent](https://github.com/abap-ai-bridge/ai-bridge-agent). The app for connections and models is in [ai-bridge-fiori](https://github.com/abap-ai-bridge/ai-bridge-fiori).

## Move from ai-bridge-agent

Until January 2027 this package was part of ai-bridge-agent. Their names are unchanged, only the parent package is new. **Do this before the next pull of ai-bridge-agent**, otherwise abapGit offers to delete the objects, and with the table `ZAIB_LLM_KEY` the API keys would be lost.

1. Move authorization object `ZAIB_CONN`, authorization field `ZAIB_CNAM` and data element `ZAIB_AUTH_CONN` from `ZAIB_AGENT_ONPREM` to `ZAIB_AGENT_CORE`. The app needs them too.
2. Create the package `ZAIB_ONPREM` below `ZAIB`.
3. Change the parent package (superpackage) of `ZAIB_AGENT_ONPREM` to `ZAIB_ONPREM`. Its objects stay where they are.
4. Connect `ZAIB_ONPREM` with this repository in abapGit. Small differences in formatting or language are fine. It must not offer to delete or create objects of the package.
5. Pull ai-bridge-agent.

The move was done on ABAP Platform 2023 in January 2027, nothing was deleted or created anew. ADT cannot do it there: it reports success when you change the parent package of an existing package, but nothing changes. It worked with a small program that calls SAP's package interface. In SAP GUI the way should be SE21 or SE80: package properties, change mode, field *Superpackage*, and for the single objects of step 1 *Object Directory Entry*. That way has not been tried yet. Check the result in SE21 before you pull.

## Setup

1. Install the bridge with [ai-bridge-s4-install](https://github.com/abap-ai-bridge/ai-bridge-s4-install), which brings this repository with it. On older systems use [ai-bridge-legacy-install](https://github.com/abap-ai-bridge/ai-bridge-legacy-install). Start `ZCL_AIB_AGENT_SETUP` with F9 in ADT, it writes the connection `ANTHROPIC` and the model alias `STANDARD`.
2. **SSF application:** in SE16 create an entry in `SSFAPPLIC` with `APPLIC` `ZAIB` and an `X` in `B_TOOLKIT`, `B_FORMAT`, `B_PAB`, `B_PROFID`, `B_PROFILE`, `B_ENCRALG` and `B_DISTRIB`. In transaction SSFA (or SM30, view `VSSFARGS`) create an entry for `ZAIB` and leave the security product empty: SAP then proposes `SAPSECULIB`, format, profile and address book. Only replace the encryption algorithm `DES-CBC` with AES 256 from the value help.
3. **Key pair:** in STRUST create the PSE of the SSF node for `ZAIB` with algorithm RSA.
4. **Destination:** in SM59 create `ZAIB_ANTHROPIC`, type G, host `api.anthropic.com`, port 443, no path prefix, no logon, SSL active with *SSL Client (Anonymous)*. In STRUST the root certificate of the host must be in that PSE. The connection test must return an HTTP status, 404 is fine.
5. **API key:** start report `ZAIB_LLM_KEY_SET` with connection `ANTHROPIC`. Needs `ZAIB_CONN` with activity 02.
6. **Run:** start report `ZAIB_AGENT_RUN` with a process and a question. With [ai-bridge-demo](https://github.com/abap-ai-bridge/ai-bridge-demo) for example process `DEMO_AGENT` and `Which orders does customer 17 have?` The user needs `ZAIB_PROC` with activity 16 for the process and `ZAIB_TOOL` for its tools.

Own programs call `zcl_aib_agent_onprem=>create( )->run( process = ... input = ... )`.

## Development

Needs Node.js 24, no SAP system: `npm ci`, then `npm run lint`. It checks everything against 7.58 and `ZAIB_AGENT_ONPREM` also against 7.50, GitHub Actions runs it on every push. abaplint does not know which classes and function modules of SAP exist in which release, and the package calls SAP functions, so it can only be tested in the system.

## License

Apache License 2.0
