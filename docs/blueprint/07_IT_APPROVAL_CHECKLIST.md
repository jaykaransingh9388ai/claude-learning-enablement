# 7. IT Approval Checklist: organisation-owned laptop and independent infrastructure

> Part of the Claude Learning Hub feasibility package. Labels and status values are explained in
> `00_INDEX.md` §2.
>
> **No organisational permission is assumed.** Nothing in this document has been approved by any
> organisational function.
>
> **[Stated]** The project uses no organisational database, official email ID, organisational
> network, internal data or working hours. The only possible organisational contact is the use of an
> **organisation-owned laptop**.

## 1. Independent versus organisation-owned infrastructure

| Component | Owner | Organisational approval needed? | Classification |
|---|---|---|---|
| GitHub account and repository | You (personal) [Stated] | No, unless accessed from the organisation laptop (§3) | In place |
| Netlify site | You (personal) | No (same condition) | In place |
| Supabase projects (Development, Production) | You (personal) | No (same condition) | In place |
| AI tools (Claude, image and voice tools) | Personal subscriptions [Stated] | No (same condition) | In place |
| Domain, SMTP, video platform | You (to be bought) | No | Before launch |
| Email used for accounts | Personal [Stated] | — | In place |
| Network | Personal or home connection [Stated] | No. Must stay off the organisational network and VPN | In place (keep) |
| Working time | Personal time [Stated] | Possibly, under outside-activity or moonlighting policies (§2) | Before launch: check |
| **Laptop** | **Organisation** [Stated "may"] | **Yes: see §2–§3** | **Before launch: resolve** |
| Organisational SSO, data, systems, branding, official deployment | Organisation | — | **N/A now** (out of scope) |

## 2. Remaining considerations from using an organisation-owned laptop

| # | Consideration | Why it matters | Classification |
|---|---|---|---|
| C1 | **Acceptable-use policy:** many organisations limit personal use of company devices, the installation of software, and access to cloud services | A personal project on a company device may breach policy even if no company data is involved | Before launch: read the policy |
| C2 | **IP assignment in the employment contract:** some contracts assign to the employer inventions or works created "using company resources", or related to the company's business, regardless of hours | This could affect who owns the code and content (`06` L-02) | **Before launch: Legal / HR** |
| C3 | **Outside-activity, conflict-of-interest or moonlighting rules:** a public course, especially on a topic related to your job, may need disclosure or approval | Disciplinary or reputational risk | Before launch: check; disclose if required |
| C4 | **Monitoring and inspection:** company devices are often managed (MDM), monitored, and may inspect encrypted traffic or log keystrokes | **Your personal passwords, tokens and project secrets typed or stored on the device may be visible to the organisation**, or kept in backups | Before launch |
| C5 | **Data residue:** downloads, browser caches, git clones, `.env` files and database backups saved locally stay on a device you don't own and must return | Loss of control of project secrets and learner data | Before launch |
| C6 | **Software installation:** Node.js, git, Docker, psql, Python or AI desktop apps may need IT approval or be blocked | Policy breach; unmanaged software risk to the organisation | Before launch (or avoid: §4) |
| C7 | **Browser profiles and sync:** signing a personal browser profile into a company device can sync company data into personal accounts, or the reverse | Data mixing in both directions | Before launch |
| C8 | **Device return or loss:** if the laptop is reimaged, returned or lost, project access and local files go with it | Continuity and confidentiality | Before launch |
| C9 | **Perception:** a public site that names your employer, or is built visibly on company equipment, could be seen as an official initiative | Brand and reputation | Before launch (no organisational names) |

## 3. Approvals and clarifications by function

Only needed **if** the organisation-owned laptop is used for any project activity. Ask in writing and
keep the answers.

### 3.1 IT Infrastructure

| # | Question | Classification |
|---|---|---|
| I-1 | May the device be used for personal, non-work projects outside working hours? | Before launch |
| I-2 | May I install: a browser-only setup (none), or Node.js, git, Docker, PostgreSQL client tools, Python, a code editor? | Before launch (or N/A if browser-only, §4) |
| I-3 | May I use the device on my personal home network for personal accounts? Is the VPN mandatory at all times? | Before launch |
| I-4 | Is storing personal project files on the device allowed, and are they included in corporate backups? | Before launch |

### 3.2 IT Security / Cybersecurity

| # | Question | Classification |
|---|---|---|
| S-1 | Is access to GitHub, Netlify, Supabase and AI platforms (Claude, image and voice tools) permitted from the device for personal accounts? | Before launch |
| S-2 | Is traffic monitored or TLS-inspected, and are credentials entered on the device logged? (Decides whether personal secrets may be used on it at all) | Before launch |
| S-3 | Are personal password managers or authenticator apps allowed on the device? | Before launch |
| S-4 | Any restrictions on uploading files from the device to external cloud services? | Before launch |

### 3.3 Information Security / Data Privacy

| # | Question | Classification |
|---|---|---|
| P-1 | Confirm that no organisational data, including examples, screenshots and templates, may be used in the project. Expected answer: none will be | Before launch (confirm) |
| P-2 | Do any rules apply to personal processing of third-party personal data (learner data) on a company device? (Recommended answer: avoid it entirely, §4) | Before launch |
| P-3 | Data-transfer rules for downloads and uploads between the device and personal cloud accounts | Before launch |

### 3.4 Legal / Compliance

| # | Question | Classification |
|---|---|---|
| G-1 | Does any IP clause give the organisation rights in a personal project created on the device (L-02)? | **Before launch (High)** |
| G-2 | Is outside-activity or conflict-of-interest disclosure required for a free public course on AI tools? | Before launch |
| G-3 | Are there restrictions on public publishing (social media, websites) by employees on topics related to their work? | Before launch |
| G-4 | May I describe my job title or employer in an author bio? (Recommended: no) | Before launch |

### 3.5 Reporting Manager / business sponsor

| # | Item | Classification |
|---|---|---|
| M-1 | Inform them, or seek agreement, as your policy on outside activities requires | Before launch (if required) |
| M-2 | Confirm the project is personal and is **not** an organisational initiative, sponsorship or endorsement | Before launch (if required) |
| M-3 | Organisational sponsorship, funding, branding or internal rollout | **N/A now** (out of scope) |

## 4. Recommended way to avoid most of these items [Recommendation]

1. **Best:** do all project work on a **personal device**. Then §3.1–§3.3 become N/A. §3.4
   (contract, IP and disclosure) still applies in principle, but the risk is much lower.
2. **If only the organisation laptop is available:**
   - get written answers to §3 first;
   - work browser-only, through the vendors' web consoles and a cloud development environment
     (such as the cloud session used for this repository), so nothing is installed and no project
     files are stored locally;
   - use a separate browser profile with no sync;
   - never store the service-role key, the database password, backups or learner data on the
     device;
   - sign out after each session;
   - keep project work outside working hours, off the VPN, and on your own network.
3. **Never:**
   - use organisational email, accounts, network, data, templates or branding;
   - use organisational AI tool licences for the project;
   - upload organisational information to any external tool.

## 5. Status summary

| Item | Classification |
|---|---|
| Independent accounts, network and email [Stated] | In place |
| Written answers to §3 (if the organisation laptop is used) | **Before launch** |
| Employment-contract IP and outside-activity check | **Before launch** |
| Move project work to a personal device | Enhancement (strongly recommended) |
| Organisational integration, branding, data, official deployment | N/A now |
