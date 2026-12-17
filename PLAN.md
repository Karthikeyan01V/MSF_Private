# Metasploit GUI Project Plan

## Overview
This plan outlines the creation of an open‑source, GUI‑based front‑end for the Metasploit Framework (MSFConsole) running on Kali/Parrot OS. The application will be a desktop‑mode GUI, written primarily in Ruby, providing a user‑friendly interface while keeping the underlying MSF console functional.

## 1. Project Plan – “Metasploit‑GUI”

| Phase | Goal | Key Deliverables |
|------|------|-------------------|
| **Phase 0 – Scaffold** | initial Ruby gem, project directory, licensing | `metasploit-gui.gem`, `Rakefile`, `LICENSE` (MIT/BSD), `README.md` |
| **Phase 1 – Console Bridge** | spawn `msfconsole` in a PTY, capture stdout/stderr, pipe to UI | `lib/msf_console_bridge.rb`, GTK/Qt window with scrollable console pane |
| **Phase 2 – Module Browser** | query `Msf::Module::List`, tree‑view with categories (exploits, scanners, payloads, auxiliary, post) | `lib/module_browser.rb`, tree widget, search/filter bar |
| **Phase 3 – Dynamic Option Forms** | generate `Gtk::Form`/`QWidget` from `module.datastore`, allow set/get values | `lib/option_form.rb`, auto‑detect type (enum, ip, port, boolean) |
| **Phase 4 – Job Execution** | send `run`/`exploit`, capture job ID, poll status, show progress bar | `lib/job_manager.rb`, async thread, stop/cancel button |
| **Phase 5 – Profiles & Persistence** | save/load option sets as YAML, migration between machines | `lib/profile_manager.rb`, `~/.msf-gui/profiles/` |
| **Phase 6 – Update Checker** | compare installed version with latest `msfconsole -v` or `msfupdate`, prompt upgrade | `lib/update_checker.rb`, notification dialog |
| **Phase 7 – Security Hardening** | AppArmor profile, GPG‑sign the `.deb`, debathena hardening flags | `debian/apparmor.d`, `metasploit-gui_1.0-1_all.deb`, `README` install instructions |
| **Phase 8 – Packaging & Release** | build `.deb`, push to a personal Kali/Parrot repo (or GitHub Packages) | `metasploit-gui_1.0-1_all.deb`, `dsc`, `changes` |
| **Phase 9 – Documentation & i18n** | user guide, tooltip help, locale YAML files for future translations | `docs/user_guide.md`, `api_reference.md`, `LICENSE`, `icons` |
| **Phase 10 – Testing & CI** | minitest/Cucumber scenarios, automated lint (`rubocop`, `bundle audit`) | `.github/workflows/ci.yml` |

## 2. End‑to‑End Architecture (Mermaid diagram)

```mermaid
%%{init: {'theme':'base', 'themeVariables': { 'primaryColor': '#0d6efd', 'primaryContentColor': '#fff', 'lineColor': '#555', 'bgColor': '#fff', 'fontFamily': 'sans-serif' } }}%
graph TD
    subgraph UI ["GUI Desktop (Kali/Parrot)"]
        direction TB
        WINDOW[Main Window]
        CONSOLE[Console Pane]
        TREE[Module Browser]
        FORMS[Option Forms]
        JOBS[Job Monitor]
        PROFILES[Profile Manager]
        UPDATE[Update Checker]
    end
    subgraph BRIDGES ["Language Bridges / Runtimes"]
        direction TB
        RUBY[Ruby 3+]\n(msfcore, PTY, Gems)
        PYTHON[Python 3]\n(subprocess, pexpect)
        NODE[Node.js]\n(child_process)
        C[C / C++]\n(compiled helpers, libpcap)
        JS[JavaScript]\n(Node‑Webkit, Electron)
    end
    subgraph MSF ["Metasploit Framework"]
        direction TB
        MSFCORE[msfcore (Ruby)]
        MSFCLI[msfconsole binary]
        DB[PostgreSQL (optional)]
        GEM[Ruby Gems]\n(gtk3, qtruby, sqlite3)
    end
    subgraph ENUM ["Enumeration"]
        direction TB
        ENUM_RUBY[Ruby scripts]\n(host discovery, version fingerprint)
        ENUM_PY[Python scripts]\n(nmap‑parser, smbclient)
        ENUM_C[C tools]\n(arp‑scan, p0f)
    end
    subgraph PREP ["Preparation"]
        direction TB
        PREP_RUBY[Ruby mixins]\n(payload generation, NDU)
        PREP_PY[Python libs]\n(impacket, exploit‑builder)
        PREP_C[C binaries]\n(buffer overflow fuzzers)
    end
    subgraph EXPLOIT ["Exploitation"]
        direction TB
        EXP_RUBY[MSF Exploit Modules]\n(Windows, Linux, Web)
        EXP_PY[Python exploit kits]\n(pwntools)
        EXP_JS[Node exploit scripts]\n(Metasploit‑REST API)
        EXP_C[Shellcode / Assembly]\n(compiled payloads)
    end
    subgraph PREX ["Privilege Escalation"]
        direction TB
        PREX_RUBY[Ruby post‑ex modules]\n(local‑exploit, kernel‑check)
        PREX_PY[Python scripts]\n(sudo‑hijack, capability abuse)
        PREX_C[Compiled binaries]\n(set‑uid helpers, kernel exploits)
    end
    subgraph POST ["Post‑Exploitation / Persistence"]
        direction TB
        POST_RUBY[MSF Auxiliary & Post]\n(shell, migrate, hash‑dump)
        POST_PY[Python C2 frameworks]\n(Covenant, Sliver)
        POST_C[Native payloads]\n(agents, rootkits)
    end
    subgraph PLUG ["Plugins & Scripts"]
        direction TB
        PLUG_Ruby[Ruby plugins]\n(ext msfconsole, custom commands)
        PLUG_Python[Python plugins]\n(automation, reporting)
        PLUG_JS[Node plugins]\n(web‑based UI addons)
    end
    subgraph DOCS ["Documentation & Assets"]
        direction TB
        README[README.md]
        USER_GUIDE[User Guide (markdown)]
        API_REF[API Reference]
        LICENSE[LICENSE]
        ICONS[App icons, splash screens]
    end
    WINDOW --> CONSOLE
    WINDOW --> TREE
    WINDOW --> FORMS
    WINDOW --> JOBS
    WINDOW --> PROFILES
    WINDOW --> UPDATE
    CONSOLE -->|PTY I/O| RUBY
    CONSOLE <--|commands| MSFCLI
    TREE -->|module selection| MSFCORE
    FORMS -->|option updates| MSFCORE
    JOBS -->|job status| MSFCORE
    PROFILES -->|load/save YAML| RUBY
    UPDATE -->|check version| MSFCLI
    RUBY --> MSFCORE
    PYTHON -->|script invocation| MSFCLI
    NODE -->|REST API calls| MSFCLI
    C -->|compiled payloads| MSFCLI
    JS -->|browser‑based UI| RUBY
    ENUM_RUBY --> RUBY
    ENUM_PY --> PYTHON
    ENUM_C --> C
    PREP_RUBY --> RUBY
    PREP_PY --> PYTHON
    PREP_C --> C
    EXP_RUBY --> MSFCORE
    EXP_PY --> PYTHON
    EXP_JS --> NODE
    EXP_C --> C
    PREX_RUBY --> RUBY
    PREX_PY --> PYTHON
    PREX_C --> C
    POST_RUBY --> MSFCORE
    POST_PY --> PYTHON
    POST_C --> C
    PLUG_Ruby --> RUBY
    PLUG_Python --> PYTHON
    PLUG_JS --> NODE
    DOCS -->|readme & guides| WINDOW
