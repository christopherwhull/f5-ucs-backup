# Infrastructure Cross-Team Coordination Guide
## Load Balancer & Firewall Teams + Application & Server Teams

**Version:** 1.0  
**Last Updated:** 2026-12-18  
**Classification:** Internal - Infrastructure Operations

---

## TABLE OF CONTENTS

1. [Cross-Team Communication Protocols](#1-cross-team-communication-protocols)
2. [Change Management & Coordination](#2-change-management--coordination)
3. [Configuration Handoff & Documentation](#3-configuration-handoff--documentation)
4. [Performance & Monitoring Collaboration](#4-performance--monitoring-collaboration)
5. [Incident Response Procedures](#5-incident-response-procedures)
6. [Security & Compliance Coordination](#6-security--compliance-coordination)
7. [Operational Procedures & Checklists](#7-operational-procedures--checklists)
8. [Example Workflows & Templates](#8-example-workflows--templates)
9. [Conflict Resolution & Escalation](#9-conflict-resolution--escalation)
10. [Best Practices & Lessons Learned](#10-best-practices--lessons-learned)

---

## 1. CROSS-TEAM COMMUNICATION PROTOCOLS

### 1.1 Team Structures & Contacts

**Load Balancer & Firewall Team:**
- Load Balancer Engineer (Primary Contact)
- Load Balancer Operations Lead
- Firewall Administrator
- Security Operations Center (SOC) Lead

**Application & Server Team:**
- Application Architect/Lead
- Server Operations Lead
- Database Administrator (if applicable)
- Application Support Engineer

**Escalation Contacts:**
- Infrastructure Manager (reports from both teams)
- Change Advisory Board (CAB) Chair
- Incident Commander (during outages)

### 1.2 Escalation Paths

**Tier 1 - Routine Coordination:**
- LB Engineer ↔ App Developer
- Firewall Admin ↔ App Support
- Topic: Configuration questions, minor changes, documentation requests
- Response Time: 4 hours

**Tier 2 - Cross-Team Issues:**
- LB Operations Lead ↔ App Operations Lead
- Topic: Performance degradation, change conflicts, resource requests
- Response Time: 2 hours
- Escalate if: Issue affects SLA, requires change approval, blocks other teams

**Tier 3 - Management Escalation:**
- Infrastructure Manager ↔ Stakeholder Managers
- Topic: Budget disputes, timeline conflicts, strategic decisions
- Response Time: 1 hour
- Escalate if: Multiple teams blocked, executive visibility needed, security risk

### 1.3 Incident Communication Procedures

#### Severity Levels & Response

| Severity | Definition | Initial Contact | Update Frequency | Escalation Gate |
|----------|-----------|-----------------|------------------|-----------------|
| **CRITICAL** | Full service down, all users affected, data loss risk | Immediate (phone + chat) | Every 5 minutes | To Incident Commander immediately |
| **HIGH** | Partial service down, major degradation, some users affected | Within 15 min | Every 15 minutes | To Operations Lead within 30 min |
| **MEDIUM** | Single feature down, workaround available, limited impact | Within 1 hour | Every 30 minutes | To LB/App Lead within 2 hours |
| **LOW** | Minor issue, no production impact, cosmetic problem | Via ticket | Daily | Via ticket system |

#### Critical Incident Protocol (Severity: CRITICAL)

```
T+0:00  Discover incident
        → Declare CRITICAL on team Slack channel
        → Notify Incident Commander (IC) via phone + email
        → LB team: Begin diagnostics, check LB/firewall logs
        → App team: Begin app diagnostics, check for recent changes

T+0:05  First status update
        → IC activates war room (video conference + bridge line)
        → Each team reports: status, root cause hypothesis, actions taken
        → LB team lead joins war room
        → App team lead joins war room

T+0:10  War room established
        → IC establishes communication protocol
        → LB diagnostics report: LB metrics, pool status, rule blocks
        → App diagnostics report: app errors, database connection status
        → Firewall team: Check for any recent rule changes

T+0:15  Root cause discussion
        → LB team: "Traffic pattern normal? Pool members healthy?"
        → App team: "Application errors? Database locked?"
        → Firewall team: "Any blocked connections? Recent changes?"
        → IC coordinates: "Who owns fix for each root cause?"

T+0:30  First remediation action
        → If LB issue: Failover, restart pool, adjust health checks
        → If App issue: Restart service, rollback recent change
        → If Firewall issue: Temporarily allow traffic, escalate to change board
        → IC documents action and timeline

T+0:60  Status update to executives
        → IC sends 2-minute summary to management
        → Include: Current status, root cause (preliminary), ETA to resolution

T+2:00  Continue updates every 15 minutes until RESOLVED

T+end   Incident resolved
        → IC announces: service restored, monitoring verified
        → Each team confirms functionality in their domain
        → Incident post-mortem scheduled within 24 hours
```

#### Update Format for War Room

**[HH:MM] [TEAM] - [STATUS]**

```
[14:32] [LB TEAM] - Pool members healthy. HTTP 500s returned from backend. 
         Restarting app services now. ETA 2 minutes.

[14:34] [APP TEAM] - Restarting web tier. Database query times normal. 
         No recent deployments. Investigating async job processor.

[14:35] [FIREWALL] - No blocked connections. No recent rule changes.
         All traffic patterns normal.

[14:36] [IC] - LB team: restart in progress? APP team: check async jobs?
         Next update: [14:41]
```

### 1.4 Handoff Procedures

#### Shift Change Handoff (End of Shift)

**Timing:** 15 minutes before shift end

**Outgoing Team Sends to Incoming Team:**

1. **Operational Status Email**
   - Any ongoing incidents (severity, timeline)
   - Any deployment in progress (what, ETA)
   - Any pending configuration changes awaiting approval
   - System health metrics (% utilization, error rates)
   - Any team member unavailability that affects coverage

2. **Handoff Meeting (if incidents active)**
   - 10-minute video call with both teams present
   - Current incident status and diagnostics performed
   - What incoming team should monitor
   - Escalation contacts for night shift

3. **Documentation Update**
   - Outgoing team updates shared incident log
   - Incoming team reads incident log and signs off "understood"
   - Any critical alerts configured for night shift monitoring

**Example Handoff Email:**

```
SHIFT HANDOFF - 2026-12-18 17:00 UTC
From: Day Team (LB/App)
To: Night Team (LB/App)

CRITICAL ITEMS:
- POST-INCIDENT: SharePoint LB pool had 15-minute outage 14:00-14:15 UTC
  Root cause: Health check timeout due to server reboot
  Status: RESOLVED, monitoring enhanced
  
ACTIVE DEPLOYMENTS:
- Citrix VDI firewall rules: Approved, staging now
  Deployment window: 22:00-23:00 UTC tonight (you'll handle)
  Rollback: Reverse firewall rules + restart Citrix VDI agents

PENDING APPROVALS:
- IP whitelist update for Pondurance PEN testing (waiting CAB)

SYSTEM HEALTH:
- LB CPU: 42% (normal)
- LB Memory: 58% (normal)
- App servers: 2/8 degraded (non-critical service)
- Error rates: 0.2% (within SLA)

INCOMING TEAM: Call day lead if [incident resurfaces / deployment fails]
Contact: [Day Lead] +1-555-0123 until 18:00, then [Night Lead]
```

#### Overnight Support (24-hour Coverage)

- **Night Shift Only:** Escalation path goes directly to on-call manager (not full team)
- **Minimal Approvals:** Emergency approvals from on-call CAB chair only
- **Morning Handoff:** Night shift documents all actions taken in central log
- **Day Shift Review:** First 30 minutes of day shift = review of overnight changes

---

## 2. CHANGE MANAGEMENT & COORDINATION

### 2.1 Change Request Workflow

#### Standard Change Timeline

```
Day 1 (Mon)   → Change request submitted
Day 2 (Tue)   → CAB pre-review (validity check)
Day 3 (Wed)   → LB/App teams provide impact assessment
Day 4 (Thu)   → CAB approval meeting
Day 5+ (Fri+) → Deployment window (after approval)
```

#### Change Approval Matrix

| Change Type | LB Approval | Firewall Approval | App Approval | Security Approval | Deployment Timeline |
|-------------|-------------|-------------------|--------------|-------------------|-------------------|
| **Firewall rule add** | ✓ (inform) | ✓ (approve) | ✓ (inform) | ✓ (approve) | 5 business days |
| **LB pool modification** | ✓ (approve) | ✓ (inform) | ✓ (approve) | - | 3 business days |
| **App endpoint add** | ✓ (approve) | ✓ (approve) | ✓ (approve) | - | 3 business days |
| **Certificate update** | ✓ (approve) | ✓ (inform) | - | ✓ (approve) | 2 business days |
| **Emergency rule (security threat)** | ✓ (inform) | ✓ (approve) | ✓ (inform) | ✓ (approve) | 1 hour |
| **Performance tuning** | ✓ (approve) | - | ✓ (approve) | - | 2 business days |

### 2.2 Change Request Template

```
CHANGE REQUEST: [CHG-XXXX]
Submitted By: [Name] - [Team]
Submitted Date: YYYY-MM-DD
Requested Deployment Date: YYYY-MM-DD HH:MM UTC

CHANGE SUMMARY:
[Brief description of what's changing]

BUSINESS JUSTIFICATION:
[Why this change is needed]

TECHNICAL DETAILS:
1. Configuration changes:
   [What specifically changes]

2. Affected systems:
   - Load Balancer: [Y/N - which]
   - Firewall: [Y/N - which]
   - Applications: [Y/N - which]
   - Databases: [Y/N - which]

3. Impact assessment:
   - User impact: [None / X users for Y minutes]
   - SLA impact: [Risk level]
   - Rollback complexity: [Simple / Moderate / Complex]

TESTING PERFORMED:
- Environment: [Dev / Staging]
- Tests: [Specific tests run]
- Results: [Pass/Fail details]
- LB team verification: [Date/Time]
- App team verification: [Date/Time]

ROLLBACK PLAN:
[Step-by-step rollback procedure]

COMMUNICATIONS:
- User notification: [Yes/No - when]
- Support team briefing: [Yes/No - when]

APPROVALS:
- LB Engineer: ☐ [Name] Date: __
- Firewall Admin: ☐ [Name] Date: __
- App Lead: ☐ [Name] Date: __
- Security: ☐ [Name] Date: __
- CAB Chair: ☐ [Name] Date: __
```

### 2.3 App Team Notifying LB/Firewall of App Changes

**When:** Before deployment to production

**What LB/Firewall Need to Know:**

```
NEW APPLICATION DEPLOYMENT: [App Name]
Notification from: [App Team]
Deployment window: YYYY-MM-DD HH:MM-HH:MM UTC

REQUIRED LB CONFIGURATION:
- Virtual server name: [Name]
- Listening ports: [List]
- Protocols: [HTTP/HTTPS/TCP/UDP]
- SSL certificate: [CN / required new cert]
- Health check requirements:
  * Type: [HTTP GET / TCP / Custom]
  * Endpoint: [/health, /status, etc]
  * Interval: [seconds]
  * Timeout: [seconds]
  * Healthy threshold: [X consecutive checks]
  * Unhealthy threshold: [X consecutive checks]
- Pool members (backend servers):
  * Server 1: [IP:Port]
  * Server 2: [IP:Port]
  * [Add all servers]
- Load balancing algorithm: [Round-robin / Least connections / etc]
- Session persistence: [Yes/No - if yes, which method]
- Session timeout: [X seconds]

REQUIRED FIREWALL CONFIGURATION:
- Source IPs allowed: [Ranges or "Any"]
- Destination IPs: [LB VIP addresses]
- Ports: [List]
- Protocols: [TCP/UDP/ICMP]
- Rules should allow: [Incoming client traffic AND outgoing backend traffic]

PERFORMANCE EXPECTATIONS:
- Expected concurrent connections: [X]
- Expected throughput: [X Mbps]
- Peak traffic time: [HH:MM UTC]
- Expected response time: [X ms]

NEW PORTS/PROTOCOLS:
- If new ports needed, provide justification
- Firewall team must white-list these before deployment

DEPENDENCIES:
- Certificates required: [List and expiration dates]
- DNS changes: [If any]
- Database connectivity: [If needed from LB perspective]

ROLLBACK PLAN:
- Application rollback procedure: [Steps]
- LB team action if app fails: [What to do]
- Communication during failure: [Who to notify, escalation]
```

### 2.4 LB/Firewall Team Notifying App of Network Changes

**When:** Before deploying network/firewall changes that affect application connectivity

**What App Team Needs to Know:**

```
NETWORK CONFIGURATION CHANGE NOTIFICATION
From: LB/Firewall Team
Change ID: [CHG-XXXX]
Implementation date: YYYY-MM-DD HH:MM-HH:MM UTC

FIREWALL RULE CHANGES:
- Rules being added: [Describe each]
- Rules being removed: [Describe each]
- Rules being modified: [Describe modifications]
- Impact: [Application may see new connections allowed / some traffic blocked]

IP CHANGES:
- LB VIP address changes: [Old IP → New IP]
- Backend network changes: [Subnet changes, gateway changes]
- DNS updates needed: [Update application config to new IPs]
- Application config changes required: [What needs updating]

CERTIFICATE CHANGES:
- Certificates expiring: [Dates]
- New certificates required: [When]
- Installation location: [Where on app servers]
- Installation procedure: [Steps]
- Application restart required: [Yes/No, when]

PERFORMANCE TUNING:
- LB health check changes: [What's changing]
- Connection timeouts: [New values]
- Impact on application: [May see more/fewer health check requests]

ROLLBACK PLAN (if network change fails):
- LB team will: [Specific actions]
- App team should: [Be ready to rollback app if needed]
- Trigger for rollback: [What indicates failure]

TESTING RESULTS:
- Lab testing completed: [Date/Results]
- Staging environment validation: [Date/Results]
- Expected outcome: [What should happen]

REQUIRED APP ACTIONS:
1. [Specific action needed]
2. [Specific action needed]
3. [Specific action needed]

COMMUNICATION PLAN:
- Maintenance window announced: [When/to whom]
- During implementation: [Who will update app team on progress]
- Post-implementation verification: [App team testing required]
```

### 2.5 Testing Coordination Before Production

**Before Any Production Deployment:**

#### Phase 1: Lab Testing (LB Team)
- Isolated test environment (not production)
- Test all configuration changes
- Test failover scenarios
- Document results, any issues found

#### Phase 2: LB-to-App Integration Testing (Both Teams)
- **Schedule:** Dedicated time, both teams present (video call)
- **What LB tests:** Health checks, connection handling, failover
- **What App tests:** Response to LB requests, session handling
- **Test cases:**
  - Normal traffic flow
  - Single server failure (verify failover to other servers)
  - LB failover (verify passive node takeover)
  - SSL/TLS handshake
  - Session persistence (verify sticky sessions work)
  - Connection timeout scenarios

#### Phase 3: Staging Deployment
- Deploy to staging environment (non-production, production-like)
- Both teams run full test suite
- Load testing tool simulates production traffic
- Monitor for 24 hours for any issues

#### Phase 4: Production Rollout
- Maintenance window scheduled
- Deployment plan documented
- Both teams on call during maintenance
- Verification tests run immediately post-deployment

---

## 3. CONFIGURATION HANDOFF & DOCUMENTATION

### 3.1 Standard Configuration Documentation Format

**LB Configuration Document:**

```
LOAD BALANCER CONFIGURATION: [Virtual Server Name]
Created: YYYY-MM-DD
Last Modified: YYYY-MM-DD
Owner Team: [LB Team]
Backup Owner: [Name]

PURPOSE:
[What this VIP/pool does]

VIRTUAL SERVER CONFIGURATION:
- Name: [VS Name]
- IP Address: [VIP]
- Port: [Port]
- Protocol: [HTTP/HTTPS/TCP]
- SSL Profile: [If HTTPS]
- Certificate: [CN, expiration date]

POOL CONFIGURATION:
- Pool Name: [Name]
- Load balancing method: [Round-robin / Least connections]
- Health check: 
  * Type: [HTTP GET / TCP / Custom]
  * Destination: [/health]
  * Interval: [30 seconds]
  * Timeout: [5 seconds]
  * Healthy threshold: [2]
  * Unhealthy threshold: [3]

POOL MEMBERS:
| Server Name | IP | Port | Status | Added Date | Purpose |
|---|---|---|---|---|---|
| APP-PROD-01 | 10.1.1.10 | 8080 | Active | 2026-01-15 | Primary |
| APP-PROD-02 | 10.1.1.11 | 8080 | Active | 2026-01-15 | Failover |

CONNECTION SETTINGS:
- Idle timeout: [300 seconds]
- TCP reset-on-timeout: [Enabled]
- One-way close: [Enabled]
- Session persistence: [Cookie-based, name: "JSESSIONID"]
- Persistence timeout: [3600 seconds]

LOGGING & MONITORING:
- Access logging: [Enabled]
- Error logging: [Enabled]
- Alert rules: [List any custom alerts]

DEPENDENCIES:
- DNS records: [List]
- Firewall rules: [Reference CAB change IDs]
- Certificates: [Expiration dates]

CHANGE HISTORY:
| Date | Change | Reason | Approved By |
|---|---|---|---|
| 2026-01-15 | Initial config | App deployment | CAB-001 |
| 2026-02-20 | Added APP-PROD-02 | High availability | CAB-010 |

RELATED DOCUMENTATION:
- Application team contact: [Name, email]
- Change requests: [Links to relevant CHGs]
- Troubleshooting guide: [Link]
```

**Firewall Rule Documentation:**

```
FIREWALL RULE INVENTORY: [Rule Purpose]
Created: YYYY-MM-DD
Owner Team: [Firewall Team]
Review Frequency: [Annually / Semi-annually]

RULE PURPOSE:
[What traffic this rule allows/denies and why]

BUSINESS JUSTIFICATION:
[Why this rule is necessary for business operations]

TECHNICAL DETAILS:
- Source IP/Network: [CIDR range or specific IP]
- Destination IP/Network: [CIDR range or VIP]
- Ports: [List or range]
- Protocol: [TCP/UDP/ICMP/All]
- Action: [Allow/Deny/Log]
- State: [Stateful/Stateless]
- Direction: [Inbound/Outbound/Bidirectional]

CHANGE CONTROL:
- Change request: [CHG-XXXX]
- CAB approval date: [YYYY-MM-DD]
- Deployment date: [YYYY-MM-DD]
- Last reviewed: [YYYY-MM-DD]

OWNER INFORMATION:
- Firewall admin: [Name, email]
- Approving security manager: [Name, email]
- Application team contact: [Name, email]

ALERT/MONITORING:
- Logging enabled: [Yes/No]
- Alert on rule violations: [Yes/No]
- Escalation procedure: [What happens if rule hits X times]

REVIEW RECORD:
| Review Date | Reviewer | Status | Notes |
|---|---|---|---|
| 2026-06-15 | Security Mgr | Approved | Still necessary |
| 2026-12-18 | Security Mgr | Approved | Plan renewal 2027-Q2 |

RELATED RULES:
- Complementary rules: [List]
- Dependent rules: [List]
```

### 3.2 Health Check Configuration Requirements

**What App Teams Must Support:**

```
HEALTH CHECK REQUIREMENTS FOR LOAD BALANCER
To: Application Team
From: LB Team

APPLICATION MUST PROVIDE:
1. Health check endpoint (HTTP GET preferred)
   - Endpoint URL: [/health, /status, /ping]
   - Response code: 200 (or specify expected code)
   - Response time: < 2 seconds
   - Availability: 24/7 (even during app maintenance if possible)
   
2. Response format (simple, plain text preferred)
   - Example: "OK" or "UP"
   - Do not require authentication (or provide bypass)
   - Do not require cookies or session state
   
3. Response logic:
   - Return 200 if application is healthy
   - Return 5xx (500/503) if application has issues
   - If database unavailable: return 503
   - If disk space critical: return 503
   - If memory critical: return 503
   
4. Performance guarantees:
   - Response within 1 second normally
   - Response within 3 seconds even under load
   - Never queue health check requests
   - Process health check requests BEFORE application requests (if needed)

EXAMPLE HEALTH CHECK ENDPOINT:

GET /health

Expected response (200 OK):
{
  "status": "UP",
  "timestamp": "2026-12-18T14:32:00Z",
  "checks": {
    "database": "UP",
    "cache": "UP"
  }
}

Error response (503 Service Unavailable):
{
  "status": "DOWN",
  "reason": "Database connection lost"
}

LB CONFIGURATION FOR THIS HEALTH CHECK:
- Protocol: HTTP
- Path: /health
- Port: 8080
- Interval: 30 seconds
- Timeout: 5 seconds
- Healthy threshold: 2 consecutive successful checks
- Unhealthy threshold: 3 consecutive failed checks
```

### 3.3 Change Tracking & Version Control

**Central Configuration Change Log:**

```
CONFIGURATION CHANGE LOG
Maintained By: Infrastructure Team
Last Updated: YYYY-MM-DD

Format: [Date] [Team] [System] [Change] [CAB #] [Status]

2026-12-18 | LB Team | F5-Primary | Added SharePoint pool member | CAB-052 | DEPLOYED
2026-12-15 | Firewall | USAD-FW-01 | Whitelist Pondurance PEN IPs | CAB-048 | PENDING
2026-12-10 | LB Team | F5-Primary | Updated SSL cert (expires 2027-01-15) | CAB-045 | DEPLOYED
2026-12-08 | App Team | Citrix | Deployed VDI health check endpoint | n/a | COMPLETED
2026-12-05 | Firewall | USAD-FW-01 | Emergency rule: Block malicious traffic | SEC-INCIDENT-123 | DEPLOYED

VERSION CONTROL FOR CONFIGURATIONS:
- Git repo: /infrastructure/configs/
- Branches: 
  * main (production)
  * staging (pre-production testing)
  * feature/* (pending changes)
  
- Commit format:
  [CAB-XXXX] [Component] [Change description]
  
  Example:
  [CAB-052] F5-Primary: Add SharePoint pool member (APP-PROD-02)
  
  Co-Authored-By: Infrastructure Team
  
- Each change must have:
  * CAB approval reference
  * Brief description
  * Affected systems
  * Deployment date
```

---

## 4. PERFORMANCE & MONITORING COLLABORATION

### 4.1 Metrics Owned by Each Team

**LB Team Owns & Reports:**
- LB CPU utilization (%, trigger: >75%)
- LB memory utilization (%, trigger: >80%)
- LB network throughput (Mbps, trigger: >80% of line rate)
- Pool member availability (% healthy, trigger: <100%)
- Connection count per pool
- Failover events (number, timestamp)
- Health check failure rate (%)
- SSL/TLS handshake errors (count per hour)
- Request latency at LB (p50, p95, p99)

**App Team Owns & Reports:**
- Application CPU utilization (%, trigger: >80%)
- Application memory utilization (%, trigger: >85%)
- Database query response time (ms, trigger: >500ms)
- Database connection pool exhaustion (% available, trigger: <10%)
- Application error rate (%, trigger: >0.5%)
- Request processing time (ms)
- Background job queue depth
- Disk I/O latency (ms, trigger: >50ms)

**Firewall Team Owns & Reports:**
- Firewall CPU utilization (%, trigger: >75%)
- Firewall memory utilization (%, trigger: >80%)
- Firewall throughput (Mbps, trigger: >80% of line rate)
- Dropped packet count (rate)
- Rule violations/blocks (count per hour)
- DDoS attack detection rate
- Connection state table utilization (%, trigger: >80%)

### 4.2 Shared Dashboard Requirements

**All Teams View Shared Dashboard Showing:**

```
SHARED INFRASTRUCTURE HEALTH DASHBOARD

[Status: HEALTHY / DEGRADED / CRITICAL]
Last updated: 2026-12-18 14:35 UTC

LOAD BALANCER TIER:
- VIP: 192.0.2.100 (SharePoint)
  * Status: UP ✓
  * Pool: 2/2 members healthy
  * Connections: 1,250 active
  * Request latency: 45ms (p95)
  * Throughput: 250 Mbps
  * Health check success rate: 99.9%

FIREWALL TIER:
- USAD-FW-01
  * Status: UP ✓
  * CPU: 35%
  * Throughput: 500 Mbps (↑12% from yesterday)
  * Active rules: 245
  * Blocked packets/hour: 1,200 (normal)
  * DDoS detected: No

APPLICATION TIER:
- SharePoint Farm
  * Status: UP ✓
  * App servers: 4/4 healthy
  * Request processing: 125ms (p95)
  * Error rate: 0.1% ✓
  * Database query time: 45ms (p95)
  * Disk free: 65%

ALERTS ACTIVE:
- [MEDIUM] Firewall CPU trending up (35% → 42% over 4 hours)
  Assigned to: Firewall Team
  
- [LOW] Database query time slight increase (40ms → 45ms)
  Assigned to: App Team

LAST 24 HOURS EVENTS:
- 14:00 UTC: Firewall rule update (rule #245) - DEPLOYED
- 13:45 UTC: LB health check endpoint updated - OK
- 10:30 UTC: Database backup completed - OK
```

### 4.3 Performance Baseline Comparisons

**When Deploying Changes: Pre/Post Comparison Required**

```
PERFORMANCE CHANGE VALIDATION
Change: [Add new pool member to SharePoint LB]
Deployment date: 2026-12-18
Deployment window: 14:00-14:15 UTC

BASELINE (Before change, 2026-12-18 13:00-13:55):
- Requests/sec: 450
- Request latency p50: 25ms
- Request latency p95: 65ms
- Request latency p99: 150ms
- Server CPU avg: 45%
- Server memory avg: 62%
- Error rate: 0.08%
- Pool members: 1 (100% healthy)

CHANGE DEPLOYED:
- Added pool member: APP-PROD-02 (10.1.1.11:8080)
- Changed load balancing: Round-robin to Least connections

POST-DEPLOYMENT (2026-12-18 14:00-14:55):
- Requests/sec: 450 (no change ✓)
- Request latency p50: 22ms (↓3ms, improvement ✓)
- Request latency p95: 55ms (↓10ms, improvement ✓)
- Request latency p99: 140ms (↓10ms, improvement ✓)
- Server CPU avg: 32% (↓13%, improved distribution ✓)
- Server memory avg: 59% (↓3%, slight improvement ✓)
- Error rate: 0.08% (no change ✓)
- Pool members: 2 (100% healthy ✓)

VALIDATION RESULT: ✓ PASS
- All performance metrics equal or improved
- No increase in error rate
- Change deployed successfully
- LB and App teams signed off

Signed by:
- LB Engineer: _____________ Date: 2026-12-18
- App Lead: _____________ Date: 2026-12-18
```

### 4.4 Alerting Thresholds Coordination

**Before Setting Alerts: Coordination Meeting Between Teams**

```
ALERTING THRESHOLDS COORDINATION
Meeting date: 2026-12-18
Attendees: LB Engineer, App Lead, Ops Manager

GOAL: Set thresholds that catch real problems without alert fatigue

LB CPU UTILIZATION:
- Warning (Yellow): 65%
  Reason: Above this, trending to critical soon
  Action: Review traffic patterns, consider failover
  
- Critical (Red): 75%
  Reason: Risk of performance degradation
  Action: Immediate escalation, consider failover to standby
  
- Comment from App team: "We've seen LB CPU spike to 70% when we deploy.
  Can we exclude deployment windows from automated alerts?"
  Action: Set alerting rule to disable during 14:00-16:00 UTC on
  scheduled deployment days

FIREWALL RULE VIOLATIONS:
- Warning (Yellow): >500 violations/hour
  Reason: Unusual traffic pattern
  Action: LB team review recent rule changes
  
- Critical (Red): >2000 violations/hour
  Reason: Potential DDoS or misconfiguration
  Action: Firewall team investigate, consider emergency change
  
- Comment from LB team: "During penetration testing, violations spike.
  Can we suppress alerts during approved PEN testing windows?"
  Action: Create PEN testing alert suppression 2026-12-19 10:00-18:00

DATABASE CONNECTION POOL:
- Warning (Yellow): <20% available
  Reason: Approaching exhaustion
  Action: App team review active connections, check for leaks
  
- Critical (Red): <5% available or connection failed
  Reason: May lead to request failures
  Action: Immediate investigation, possible app restart
  
- Comment from Firewall team: "We have no visibility into this. 
  Can App team add this metric to shared dashboard?"
  Action: App team to export DB connection % to monitoring system

REQUEST LATENCY:
- Warning (Yellow): p95 > 100ms (normal is 45ms)
  Reason: Degradation detected
  Action: LB team check pool members, App team check DB performance
  
- Critical (Red): p95 > 250ms
  Reason: User-facing impact
  Action: Escalate to Incident Commander

SIGNED AGREEMENT:
This threshold matrix approved by:
- LB Team: _____________ Date: 2026-12-18
- App Team: _____________ Date: 2026-12-18
- Firewall Team: _____________ Date: 2026-12-18
```

### 4.5 Root Cause Analysis Procedures

**Standard RCA When Performance Issue Detected:**

```
INCIDENT: [Name/Date]
Severity: [Low/Medium/High/Critical]
Duration: [Start time] - [End time]
Impact: [# users affected, % of service down]

SYMPTOMS:
- [What users/monitoring observed]

TIMELINE:
14:00 UTC: Request latency alert triggered (p95 = 150ms vs normal 45ms)
14:02 UTC: Page LB engineer, App lead, Firewall admin
14:05 UTC: War room established
14:07 UTC: LB team reports: "All pool members healthy, no failovers"
14:08 UTC: App team reports: "Database query time spiked to 200ms"
14:10 UTC: Firewall team: "No rule changes, no DDoS detected"
14:12 UTC: App team investigates database
14:15 UTC: Root cause identified (see below)

ROOT CAUSE ANALYSIS:

Owned by: App Team / Database

Hypothesis 1 (LB team): "LB failover event caused latency spike"
Investigation: Check LB failover logs
Result: REJECTED - No failovers detected

Hypothesis 2 (Firewall team): "Firewall rule blocking traffic"
Investigation: Check firewall logs for dropped connections
Result: REJECTED - No blocked connections, traffic flowing normally

Hypothesis 3 (App team): "Database performance issue"
Investigation: Query slow log, check lock wait times
Result: CONFIRMED - Long table lock detected on dbo.Items table
        Due to: Nightly maintenance job (index rebuild) started at 14:00
        Impact: Blocking application SELECT queries

ROOT CAUSE: Scheduled database maintenance job running during business hours

IMMEDIATE REMEDIATION:
1. Kill the index rebuild job (confirmed with App lead)
2. Query latency returned to normal within 2 minutes
3. Alert cleared

PERMANENT FIX:
1. Reschedule index rebuild job to 22:00 UTC (outside business hours)
2. Add calendar reminder: "Check maintenance job schedule quarterly"
3. Add alert: "Alert if index rebuild runs during 06:00-20:00 UTC"

PREVENTIVE MEASURES:
1. Database team: Review all scheduled jobs for business hour conflicts
2. LB team: Consider adding "query time" metric to LB dashboard
3. App team: Document expected DB latency impact during maintenance
4. All teams: "Scheduled maintenance" should be communicated 1 week prior

SIGN-OFF:
Root cause identified: ✓ App Team
Remediation verified: ✓ LB Team
Communication sent to users: ✓ Support
Permanent fix scheduled: ✓ App Team (2026-12-25 22:00 UTC)
```

---

## 5. INCIDENT RESPONSE PROCEDURES

### 5.1 Incident Severity Classification

| Severity | Definition | LB Lead Responsible | App Lead Responsible | Decision Authority | SLA |
|----------|-----------|-------------------|-------------------|-------------------|-----|
| **P1 (Critical)** | Service completely down, all users affected, data loss risk | YES | YES | Incident Commander | 15 min to mitigation |
| **P2 (High)** | Major degradation, 25%+ users affected, SLA breach likely | YES | YES | Ops Manager | 1 hour to mitigation |
| **P3 (Medium)** | Partial functionality down, <25% users affected, workaround available | YES | YES | LB/App Lead | 4 hours to mitigation |
| **P4 (Low)** | Minor issue, single feature, cosmetic, no business impact | As needed | As needed | On-call support | Within business hours |

### 5.2 Diagnostic Procedures & Tool Access

**LB Team Has Access To:**
- LB management interface (SSH access to load balancer)
- LB log files (/var/log/ltm)
- LB performance metrics (CPU, memory, connections)
- LB configuration snapshots
- Pool member status and health check logs
- SSL/TLS certificate information
- Failover cluster status

**Firewall Team Has Access To:**
- Firewall management interface
- Firewall logs (blocked connections, rule hits)
- Firewall performance metrics
- Connection state table
- DDoS detection metrics
- Rule violation logs

**App Team Has Access To:**
- Application server SSH/RDP access
- Application logs
- Application performance metrics (CPU, memory, disk)
- Database connection pool status
- Database slow query logs
- Database lock information

**Cross-Team Access for Incidents:**

```
INCIDENT P1/P2 DIAGNOSTIC ACCESS:
When severity P1 or P2 is declared, teams grant emergency access:

1. App team can SSH to LB for diagnostics:
   - View LB logs and configuration (read-only)
   - Check pool member status
   - Review failover logs
   - Duration: Until incident resolved + 1 hour

2. LB team can SSH to App servers for diagnostics:
   - View application logs
   - Check application processes/services status
   - Review network connection state
   - Duration: Until incident resolved + 1 hour

3. All teams can join war room and share diagnostics:
   - LB team shares LB metrics
   - App team shares app/DB metrics
   - Firewall team shares firewall/network metrics
   - Shared screen: Central monitoring dashboard

AUTHORIZATION: 
- P1/P2: Granted immediately by on-call tech lead
- Revoked: Automatically 1 hour after "RESOLVED" declaration
- Audit log: All emergency access logged
```

**Diagnostic Commands Reference:**

```
LB DIAGNOSTICS (F5):

# Check pool status
tmsh list ltm pool ~ all | grep -A 20 "SharePoint_Pool"

# Check pool member status
tmsh list ltm pool SharePoint_Pool members

# View health check status
tmsh list ltm monitor http SharePoint_Health_Check

# Check LB CPU/Memory
tmsh show sys performance disk
tmsh show sys performance throughput

# View failover status
tmsh list sys failover

# Check active connections
tmsh show sys performance connection

APP DIAGNOSTICS:

# Check application process
systemctl status citrix-vdi
ps aux | grep -i citrix

# Check database connections
# SQL Server: SELECT COUNT(*) FROM sys.dm_exec_sessions
# Oracle: SELECT COUNT(*) FROM v$session

# View application error logs
tail -f /var/log/application/error.log

# Check disk space
df -h

FIREWALL DIAGNOSTICS (Cisco ASA):

# View blocked connections
show access-list | include deny

# Check rule hits
show access-list | include hits

# View current connections
show conn count

# Check CPU/Memory
show cpu

# View DDoS detection
show ddos-protection stats
```

### 5.3 Temporary Mitigation Actions

**When Full Resolution Takes Time, Mitigations Buy Time:**

#### Firewall Bypass (Emergency Use Only)

```
TEMPORARY FIREWALL RULE BYPASS
Severity: P1/P2 only
Authorization: Incident Commander + Firewall Lead
Duration: Maximum 4 hours
Post-incident: Root cause RCA required

SITUATION:
- Critical traffic being blocked by firewall
- Rule causing the block is correct per security policy
- Need immediate mitigation while security team reviews

MITIGATION STEPS:
1. Incident Commander declares P1/P2 and approves bypass
2. Firewall admin creates TEMPORARY rule:
   - Source: [Required IP]
   - Dest: [Required IP]
   - Port: [Required port]
   - Action: Allow
   - Logging: ENABLED (all access logged)
   - Duration: 4 hours (auto-expire)
   
3. Rule inserted ABOVE existing deny rule (higher priority)

4. Logging configuration:
   - All traffic through bypass rule logged
   - Log entries tagged: "TEMP_BYPASS_[INCIDENT_ID]"
   
5. Notification:
   - Security manager notified immediately
   - CFO notified (if financial data affected)
   - Log of bypass added to incident record

6. After 4 hours:
   - Rule automatically expires and is removed
   - If still needed, go through emergency change process

ROOT CAUSE RCA REQUIRED:
- Why was this traffic being blocked?
- Is the rule permanent necessary?
- Can we create more specific rule instead of blanket bypass?
- Action item: Security team reviews rule within 24 hours
```

#### Emergency Health Check Modification

```
EMERGENCY HEALTH CHECK CONFIGURATION CHANGE
Severity: P1/P2 only
Authorization: LB Lead + App Lead
Duration: Until root cause fixed

SITUATION:
- Pool members keep failing health checks
- Actual application is running and accepting traffic
- Health check logic is too strict for current situation

MITIGATION STEPS:
1. App lead and LB lead jointly approve change
2. LB changes health check parameters:
   
   BEFORE:
   - Interval: 30 seconds
   - Timeout: 5 seconds
   - Healthy threshold: 2
   - Unhealthy threshold: 3
   
   AFTER (TEMPORARY):
   - Interval: 60 seconds (reduce frequency)
   - Timeout: 10 seconds (increase patience)
   - Healthy threshold: 2 (keep same)
   - Unhealthy threshold: 5 (increase tolerance)
   
3. Impact:
   - Pool members less likely to be marked unhealthy
   - LB slower to detect actual failures
   - Acceptable only during emergency
   
4. Monitoring:
   - LB team watches pool member status closely
   - Manual failover ready if needed
   
5. Recovery:
   - App team fixes underlying issue (slow response time, etc)
   - LB changes health check back to normal settings
   - Change documented and reviewed

ROOT CAUSE ANALYSIS:
- Why are health checks failing?
- Is application performance issue? Database issue?
- Permanent fix: Address root cause, not just health check settings
```

#### Manual Failover

```
MANUAL FAILOVER PROCEDURE
Severity: P1/P2 only
Authorization: Incident Commander + LB Lead
Timing: When automatic failover not working or too slow

SITUATION:
- Primary load balancer having issues
- Need to manually switch to secondary/standby

PROCEDURE:

1. PRE-FAILOVER CHECK (60 seconds)
   - Confirm secondary LB is healthy
   - Confirm secondary pool members are healthy
   - Have rollback procedure ready

2. EXECUTE FAILOVER (1 minute)
   - LB primary: 
     * Force from "Active" to "Standby" state
     * Secondary automatically becomes "Active"
   - Clients: Connections briefly interrupted (< 30 seconds)
   
3. VERIFY FAILOVER (2-3 minutes)
   - Check virtual server is now on secondary
   - Check pool members healthy on new primary
   - Check traffic flowing through new primary
   - Monitor error rate and latency
   
4. COMMUNICATE:
   - Incident command: "Failover complete, service restored"
   - Support team: "Brief service interruption, now recovered"
   - Users: Notify if longer than 5 minutes of impact
   
5. POST-FAILOVER:
   - LB team investigates original primary issue
   - Fix applied to original primary
   - Failback to original primary (reverse procedure)
   - Change request documented (even for emergency failover)

ROLLBACK PLAN:
- If secondary LB also fails: Manual failback to primary
- If traffic degradation on secondary: Reverse failover
- Procedure: Reverse steps 2-3
```

### 5.4 Communication During Outages

**Status Page Updates (Every Update Interval):**

```
STATUS PAGE: [Company Status Page]
Updated: 2026-12-18 14:35 UTC

INCIDENT: SharePoint Application - Performance Degradation

START TIME: 2026-12-18 14:00 UTC
DURATION: 35 minutes (ongoing)
STATUS: INVESTIGATING

AFFECTED SERVICE:
- SharePoint portal
- Estimated users affected: ~2,000
- Availability: 50% (slow but functional)

CURRENT STATUS:
Investigation underway. Database query times elevated. LB team
verified load balancer and firewall operating normally. App team
diagnosing database issue.

NEXT UPDATE: 2026-12-18 14:40 UTC
```

**Executive Updates (Every Hour During P1/P2):**

```
TO: Executive Leadership
FROM: Incident Commander
SUBJECT: [P1] Service Incident Update - SharePoint
TIME: 2026-12-18 14:35 UTC

INCIDENT SUMMARY:
- Service: SharePoint portal
- Status: Degraded performance (slow, not down)
- Start: 2026-12-18 14:00 UTC (35 min ago)
- Impact: ~2,000 users, 50% availability
- Root cause: Under investigation

TIMELINE:
- 14:00: Issue detected via alerting
- 14:02: Incident declared (P1 severity)
- 14:05: War room activated
- 14:15: Root cause identified (database performance)
- 14:30: Mitigation in progress (database queries being optimized)

CURRENT ACTIONS:
- Database team: Analyzing slow queries
- LB team: Monitoring pool health
- Firewall team: Confirming no security issues

EXPECTED RESOLUTION:
Database optimization expected complete by 15:00 UTC (est 25 min)

COMMUNICATIONS:
- Status page: Updated continuously
- Support team: Briefed on issue and ETA
- Users: Notified via email of impact and ETA

Next update: 15:35 UTC (every 60 min during outage)
```

---

## 6. SECURITY & COMPLIANCE COORDINATION

### 6.1 Firewall Rule Change Approval Process

**Standard Firewall Rule Change Timeline:**

```
Day 0 (Request submitted)
├─ App team submits: "Need firewall rule for new API endpoint"
│  ├─ Destination: 192.0.2.100 (LB VIP)
│  ├─ Port: 8443
│  ├─ Protocol: TCP
│  └─ Source: "Client network 10.50.0.0/16"
│
├─ Firewall team receives request
│  ├─ Check: Does rule align with current policy?
│  ├─ Check: Is destination already protected?
│  └─ Request more details if needed
│
└─ Request added to CAB agenda for Day 2

Day 1 (Pre-review)
├─ Firewall team analysis
│  ├─ Identify all security implications
│  ├─ Design most restrictive rule that meets business need
│  ├─ Check for rule conflicts with existing rules
│  └─ Document recommendation for CAB
│
├─ Security team review
│  ├─ Check compliance implications (SOC 2, ISO 27001, etc)
│  ├─ Assess risk level
│  ├─ Approve or request modifications
│  └─ Document approval/concerns
│
└─ LB team notified (for health check impact assessment)

Day 2 (CAB meeting)
├─ Firewall team presents:
│  ├─ Rule purpose and business justification
│  ├─ Risk assessment
│  ├─ Implementation plan
│  └─ Rollback plan
│
├─ App team presents:
│  ├─ Why this rule is needed
│  ├─ What traffic it will allow
│  └─ Performance impact (if any)
│
├─ Security team presents:
│  ├─ Compliance implications
│  ├─ Risk assessment
│  └─ Approval status
│
├─ LB team comments (if applicable):
│  ├─ Impact on health checks
│  ├─ Impact on failover behavior
│  └─ Configuration dependencies
│
└─ CAB votes: APPROVE / REJECT / REQUEST CHANGES

Day 3+ (Deployment)
├─ If approved:
│  ├─ Firewall team deploys rule
│  ├─ Deployment window: Scheduled
│  ├─ App team verifies new traffic works
│  └─ Signed off as complete
│
└─ If changes requested:
   ├─ Firewall/App teams modify rule
   ├─ Security re-reviews
   └─ Back to CAB next meeting
```

**Firewall Rule Approval Template:**

```
FIREWALL RULE CHANGE REQUEST: [CHG-XXXX]
Submitted by: [App Team Contact]
Date: 2026-12-18

RULE PURPOSE:
[What traffic does this rule allow and why]

BUSINESS JUSTIFICATION:
[Why is this traffic needed]

TECHNICAL DETAILS:
- Source: [IP/CIDR]
- Destination: [IP/CIDR]
- Port(s): [List]
- Protocol: [TCP/UDP/ICMP]
- Direction: [Inbound/Outbound]
- Action: [Allow/Deny]

RISK ASSESSMENT:
- Sensitivity of destination: [Public / Internal / Restricted]
- Sensitivity of data flowing: [Public / Internal / Confidential]
- Compliance impact: [None / SOC 2 / ISO 27001 / PCI-DSS / etc]
- Approval from Security: [Required]

DEPENDENCIES:
- LB configuration needed: [Yes/No - what]
- DNS changes needed: [Yes/No - what]
- App configuration needed: [Yes/No - what]

ROLLBACK PLAN:
[How to undo this rule if it causes issues]

APPROVALS:
Firewall Admin: ☐ _____________ Date: __
Security Manager: ☐ _____________ Date: __
App Lead: ☐ _____________ Date: __
CAB Chair: ☐ _____________ Date: __
```

### 6.2 Certificate Management Coordination

**Certificate Lifecycle (12-month example):**

```
CERTIFICATE MANAGEMENT TIMELINE
Certificate: *.company.com (expires 2027-01-15)
Issued by: DigiCert
Cost: $500/year
Renewal reminder: Set for 90 days before expiration

MONTH 1 (90 days before expiration: 2026-10-15)
├─ Automated alert: "Certificate expires in 90 days"
├─ All teams notified:
│  ├─ LB team: Check current certificate installation
│  ├─ App team: Check if cert used by application
│  ├─ Security team: Verify no policy changes needed
│  └─ Finance: Budget renewal ($500)
│
└─ Tasks:
   ├─ [LB Team] Document current certificate details
   └─ [All Teams] Review if certificate scope still matches needs

MONTH 2 (60 days before expiration: 2026-11-15)
├─ Tasks:
│  ├─ [LB Team] Order certificate renewal from DigiCert
│  ├─ [App Team] Confirm no new domains needed
│  └─ [Security] Approve key size and algorithm
│
├─ CSR (Certificate Signing Request) generated:
│  ├─ Created by: LB team
│  ├─ Key size: 2048-bit RSA (or stronger)
│  ├─ Algorithm: SHA-256
│  └─ CN: *.company.com
│
└─ Approval workflow:
   ├─ Security team: Approves key params
   ├─ Vendor: Verifies ownership of domain
   └─ Certificate issued

MONTH 3 (30 days before expiration: 2026-12-15)
├─ New certificate arrives from DigiCert
├─ Tasks:
│  ├─ [LB Team] Install new cert in lab environment
│  ├─ [LB Team] Test SSL handshake
│  ├─ [App Team] Test application connectivity with new cert
│  └─ [LB Team] Configure LB to use new certificate
│
├─ Testing:
│  ├─ SSL Labs test: Run from https://ssllabs.com
│  ├─ Browser test: Verify no certificate warnings
│  └─ Performance test: Verify no TLS latency increase
│
├─ Change request created: CHG-XXXX
│  ├─ Deployment plan: Deploy 1 week before expiration
│  ├─ Rollback plan: Revert to old cert (auto-expires 1 week later)
│  └─ Approvals: LB lead, App lead, Security
│
└─ Change approved and scheduled

MONTH 4 (Deployment week: 2027-01-08)
├─ [LB Team] Deploy new certificate to production LB
├─ [LB Team] Verify new cert is active
├─ [App Team] Test application via LB (verify connectivity)
├─ [All Teams] Monitor for certificate-related issues
└─ [LB Team] Verify old certificate backup (in case of rollback)

EXPIRATION DATE (2027-01-15)
├─ Old certificate expires
├─ No disruption (new cert already active)
├─ Post-deployment review: "Any issues with new cert?" (all teams)
└─ Update documentation: "Current cert expires 2028-01-XX"

OPTIONAL: STAPLING (every 1 year for compliance audits)
├─ OCSP stapling configured on LB
├─ Improves performance and privacy
├─ Scheduled review: Annually
```

**Certificate Deployment Checklist:**

```
CERTIFICATE DEPLOYMENT: [CN: *.company.com]
New cert expires: 2027-01-15
Deployment window: 2027-01-08 22:00-23:00 UTC

PRE-DEPLOYMENT (Day before):

LB Team:
☐ Backup current certificate
☐ Verify new certificate file integrity (openssl verify)
☐ Verify certificate matches CSR
☐ Verify certificate dates (issue date, expiration date)
☐ Prepare installation steps
☐ Lab test: Install cert, verify SSL handshake works
☐ Notify App team: "Ready to deploy tomorrow"

App Team:
☐ Verify no ongoing deployments tomorrow
☐ Have quick test ready: Verify app works over HTTPS
☐ Have quick rollback ready: If cert install fails
☐ Brief support team: "Brief HTTPS blip expected 22:00-23:00 UTC"

DURING DEPLOYMENT:

22:00 UTC: Pre-deployment checks
☐ LB is on standby (not active traffic)
☐ All team leads online
☐ Shared monitoring dashboard up

22:05 UTC: Deploy certificate
☐ LB: Stop HTTPS services
☐ LB: Backup old certificate
☐ LB: Install new certificate
☐ LB: Verify certificate installed: `openssl s_client -connect [IP]:443`
☐ LB: Start HTTPS services
☐ LB: Verify virtual server is up

22:10 UTC: Verify functionality
☐ App team: Test app over HTTPS - should work
☐ LB team: Check SSL handshake in LB logs
☐ LB team: Monitor for HTTPS errors
☐ All teams: Check status dashboard

22:15 UTC: If all good
☐ IC announces: "Certificate deployment successful"
☐ Incident created for any issues found
☐ Normal operations resume

22:30 UTC: Post-deployment checks
☐ Run full SSL Labs test: https://ssllabs.com
☐ Verify certificate dates in browser (CN, SANs, expiration)
☐ Verify chain of trust complete
☐ Update documentation: "Active cert expires 2027-01-15"

ROLLBACK (If cert install fails):
☐ LB: Stop HTTPS services
☐ LB: Remove new certificate
☐ LB: Restore old certificate from backup
☐ LB: Start HTTPS services
☐ App team: Verify app works again
☐ Create incident for investigation (why did new cert fail?)
```

### 6.3 Vulnerability Response Coordination

**When Vulnerability Affects Load Balancer or Firewall:**

```
VULNERABILITY RESPONSE WORKFLOW

Day 0 (Vulnerability disclosed)
├─ Security team publishes: "Critical RCE in F5 Load Balancer v14.1"
├─ CVSS Score: 9.8 (Critical)
├─ Affected: F5-Primary, F5-Secondary (both running v14.1)
├─ Fix available: Upgrade to v14.1.2.3
├─ Days to remediate: 30 (deadline set by CISO)

├─ Notifications sent:
│  ├─ LB team: "Critical vulnerability, action required"
│  ├─ App team: "LB firmware update scheduled, brief downtime expected"
│  ├─ Security team: "Confirm vulnerability, assess risk"
│  └─ CAB: "Emergency change requested"

├─ Initial response:
│  ├─ LB team: Check current version (confirmed v14.1 affected)
│  ├─ Security: Assess likelihood of exploitation (high)
│  └─ Risk: HIGH - Public RCE, exploit code available
│
└─ Decision: UPGRADE REQUIRED within 7 days

Day 1 (Initial planning)
├─ LB team:
│  ├─ Download firmware v14.1.2.3
│  ├─ Verify firmware integrity (checksum validation)
│  ├─ Prepare upgrade procedure
│  └─ Create rollback procedure (if upgrade fails)
│
├─ App team:
│  ├─ Assess impact of brief LB downtime
│  ├─ Prepare for failover to secondary LB (if primary down)
│  └─ Plan verification tests after upgrade
│
├─ Change request created: CHG-XXXX (EMERGENCY_PRIORITY)
│  ├─ Title: "Emergency: Upgrade F5 firmware to patch RCE vuln"
│  ├─ Urgency: CRITICAL (7-day deadline)
│  ├─ Approvers: CAB chair, Security manager, LB lead
│  └─ Deployment: Can be done within 24 hours
│
└─ Security team:
   ├─ Document vulnerability details
   ├─ Assess risk of NOT patching (data breach, ransomware)
   └─ Notify CISO (escalation awareness)

Day 2 (CAB emergency review)
├─ CAB chair calls emergency meeting
├─ Presentation:
│  ├─ Vulnerability: Critical RCE, public exploit available
│  ├─ Risk if NOT patched: 90% chance of compromise within 7 days
│  ├─ Upgrade impact: 30-minute downtime, automatic failover
│  ├─ App impact: Failover tested, low risk
│  └─ Rollback plan: Downgrade firmware (tested in lab)
│
├─ Approval: UNANIMOUSLY APPROVED
│  ├─ Deployment window: 2026-12-20 (within 48 hours)
│  ├─ All teams aligned
│  └─ Change now has executive visibility
│
└─ Notifications:
   ├─ All users: "Scheduled maintenance on 2026-12-20"
   ├─ Support team: Briefed on outage expectations
   └─ Partners: Notified of maintenance window

Day 3 (Deployment)
├─ LB team: Firmware upgrade
│  ├─ Download and verify firmware again
│  ├─ Upgrade primary LB (high availability = auto-failover)
│  ├─ Upgrade duration: 15 minutes
│  ├─ Automatically fails to secondary (zero downtime from LB perspective)
│  ├─ Verify: v14.1.2.3 running, CVE patched
│  ├─ Upgrade secondary LB
│  └─ Both LBs now patched
│
├─ App team: Verification
│  ├─ Test app still works after upgrade
│  ├─ Verify no connection issues
│  ├─ Monitor error rate (should be 0)
│  └─ Signed off: "App tier verified post-patching"
│
├─ Security: Verification
│  ├─ Confirm patch applied (check version)
│  ├─ Scan for vulnerability: Confirmed remediated
│  └─ Update asset registry: "RCE vuln closed"
│
└─ Incident close: "Vulnerability patched, risk eliminated"

Day 7 (Post-patch review)
├─ LB team:
│  ├─ Monitor for firmware-related issues (usually none)
│  ├─ Verify failover still works with new firmware
│  └─ Update documentation: "Running v14.1.2.3"
│
├─ Security:
│  ├─ Review if any other F5 devices affected
│  ├─ Update vulnerability tracking
│  └─ Plan follow-up patching (non-emergency)
│
└─ Lessons learned:
   ├─ Firmware update process worked well
   ├─ Failover test passed (good HA design)
   └─ Action item: "Auto-patch critical security updates going forward"
```

---

## 7. OPERATIONAL PROCEDURES & CHECKLISTS

### 7.1 Application Deployment Checklist

**When App Team Deploying New Application or New Version:**

```
APPLICATION DEPLOYMENT CHECKLIST
Application: [App Name]
Version: [Version]
Deployment date: YYYY-MM-DD
Deployment window: HH:MM - HH:MM UTC

LB TEAM PRE-DEPLOYMENT CHECKS:
☐ LB configuration documented (virtual server, pool, health check)
☐ Health check endpoint available and tested
☐ Pool members configured and healthy
☐ SSL certificate (if HTTPS) current and valid
☐ Failover configured and tested
☐ Baseline performance metrics captured (latency, throughput)
☐ Monitoring dashboards updated with new app metrics
☐ LB team has test script ready to verify post-deployment
☐ Rollback procedure documented
☐ War room setup (if needed for critical deployment)

FIREWALL TEAM PRE-DEPLOYMENT CHECKS:
☐ Firewall rules allow required traffic (inbound and outbound)
☐ All needed ports white-listed
☐ No DDoS protection interfering with app traffic
☐ Rules logged (for troubleshooting)
☐ Firewall team on call during deployment

APP TEAM PRE-DEPLOYMENT CHECKS:
☐ All tests passed in lower environments
☐ Database migrations completed (if applicable)
☐ Configuration files updated for production
☐ Secrets/credentials in place (not in Git)
☐ Deployment procedure documented and reviewed
☐ Rollback procedure documented and tested
☐ Support team briefed on deployment and known issues
☐ Users notified of maintenance window (if needed)
☐ Monitoring/logging configured for new app

DEPLOYMENT DAY (HH:MM Start Time):

00:00 UTC: Pre-deployment sync
☐ LB team: Confirm ready
☐ App team: Confirm ready
☐ Firewall team: Confirm ready
☐ War room established (Slack + video call)

00:05 UTC: Baseline measurements
☐ LB team: Document pre-deployment metrics
☐ App team: Note baseline response times
☐ All systems at baseline

00:10 UTC: Deploy application
☐ App team: Begin deployment
☐ LB team: Monitor pool member health checks
☐ Firewall team: Monitor rule violations
☐ Expected duration: [X minutes]

00:35 UTC: Deployment complete
☐ App team: Verify application started
☐ LB team: Verify new app responds to health checks
☐ Firewall team: Verify traffic flowing (no blocks)

00:40 UTC: Verify functionality
☐ LB team: Run test script (verify app accessible via LB)
☐ App team: Run app-specific tests
☐ Both teams: Confirm business functionality works
☐ Performance: Compare to baseline (should be similar)

01:00 UTC: Extended monitoring
☐ Monitor for 1 hour post-deployment
☐ All teams watching metrics
☐ Support team fielding user reports
☐ No issues found

01:00 UTC: Deployment successful
☐ War room closed
☐ Incident created for any issues
☐ Support team continues monitoring overnight

POST-DEPLOYMENT (Next day):
☐ LB team: Document performance metrics
☐ App team: Monitor for any late-emerging issues
☐ All teams: Review any incidents from deployment
☐ Celebrate successful deployment
```

### 7.2 Server Commissioning Checklist

**When Adding New Server to Production:**

```
SERVER COMMISSIONING CHECKLIST
Server: [Hostname]
IP address: [X.X.X.X]
Environment: Production
Commissioning date: YYYY-MM-DD

PRE-COMMISSIONING (1 week before):

Network team:
☐ IP address assigned and registered in IPAM
☐ Reverse DNS configured
☐ NTP configured (network time sync)
☐ Hostname resolved in DNS

Firewall team:
☐ Firewall rules added (allow ingress traffic from LB)
☐ Firewall rules added (allow egress to database/services)
☐ Rules documented in firewall rule inventory
☐ Rules approved via CAB
☐ Logging enabled on new rules

LB team:
☐ Pool member address confirmed in LB config
☐ Health check configured for new pool member
☐ Lab tested: Health checks pass successfully
☐ Failover tested: Traffic redirects correctly
☐ Documentation updated

App team:
☐ Application deployed to new server
☐ Configuration files in place
☐ Secrets/credentials deployed securely
☐ Database connectivity tested
☐ Dependencies (caching, message queue) working
☐ Logs flowing to central logging
☐ Monitoring agent installed and reporting

COMMISSIONING DAY:

LB team:
☐ Enable new pool member in LB
☐ Verify health check is passing (monitor for 5 minutes)
☐ Gradual traffic migration:
   * 0-5 min: 10% traffic to new server
   * 5-10 min: 25% traffic
   * 10-15 min: 50% traffic
   * 15-20 min: 75% traffic
   * 20+ min: 100% traffic (if no issues)

App team:
☐ Monitor application logs for errors
☐ Monitor response times (compare to other servers)
☐ Verify database queries completing successfully
☐ Check background jobs executing
☐ Confirm no memory leaks or CPU spikes

Firewall team:
☐ Monitor firewall logs for rule violations
☐ Confirm traffic is flowing (no blocked connections)
☐ Performance baseline (throughput, dropped packets)

POST-COMMISSIONING:

24 hours:
☐ LB team: Confirm health check still passing
☐ App team: Monitor for any late-emerging issues
☐ All teams: Confirm server stable

7 days:
☐ All teams: Review metrics
☐ Update documentation: "Server fully commissioned"
☐ Remove any temporary monitoring/alerts
☐ Archive commissioning checklist

30 days:
☐ Post-mortem review: "Any issues post-commissioning?"
☐ Optimization: "Any performance tuning needed?"
☐ Consider: "Ready for production failover?" (HA validation)
```

### 7.3 Server Decommissioning Checklist

**When Removing Server from Production:**

```
SERVER DECOMMISSIONING CHECKLIST
Server: [Hostname]
IP address: [X.X.X.X]
Environment: Production
Decommissioning date: YYYY-MM-DD
Reason: [End of life / Consolidation / Migration]

PRE-DECOMMISSIONING (1 month before):

LB team:
☐ Identify all virtual servers using this pool member
☐ Gradual traffic removal plan:
   * Day 1-7: Monitor current traffic load
   * Day 8-14: Reduce traffic by 50% (increase on other servers)
   * Day 15-21: Reduce traffic to 10% (verify no issues)
   * Day 22-30: Mark server as "draining" (no new connections)

Firewall team:
☐ Identify all firewall rules allowing traffic TO this server
☐ Document rules (before removal)
☐ Plan: Remove rules on decommissioning date
☐ Exception: May need rules for disaster recovery purposes

App team:
☐ Migrate any long-running jobs off this server
☐ Migrate any persistent data (logs, configs)
☐ Verify other servers have capacity for relocated workload
☐ Run final backup of server configuration

DECOMMISSIONING DAY:

LB team:
☐ Remove pool member from LB (stop sending new traffic)
☐ Wait 5 minutes (allow existing connections to close)
☐ Check health checks: Should now show "offline" or "unknown"
☐ Verify no traffic flowing to this server:
   * LB metrics: 0 connections to this server
   * No new requests arriving

Firewall team:
☐ Remove firewall rules allowing traffic TO this server
☐ Logging: Document rule removal date/time
☐ Verify: No firewall blocks during removal process
☐ Archive: Keep record of rules (may be needed if server comes back)

Network team:
☐ Mark IP address as "decommissioned" in IPAM
☐ Update DNS: Remove A record (or point to "decommissioned" notice)
☐ Update documentation: Server no longer in service

App team:
☐ Stop application services on server
☐ Final backup: Archive all logs and configs
☐ Verification: Confirm no active processes

POST-DECOMMISSIONING:

Documentation:
☐ Update application documentation: Remove server reference
☐ Update capacity planning: Recalculate with one less server
☐ Update disaster recovery docs: If server was in DR plan
☐ Archive: Save server configuration for historical reference

Validation (after 1 week):
☐ Confirm: No alerts or errors referencing decommissioned server
☐ Confirm: LB not attempting health checks on old IP
☐ Confirm: Firewall not logging attempted connections to old server
☐ Confirm: All workload successfully on other servers

Optional: Repurpose hardware
☐ Format and redeploy server for new purpose
☐ Or: Return to hardware pool for future use
☐ Or: Properly dispose (data destruction, recycling)
```

### 7.4 Annual DR Testing Coordination

**Disaster Recovery Test: Planned Failover Scenario**

```
ANNUAL DR TEST PLAN
Test scope: Regional failover (all systems to DR site)
Test date: 2026-12-28 (after holidays, before New Year)
Expected duration: 4 hours
Downtime for users: Yes, users redirected to DR environment

OBJECTIVES:
☐ Verify all systems can failover to DR site
☐ Verify data consistency in DR
☐ Verify network connectivity to DR
☐ Verify backups are complete and usable
☐ Verify recovery procedures work as documented
☐ Identify gaps in DR procedures
☐ Train teams on DR procedures

PRE-TEST (1 month before):

All teams:
☐ Update DR documentation
☐ Verify DR environment hardware is operational
☐ Verify backups are recent and complete
☐ Notify all stakeholders: "DR test scheduled 2026-12-28"
☐ Brief support team: "No real outage, just a test"

LB team:
☐ Verify DR LB configured and operational
☐ Verify DR LB virtual servers match production
☐ Verify DR LB pool members are healthy
☐ Lab test: Can health checks reach DR servers?

Firewall team:
☐ Verify DR firewall operational
☐ Verify DR firewall rules match production
☐ Verify traffic can reach DR from outside
☐ Lab test: Try connecting to DR from various sources

App team:
☐ Verify app deployed to DR environment
☐ Verify DR databases synced with production (or backup restored)
☐ Lab test: App works in DR environment
☐ Verify any external dependencies (APIs, services) accessible from DR

DR TESTING DAY (2026-12-28):

08:00 UTC: Final preparations
☐ All teams online and in Slack channel
☐ War room established
☐ Shared monitoring dashboard prepared
☐ Incident commander designated
☐ Rollback procedure ready
☐ Users notified: "Maintenance window, service may be unavailable"

08:15 UTC: Test begins
☐ IC announces: "DR test starting"
☐ LB team: Configure DNS to point to DR site
☐ All users: Connections go to DR environment now
☐ Timing: Measure how long users are without service

08:20 UTC: Verify connectivity
☐ App team: Can anyone connect to app in DR?
☐ LB team: Health checks reaching DR pool members?
☐ Firewall team: Any blocked connections? (investigate)
☐ IC: Document any issues

08:30 UTC: Verify data consistency
☐ App team: Run data integrity checks
  * Production DB records match DR DB records?
  * Any missing or corrupted data?
  * Run test transaction: "Create order, verify it appears in DR"
☐ LB team: Verify no SSL certificate issues
☐ Firewall team: Confirm all required rules present in DR

08:45 UTC: Extended operation (60 minutes)
☐ Treat DR as production for 1 hour
☐ All teams: Monitor metrics, respond to alerts
☐ App team: Monitor error logs for issues
☐ LB team: Monitor pool member health
☐ IC: Document any issues found

09:45 UTC: Test complete, begin rollback
☐ IC announces: "Failback to production starting"
☐ LB team: Configure DNS to point to production
☐ Gradual traffic migration back to production:
  * 0-5 min: 10% to production
  * 5-10 min: 50% to production
  * 10+ min: 100% to production

10:00 UTC: Confirm production restored
☐ App team: Verify app working in production
☐ LB team: Verify LB metrics normal
☐ Firewall team: Verify no blocked traffic
☐ IC announces: "DR test complete, production restored"

POST-TEST (Within 1 week):

Documentation:
☐ Record all issues found during test
☐ Categorize: Critical / Major / Minor
☐ Assign: Who will fix each issue

RCA for any failures:
☐ Root cause analysis for each issue
☐ Permanent fix for each issue
☐ Verification: Issue is fixed before next DR test

Lessons learned:
☐ What worked well: Document case study
☐ What didn't work: Document problems and solutions
☐ Process improvements: "How can we do better next year?"
☐ Training: "Any team member gaps?"

Action items:
☐ Create tickets for all identified improvements
☐ Set target date to fix all issues (before next DR test)
☐ Update documentation: Lessons learned

Stakeholder update:
☐ Communicate to management: "DR test results"
☐ Highlight: "DR procedures are working" or "Issues found and being fixed"
☐ Confidence level: "In an actual disaster, we can recover in [X] hours"

NEXT DR TEST:
☐ Scheduled for: 2027-12-28
☐ Improvements to focus on: [List from lessons learned]
```

---

## 8. EXAMPLE WORKFLOWS & TEMPLATES

### 8.1 New Application Deployment (Multi-Team)

**Complete End-to-End Procedure for F5 LB Environment:**

```
NEW APPLICATION DEPLOYMENT: [App Name/Version]
Environment: Production
Teams involved: LB, Firewall, App, Database, Network
Timeline: 4 weeks from planning to production

WEEK 1: PLANNING & DESIGN

App team submits deployment plan:
├─ Application: SharePoint 2019
├─ Expected users: 2,000
├─ Expected concurrent connections: 500
├─ Expected throughput: 100 Mbps peak
├─ Required ports: 80 (HTTP), 443 (HTTPS)
├─ Required servers: 3 (high availability)
├─ Database: SQL Server 2019
├─ Health check endpoint: /healthcheck (HTTP 200 expected)

LB team analysis:
├─ Create virtual server design
│  ├─ VIP: 192.0.2.100 (new VIP address)
│  ├─ Pool: SharePoint_App_Pool
│  ├─ Members: 3 servers (IPs TBD by app team)
│  ├─ Load balancing: Least connections (suitable for SharePoint)
│  ├─ Health check: HTTP GET /healthcheck, interval 30s
│  └─ SSL: Certificate required
│
├─ Create failover design
│  ├─ Failover VIP to standby LB (high availability)
│  ├─ Session persistence: Cookie-based (keep user on same server)
│  └─ Connection timeout: 300 seconds
│
└─ Identify certificate need
   ├─ Required certificate: *.company.com (must already exist)
   ├─ Or: Order new certificate (leads to 2-week delay)
   └─ Decision: Use existing wildcard cert

Firewall team analysis:
├─ Identify required rules
│  ├─ Inbound: 0.0.0.0/0 → 192.0.2.100:80 (HTTP)
│  ├─ Inbound: 0.0.0.0/0 → 192.0.2.100:443 (HTTPS)
│  ├─ Outbound: 192.0.2.0/24 (LB) → Database subnet (port 1433)
│  └─ Outbound: 192.0.2.0/24 (LB) → App servers (ports 80, 443)
│
├─ Assess risks
│  ├─ Public-facing application (internet traffic)
│  ├─ Sensitive data (may fall under compliance)
│  └─ Mitigation: DDoS detection enabled
│
└─ Rule change requests created
   ├─ CHG-XXXX: Add inbound rules for SharePoint VIP
   └─ CHG-YYYY: Add outbound rules for app server access

Database team analysis:
├─ Confirm database ready
├─ Backups scheduled
├─ Access controls for app servers configured

Network team analysis:
├─ IP addresses assigned:
│  ├─ VIP: 192.0.2.100 (assigned)
│  ├─ App server 1: 10.1.1.10
│  ├─ App server 2: 10.1.1.11
│  ├─ App server 3: 10.1.1.12
│  └─ All registered in DNS and IPAM
│
├─ NTP configured on all servers
├─ DNS: SharePoint.company.com → 192.0.2.100
└─ Reverse DNS: 192.0.2.100 → sharepoint.company.com

WEEK 2: DESIGN REVIEW & APPROVALS

Design review meeting (all teams):
├─ LB team presents: Virtual server design, failover plan
├─ Firewall team presents: Rule requirements, risk assessment
├─ App team presents: Server config, performance expectations
├─ All teams discuss: "Any concerns?"
│  ├─ LB: "Health check seems aggressive, can app handle it?"
│  ├─ App: "Yes, endpoint responds in <100ms"
│  ├─ Firewall: "Concerned about DDoS risk on public endpoint"
│  ├─ All: "Enable DDoS protection, monitor carefully"
│  └─ AGREED: Proceed to CAB approval
│
└─ Design approved and documented

CAB review & approval:
├─ Firewall rule changes: CHG-XXXX, CHG-YYYY
│  ├─ Presentation: Firewall team explains new rules
│  ├─ Risk: Medium (public endpoint, requires DDoS protection)
│  ├─ Impact: New traffic allowed, no impact to existing services
│  ├─ Timeline: Deploy 1 day before app deployment
│  └─ APPROVED
│
├─ Application deployment: CHG-ZZZZ
│  ├─ Presentation: App team explains deployment plan
│  ├─ Risk: Medium (new application, possible issues)
│  ├─ Rollback: Revert app, remove from LB, remove firewall rules
│  ├─ Timeline: Deploy week 4
│  └─ APPROVED
│
└─ All changes approved, planning phase complete

WEEK 3: TESTING & CONFIGURATION

LB team (lab & staging):
├─ Lab environment testing:
│  ├─ Create virtual server (non-prod)
│  ├─ Create pool with lab servers
│  ├─ Configure health checks
│  ├─ Test failover behavior
│  ├─ Test SSL certificate installation
│  ├─ Test session persistence (sticky sessions)
│  └─ Results: All tests pass ✓
│
├─ Staging environment testing:
│  ├─ Create virtual server (staging/non-prod)
│  ├─ Configure staging pool members
│  ├─ Coordinate with App team to deploy staging app
│  ├─ Run production-like load test:
│  │  ├─ Simulate 500 concurrent users
│  │  ├─ Monitor latency (target: <100ms p95)
│  │  ├─ Monitor error rate (target: <0.1%)
│  │  ├─ Verify failover behavior
│  │  └─ Results: All pass ✓
│  │
│  ├─ Performance baseline captured
│  │  ├─ p50 latency: 25ms
│  │  ├─ p95 latency: 65ms
│  │  ├─ p99 latency: 150ms
│  │  └─ Error rate: 0.08%
│  │
│  └─ Staging testing complete

Firewall team:
├─ Lab testing:
│  ├─ Create firewall rules in lab
│  ├─ Test: Traffic allowed from external source
│  ├─ Test: Traffic allowed to database from app
│  ├─ Test: Blocked traffic properly dropped
│  ├─ DDoS simulation: Enable protection, verify working
│  └─ Results: All pass ✓
│
└─ Documentation: Rules documented, logging enabled

App team (staging):
├─ Deploy application to staging:
│  ├─ Install SharePoint prerequisites
│  ├─ Deploy SharePoint binaries
│  ├─ Configure databases
│  ├─ Configure App settings
│  ├─ Verify health check endpoint: GET /healthcheck → 200 OK
│  └─ Performance baseline captured
│
├─ Run test suite:
│  ├─ Create new site collection
│  ├─ Upload documents
│  ├─ Run searches
│  ├─ Verify document permissions
│  ├─ Verify no errors in logs
│  └─ All tests pass ✓
│
└─ Integration test with LB (staging environment):
   ├─ LB team and App team joint testing
   ├─ Access app via LB VIP (staging)
   ├─ Verify: All app functions work
   ├─ Verify: Health checks passing
   ├─ Verify: Session persistence working
   ├─ Load test: 500 concurrent users → no errors
   └─ Results: All pass ✓

WEEK 4: PRODUCTION DEPLOYMENT

Pre-deployment day (Day before):

App team:
├─ Final verification:
│  ├─ Databases backed up
│  ├─ Failover tested (if applicable)
│  ├─ Configuration verified
│  └─ Support team briefed on deployment plan

LB team:
├─ Final preparation:
│  ├─ Configuration files reviewed
│  ├─ Documentation completed
│  ├─ Lab configuration saved and backed up
│  ├─ Failover plan verified
│  └─ Ready for production deployment

Firewall team:
├─ Final verification:
│  ├─ Rules ready to deploy
│  ├─ Logging enabled
│  ├─ DDoS protection enabled
│  ├─ Rollback plan ready
│  └─ Ready for production deployment

All teams:
├─ Coordinate final checks
├─ Notify users: "Maintenance window tomorrow 20:00-23:00 UTC"
├─ Notify support: "Be prepared for user questions"
└─ Schedule review call for tomorrow morning (post-deployment)

DEPLOYMENT DAY (Week 4):

20:00 UTC: Deployment window opens
├─ All teams online
├─ War room established
├─ Shared dashboard prepared

20:05 UTC: Pre-deployment checks
├─ LB team: Verify standby LB is ready (failover backup)
├─ Firewall team: Confirm ready
├─ App team: Confirm ready
├─ IC: "Proceeding with deployment"

20:10 UTC: Deploy firewall rules
├─ Firewall team deploys CHG-XXXX & CHG-YYYY
│  ├─ Add inbound rules (allow SharePoint traffic)
│  ├─ Add outbound rules (allow app-to-database traffic)
│  ├─ Verify rules are active
│  └─ Monitor for violations (should be none yet, app not up)
│
└─ Firewall team: "Rules deployed, monitoring normal"

20:15 UTC: Deploy LB configuration
├─ LB team:
│  ├─ Create virtual server in production LB
│  ├─ Create pool (3 members)
│  ├─ Configure health checks
│  ├─ Install SSL certificate
│  ├─ Configure session persistence
│  ├─ Verify: VIP is up, pool members are down (app not deployed yet)
│  └─ Document: Configuration complete
│
└─ LB team: "VIP created, waiting for app deployment"

20:20 UTC: Deploy application
├─ App team deploys to production servers:
│  ├─ App server 1: Deploy and start services
│  ├─ App server 2: Deploy and start services
│  ├─ App server 3: Deploy and start services
│  ├─ Verify: Health check endpoint responding on each server
│  └─ Expected duration: 15 minutes
│
├─ LB team (monitoring):
│  ├─ Watch health check status for pool members
│  ├─ As each app server responds to health checks:
│  │  ├─ Server marked "healthy" in pool
│  │  └─ LB begins sending traffic to it
│  │
│  ├─ Gradual traffic ramp:
│  │  ├─ 20:35: App server 1 healthy, receiving 33% traffic
│  │  ├─ 20:36: App server 2 healthy, receiving 33% traffic
│  │  └─ 20:37: App server 3 healthy, receiving 33% traffic
│  │
│  └─ All 3 servers healthy, full traffic flowing

20:40 UTC: Verify functionality
├─ LB team:
│  ├─ Run test script: Access app via VIP
│  │  ├─ HTTP request → 302 redirect to HTTPS
│  │  ├─ HTTPS request → 200 OK (app responds)
│  │  ├─ Verify: SSL certificate chain complete
│  │  └─ Result: ✓ Working correctly
│  │
│  ├─ Verify metrics:
│  │  ├─ Connections per server: ~170 (balanced)
│  │  ├─ Request latency: p95 = 68ms (matches staging baseline)
│  │  ├─ Throughput: ~100 Mbps (matches expected)
│  │  └─ Health checks passing: 100%
│  │
│  └─ Result: ✓ All metrics normal

App team:
├─ Verify application functionality:
│  ├─ Create new site collection
│  ├─ Upload test documents
│  ├─ Perform searches
│  ├─ Verify permissions
│  ├─ Check application logs: No errors
│  ├─ Check database: Transactions completing
│  └─ Result: ✓ All functionality working

Firewall team:
├─ Verify firewall rules:
│  ├─ Monitor rule violations (should be 0 for new rules)
│  ├─ Verify outbound traffic to database allowed
│  ├─ Verify DDoS protection active (monitor for attacks)
│  └─ Result: ✓ All traffic flowing, rules working

20:50 UTC: Extended monitoring (30 minutes)
├─ All teams: Monitor metrics closely
├─ Support team: Standing by for user reports
├─ No issues found

21:20 UTC: Deployment successful
├─ IC announces: "Deployment complete, all systems nominal"
├─ Transition to: Normal monitoring (not war room mode)
├─ War room: Closed

21:30 UTC: User communication
├─ Support team: "Maintenance complete, SharePoint available"
├─ Notify stakeholders: "New SharePoint deployment successful"
├─ Update status page: "Maintenance completed"

POST-DEPLOYMENT:

Day 1 (next morning):
├─ All teams review: Any overnight issues? (No, all metrics normal)
├─ Performance comparison:
│  ├─ Staging baseline vs. Production: Latency within 5ms ✓
│  ├─ Error rate: 0.08% (within expectations) ✓
│  ├─ Throughput: 100 Mbps (as expected) ✓
│  └─ Conclusion: Performance meeting expectations
│
├─ Incident review: Create tickets for any findings
├─ Documentation update: "SharePoint deployed [date]"
└─ All teams: Signed off "Deployment successful"

Day 7 (follow-up):
├─ All teams: Review metrics for the week
├─ LB team: "Pool members stable, no health check issues"
├─ Firewall team: "No rule violations, DDoS attacks: 0"
├─ App team: "Error rate trending down (normal ramp-up)"
├─ All teams: "Ready to declare deployment complete"

LESSONS LEARNED SESSION (Week 5):

Retrospective meeting:
├─ What went well:
│  ├─ "LB failover testing in lab was excellent prep"
│  ├─ "Firewall team pre-testing caught some rule gaps"
│  ├─ "Staging environment matched production closely"
│  └─ "Good coordination between teams"
│
├─ What could be improved:
│  ├─ "Could have done application load testing earlier"
│  ├─ "Support team could have been trained earlier"
│  └─ "Documentation could be more detailed"
│
├─ Action items:
│  ├─ "Create load testing template for future deployments"
│  ├─ "Increase support training to full week before deploy"
│  └─ "Improve documentation standard"
│
└─ Document case study for training
```

---

## 9. CONFLICT RESOLUTION & ESCALATION

### 9.1 Common Disagreements

**Scenario 1: Security vs. Performance**

```
CONFLICT: "We need to disable DDoS protection to improve performance"

Situation:
- App team complains: "DDoS protection causing 5% latency increase"
- Security team says: "Protection is necessary for critical app"
- LB team is in middle: "We can tune protection settings"

ESCALATION PATH:

Step 1: Team discussion (LB team facilitates)
├─ App team: "DDoS protection slows down legitimate traffic"
├─ Security: "Without it, we risk DDoS attack taking service down"
├─ LB team: "We can tune sensitivity, reduce false positives"
└─ PROPOSAL: Tune protection, test impact

Step 2: If teams can't agree (escalate to L2)
├─ App lead talks to Security lead
├─ Discuss: Business impact of downtime vs. 5% latency
├─ DECISION FACTORS:
│  ├─ What is SLA latency requirement? (maybe 5% is acceptable)
│  ├─ How likely is DDoS attack on this app? (risk assessment)
│  ├─ Can we tune protection to reduce latency? (technical solution)
│  └─ Cost of downtime vs. cost of slower performance? (business calc)
│
└─ RESOLUTION: "Tune protection to 'moderate', test for 2 weeks"

Step 3: If still can't agree (escalate to L3)
├─ Ops Manager / Infrastructure Manager decides
├─ Executive decision: "Security first" or "Performance first"?
├─ DECISION: "Security first - keep protection, app team optimize code"

TEMPLATE FOR RESOLUTION:
├─ Root cause: What is technical disagreement?
├─ Business impact: How does each option affect SLA/users?
├─ Compromise: Is there middle ground?
├─ Decision maker: Who makes final call?
├─ Implementation: How to execute decided solution?
└─ Success metric: How to know if decision was right?
```

**Scenario 2: Change Timing Conflict**

```
CONFLICT: "We want to deploy on Friday afternoon, LB team says no"

Situation:
- App team: "Friday 15:00 UTC is perfect maintenance window"
- LB team: "Friday afternoon is risky, prefer Monday morning"
- Firewall team: "Weekend coverage is minimal, prefer weekday"

ESCALATION PATH:

Step 1: Team discussion
├─ App team: "Our schedule only allows Friday"
├─ LB team: "Friday afternoon leaves no time for rollback if issues"
├─ Firewall: "Weekend on-call support is limited"
├─ ANALYSIS:
│  ├─ What is app deadline? (why Friday?)
│  ├─ What is LB concern? (what could go wrong Friday afternoon?)
│  ├─ What is support concern? (what happens if issues overnight?)
│  └─ Can we find compromise time?

Step 2: Explore alternatives
├─ Option A: Friday morning (8:00 UTC) instead of afternoon
│  ├─ Pros: Easier to escalate if issues, more people on call
│  ├─ Cons: Shorter window before end of business day
│  └─ App team consideration: Does morning work for them?
│
├─ Option B: Thursday evening (20:00 UTC)
│  ├─ Pros: Before weekend, still out of business hours
│  ├─ Cons: Same day turnaround if issues
│  └─ Firewall team consideration: Acceptable coverage?
│
└─ Option C: Monday morning (8:00 UTC)
   ├─ Pros: Full team available, all week to fix issues
   ├─ Cons: Conflicts with app deployment timeline
   └─ App team consideration: Can deadline be moved to Monday?

Step 3: If teams can't agree (escalate to L2)
├─ App lead talks to LB lead
├─ DISCUSSION:
│  ├─ "Why Friday? Is it business requirement or just convenient?"
│  ├─ "What specific risks exist on Friday afternoon?"
│  ├─ "Can we mitigate risks (extra on-call, automated rollback)?"
│  └─ "What is acceptable risk level for each team?"
│
└─ RESOLUTION ATTEMPT: "Friday 8:00 UTC if app team briefs support"

Step 4: If still can't agree (escalate to L3)
├─ Manager decision: "Approve Friday change with extra mitigation"
├─ Mitigation package:
│  ├─ Extend on-call window Friday evening & Saturday
│  ├─ Have automated rollback procedure documented
│  ├─ Increase monitoring during weekend
│  └─ Post-implementation review Monday morning
│
└─ APPROVED: Friday 15:00 UTC with mitigations
```

### 9.2 Escalation Decision Tree

```
CONFLICT ESCALATION DECISION TREE

START: Teams disagree on approach/timing/resources

├─ STEP 1: Technical/tactical issue?
│  ├─ YES → Can we find technical solution?
│  │  ├─ YES → Team discusses & decides → END
│  │  └─ NO → Continue to Step 2
│  │
│  └─ NO → Continue to Step 2
│
├─ STEP 2: Disagreement fundamental or solvable?
│  ├─ SOLVABLE → LB team (neutral party) facilitates discussion
│  │  ├─ Solution found → Teams decide → END
│  │  └─ No solution → Continue to Step 3
│  │
│  └─ FUNDAMENTAL → Continue to Step 3
│
├─ STEP 3: Does decision need manager input?
│  ├─ No, teams can compromise → Go back to Step 2 mediation
│  │
│  ├─ YES (resource / timeline / risk tradeoff) → Escalate to L2
│  │  ├─ App Lead ↔ LB Lead ↔ Firewall Lead (manager level)
│  │  ├─ Manager decides: "Who wins? Or what's compromise?"
│  │  │  ├─ Decision made → END (teams implement)
│  │  │  └─ Still unresolved → Continue to Step 4
│  │  │
│  │  └─ Escalate to L3 if still unresolved
│  │
│  └─ Continue to Step 4
│
├─ STEP 4: Requires executive/strategic decision?
│  ├─ YES → Escalate to Infrastructure Manager
│  │  ├─ Manager + team leads in room
│  │  ├─ Manager hears both sides, makes final call
│  │  ├─ Decision: "We will do [Option X] because [business reason]"
│  │  └─ Teams align and execute → END
│  │
│  └─ NO → Should have been resolved at Step 3

ESCALATION TIME LIMITS:
├─ Step 1-2: 30 minutes (team discussion)
├─ Step 3: 24 hours (manager consultation)
├─ Step 4: 48 hours (executive decision)
└─ If not resolved in 48 hours: IC or executive sponsor makes call

RULE: Never let team conflict block critical change
└─ If teams can't agree and change is needed: Manager decides
```

### 9.3 SLA Agreements Between Teams

**Service Level Agreements:**

```
INTER-TEAM SLA AGREEMENT
Effective: 2026-12-18
Review Date: 2027-12-18

LB TEAM SLA TO APP TEAM:
├─ Virtual server availability: 99.95% uptime annually
├─ Health check response: < 10 seconds to detect failure
├─ Failover time (standby activation): < 30 seconds
├─ Configuration change implementation: Within 24 hours of approval
├─ Incident response: Page within 15 minutes of alert
├─ Change communication: Notify 1 week before changes (non-emergency)

APP TEAM SLA TO LB TEAM:
├─ Health check endpoint: Available 24/7
├─ Health check response time: < 1 second
├─ Application availability: 99.9% uptime annually
├─ Notify LB before app changes: 48 hours notice (non-emergency)
├─ Coordinate deployment: Schedule with LB (don't deploy without notice)
├─ Incident response: Respond to page within 15 minutes

FIREWALL TEAM SLA TO LB/APP TEAMS:
├─ Rule deployment: Within 24 hours of CAB approval
├─ Rule testing: Verify rules work before marking complete
├─ Emergency rules: Deployed within 4 hours
├─ DDoS protection: Monitor 24/7, alert on detected attack
├─ Documentation: Updated within 48 hours of change

CONSEQUENCES FOR SLA BREACH:
├─ First breach: Informal discussion, understand root cause
├─ Second breach: Formal review with team leads
├─ Third breach: Escalate to management, root cause analysis required
├─ Systemic breach: Team structure/process review

EXEMPTIONS (SLAs don't apply):
├─ Hardware failure (unplanned outages beyond our control)
├─ Emergency changes (security incidents, data loss prevention)
├─ Customer-caused issues (misconfigurations, unauthorized changes)
├─ Maintenance windows (scheduled downtime approved by all teams)

SIGNED BY:
LB Lead: _____________ Date: 2026-12-18
App Lead: _____________ Date: 2026-12-18
Firewall Lead: _____________ Date: 2026-12-18
Manager: _____________ Date: 2026-12-18
```

---

## 10. BEST PRACTICES & LESSONS LEARNED

### 10.1 What Works Well (Case Studies)

**Case Study 1: Successful High-Availability Implementation**

```
PROJECT: SharePoint High Availability Upgrade
Completed: 2026-11-15
Status: SUCCESS (zero downtime, all teams aligned)

SITUATION:
- Production SharePoint serving 5,000 users
- Single load balancer (no failover)
- Need to implement HA before Q1 (compliance requirement)
- Teams had history of coordination issues

WHAT WORKED WELL:

1. Clear ownership & communication
   ├─ LB team owned: LB failover configuration
   ├─ App team owned: Application configuration
   ├─ Firewall team owned: HA traffic rules
   ├─ All teams aware: Who owned what
   └─ RESULT: No surprises during implementation

2. Extensive pre-testing
   ├─ Failover tests in lab: 20+ test cases
   ├─ Staging environment: Matched production exactly
   ├─ Both teams present during staging tests
   ├─ Issues discovered in lab, fixed before production
   └─ RESULT: Zero production issues

3. Regular synchronization meetings
   ├─ Weekly design review (40 min)
   ├─ Weekly status update (20 min)
   ├─ Pre-deployment war room (day before)
   ├─ Post-deployment debrief (day after)
   └─ RESULT: Everyone informed, surprises prevented

4. Documentation-first approach
   ├─ Design documented before coding
   ├─ Change requests detailed and specific
   ├─ Failover procedures documented step-by-step
   ├─ Configuration backed up and version controlled
   └─ RESULT: Easy to train others, easy to repeat

5. Gradual traffic ramp
   ├─ Failover: 1 server at a time (not all at once)
   ├─ Each server: Tested before full traffic
   ├─ Monitoring: Real-time dashboards during ramp
   ├─ Rollback: One step back if any issues
   └─ RESULT: Issues caught early, easy to fix

LESSONS LEARNED:

✓ DO: Meet regularly (even if just 20 min status)
✓ DO: Test thoroughly in non-prod before production
✓ DO: Document as you design (not after)
✓ DO: Involve all teams in design decisions
✗ DON'T: Assume things will work in production without testing
✗ DON'T: Deploy during night shift (too few people to help)
✗ DON'T: Skip the post-deployment review (learn from experience)

METRICS:
├─ Deployment time: 2 hours (planned: 2 hours) ✓
├─ Issues discovered: 0 in production ✓
├─ Failover success rate: 100% ✓
├─ Post-implementation stability: 30 days, 0 issues ✓
└─ Team satisfaction: High ("well-coordinated effort")
```

**Case Study 2: Security Incident Response**

```
INCIDENT: DDoS Attack on Public-Facing App
Date: 2026-11-20
Duration: 45 minutes (detection to mitigation)
Impact: Briefly visible to customers, then resolved
Result: SUCCESS (good coordination prevented service loss)

SITUATION:
- DDoS attack detected by firewall at 14:00 UTC
- Attack targeting load balancer VIP
- Attackers using multiple botnets
- Service could be degraded or down within minutes

COORDINATION THAT WORKED:

1. Immediate multi-team activation
   ├─ Firewall: Detected attack, immediately escalated
   ├─ LB team: Paged within 2 minutes of detection
   ├─ App team: Paged within 2 minutes of detection
   ├─ IC: Activated war room immediately
   └─ RESULT: Response within 5 minutes

2. Clear information sharing
   ├─ Firewall shared: Attack pattern, source IPs, volume
   ├─ LB shared: Connection counts, latency impact
   ├─ App shared: Error rates, response times
   ├─ All on shared dashboard (everyone seeing same data)
   └─ RESULT: No confusion about severity or root cause

3. Decisive mitigation actions
   ├─ Firewall: Enabled stricter rate limiting
   ├─ LB: Activated emergency failover rules
   ├─ Both teams: Changed DDoS protection from "moderate" to "aggressive"
   ├─ Coordinated: All changes at same time
   └─ RESULT: Attack impact reduced by 90% within 15 minutes

4. Customer communication
   ├─ IC: Status page updated every 5 minutes
   ├─ Support: Briefed on situation and ETA
   ├─ Executives: Updated on progress
   ├─ Users: Briefly saw slowness, then service normalized
   └─ RESULT: Trust maintained, customers understood

5. Post-incident learning
   ├─ RCA performed within 24 hours
   ├─ All teams participated (what worked, what didn't)
   ├─ DDoS protection rules updated for future
   ├─ Documentation updated with new mitigation playbook
   └─ RESULT: Ready for next attack

LESSONS LEARNED:

✓ DO: Have emergency playbook ready (ours was tested)
✓ DO: Activate all teams immediately (don't wait for confirmation)
✓ DO: Use shared dashboard (everyone sees same picture)
✓ DO: Communicate with users (reduces panic)
✓ DO: Debrief same day (while memories fresh)
✗ DON'T: Wait for manager approval (escalate rapidly)
✗ DON'T: Deploy untested emergency rules (ours were tested)

METRICS:
├─ Detection to mitigation: 15 minutes ✓
├─ Service impact duration: <5 minutes ✓
├─ Attack volume handled: 500% of normal ✓
├─ Customer complaints: Minimal (situation understood)
└─ Team confidence: High ("we can handle attacks")
```

### 10.2 Common Mistakes & Prevention

```
COMMON MISTAKE #1: Deploying without notifying other teams

What happened:
├─ App team deployed new application Friday 15:00 UTC
├─ Didn't tell LB team about new ports (8080, 8081)
├─ Firewall rules weren't opened for new traffic
├─ Users got "connection refused" errors

RESULT: 30-minute outage, manual firewall rule addition required

HOW TO PREVENT:
├─ RULE: Deploy checklist includes "Notify LB team 48h before"
├─ RULE: Deploy checklist includes "Notify Firewall team 48h before"
├─ AUTOMATION: Ticket system prevents approval without notifying other teams
├─ PROCESS: "Deployment requires sign-off from LB and Firewall leads"
└─ MONITOR: Audit log of deployments without notification

COMMON MISTAKE #2: Incorrect health check configuration

What happened:
├─ LB health check configured to test /health endpoint
├─ App team configured endpoint to require authentication
├─ Health checks failed (503 auth error)
├─ LB kept marking pool members down even though app was running

RESULT: Intermittent service failures, users couldn't connect reliably

HOW TO PREVENT:
├─ REQUIREMENT: "Health check must be accessible without auth"
├─ REQUIREMENT: "Health check response time < 1 second"
├─ TESTING: Both teams test health checks in lab before production
├─ DOCUMENTATION: Health check requirements in deployment guide
└─ AUTOMATION: Deployment blocked if health check not tested

COMMON MISTAKE #3: Firewall rule change breaking application

What happened:
├─ Firewall team added new rule to block certain traffic
├─ Rule was intended to block security threat
├─ But rule also blocked legitimate application traffic
├─ App team didn't discover issue until users complained

RESULT: 2-hour troubleshooting session, emergency rule modification

HOW TO PREVENT:
├─ REQUIREMENT: Firewall team notifies App team of all new rules
├─ REQUIREMENT: App team tests new rules in staging before production
├─ COORDINATION: Deployment day includes "app team verification"
├─ COMMUNICATION: Pre-deployment briefing (what traffic will be affected)
└─ MONITORING: Dashboard alert for new rule violations

COMMON MISTAKE #4: Insufficient testing in staging

What happened:
├─ LB configuration tested in lab only
├─ Staging environment had different network setup
├─ Failover behavior different in staging
├─ Failover in production didn't work as expected
├─ Had to manually fix during incident

RESULT: Unplanned downtime, stressful incident

HOW TO PREVENT:
├─ STANDARD: Staging must be production-like (same network, same hardware)
├─ STANDARD: Test in staging before production (non-negotiable)
├─ REQUIREMENT: Both teams sign off on staging tests
├─ DOCUMENTATION: "Staging matches production in these ways..."
└─ PROCESS: Checklist: "Staging testing complete" before prod deployment

COMMON MISTAKE #5: Poor communication during incidents

What happened:
├─ Firewall team discovered rule was blocking traffic
├─ App team thought firewall was down
├─ LB team didn't know what was happening
├─ 15 minutes wasted on miscommunication

RESULT: Longer incident duration, higher user impact

HOW TO PREVENT:
├─ STANDARD: War room with all teams during P1/P2
├─ STANDARD: Shared dashboard (everyone sees same metrics)
├─ STANDARD: Status updates every 5-15 minutes (depending on severity)
├─ REQUIREMENT: Incident commander moderates communication
└─ RULE: "Assume nothing, ask questions, confirm understanding"
```

### 10.3 Communication Anti-Patterns (What NOT to Do)

```
ANTI-PATTERN #1: Siloed Teams ("Not my problem")

Symptoms:
├─ Firewall team makes changes without telling App team
├─ App team deploys without telling LB team
├─ No pre-deployment coordination meetings
├─ Teams discover issues when users complain

ROOT CAUSE:
├─ No clear ownership boundaries
├─ No documentation of dependencies
├─ No formal change coordination process

CONSEQUENCES:
├─ Outages from misconfiguration
├─ Longer incident resolution (teams don't know each other's status)
├─ Blame games (finger-pointing instead of collaboration)

SOLUTION:
├─ OWNERSHIP: Clear documentation of "who owns what"
├─ DEPENDENCIES: Document "this team depends on that team for X"
├─ PROCESS: Mandatory cross-team approval for certain changes
├─ COMMUNICATION: Regular sync meetings (even just 20 minutes)

ANTI-PATTERN #2: Poor Documentation ("I'll remember, no need to write it down")

Symptoms:
├─ Configuration changes not documented
├─ Health check requirements not written down
├─ Firewall rules exist but no one knows why
├─ New team members can't onboard (no procedures)

ROOT CAUSE:
├─ Time pressure (we'll document later)
├─ Assumption (I'll remember this forever)
├─ No enforcement (documentation not required)

CONSEQUENCES:
├─ Knowledge walks out door when person leaves team
├─ Configuration becomes "black box" (no one dares touch it)
├─ Troubleshooting takes longer (no context available)

SOLUTION:
├─ REQUIREMENT: Every change requires documentation
├─ TEMPLATE: Standard format for all documentation
├─ AUTOMATION: Ticket system won't close without documentation
├─ REVIEW: Documentation reviewed as part of change approval

ANTI-PATTERN #3: Inadequate Testing ("It should work...")

Symptoms:
├─ Configuration tested in production only
├─ No staging environment validation
├─ Assumptions made instead of verification
├─ Issues discovered during outage

ROOT CAUSE:
├─ Time pressure ("we don't have time to test")
├─ Confidence ("I know this will work")
├─ No test environment available

CONSEQUENCES:
├─ Production outages that could have been prevented
├─ Crisis management instead of change management
├─ User impact from configuration mistakes

SOLUTION:
├─ STANDARD: Staging environment must exist and be used
├─ REQUIREMENT: All changes tested before production
├─ PROCESS: Testing checklist signed off before deployment
├─ LEADERSHIP: "It's faster to test than to fix production outages"

ANTI-PATTERN #4: Reactive vs. Proactive ("Let's wait and see")

Symptoms:
├─ No pre-deployment coordination meetings
├─ Teams learn about changes only after they're deployed
├─ Issues come as surprises
├─ Post-incident scrambling instead of prevention

ROOT CAUSE:
├─ No process (we just deploy when ready)
├─ No time (we don't have time for meetings)
├─ No visibility (teams don't know what others are doing)

CONSEQUENCES:
├─ Avoidable outages
├─ Inter-team finger-pointing
├─ Stress and long hours during incidents

SOLUTION:
├─ PROCESS: Pre-deployment meetings mandatory
├─ COMMUNICATION: Weekly status updates (non-negotiable)
├─ VISIBILITY: Shared change calendar (see what other teams are doing)
├─ DISCIPLINE: Stick to process even when busy

ANTI-PATTERN #5: No Clear Escalation Path ("I don't know who to call")

Symptoms:
├─ During incidents, unclear who makes decisions
├─ Teams waiting for permission that never comes
├─ Decisions delayed while figuring out org structure

ROOT CAUSE:
├─ No documented escalation path
├─ Unclear authority levels
├─ No decision-making framework

CONSEQUENCES:
├─ Longer incidents (waiting for decisions)
├─ Mitigations delayed (unclear if we have authority)
├─ Frustration (teams feel powerless)

SOLUTION:
├─ DOCUMENTATION: Clear escalation tree (who escalates to whom)
├─ AUTHORITY: Document who can make which decisions
├─ FRAMEWORK: Decision criteria (when to escalate, when to decide locally)
└─ TRAINING: Everyone knows when to escalate and to whom
```

### 10.4 Tools & Automation Improving Coordination

```
TOOLS THAT IMPROVE CROSS-TEAM COORDINATION:

1. SHARED MONITORING DASHBOARD
   What: Single pane of glass showing all systems
   Benefits:
   ├─ All teams seeing same metrics (no confusion)
   ├─ Early detection of issues
   ├─ Clear cause-and-effect relationships
   ├─ Faster incident diagnosis
   Tools: Grafana, DataDog, New Relic, Splunk

2. CENTRALIZED CHANGE MANAGEMENT SYSTEM
   What: CAB workflow, approval tracking, change documentation
   Benefits:
   ├─ All changes tracked in one place
   ├─ Automatic notifications to other teams
   ├─ Clear approval status
   ├─ Change history for audits
   Tools: ServiceNow, Jira, Azure DevOps

3. CONFIGURATION VERSION CONTROL (Git)
   What: All LB/firewall/app configs in Git repo
   Benefits:
   ├─ Track changes over time
   ├─ Easy rollback if needed
   ├─ Code review process (like app development)
   ├─ Automatic deployment to test environments
   Tools: Git, GitOps (FluxCD, ArgoCD), Terraform

4. AUTOMATED TESTING FRAMEWORK
   What: Automated tests for LB config, firewall rules, app connectivity
   Benefits:
   ├─ Catch issues before production deployment
   ├─ Confidence in changes
   ├─ Regression testing (verify old things still work)
   ├─ Faster deployment cycle
   Tools: Terratest, ServerSpec, Health check automation

5. INCIDENT MANAGEMENT SYSTEM
   What: Track incidents, track on-call, automate notifications
   Benefits:
   ├─ Automatic page to on-call engineer
   ├─ Incident history (lessons learned)
   ├─ Timeline tracking (SLA monitoring)
   ├─ Post-incident tracking (action items)
   Tools: PagerDuty, Opsgenie, VictorOps

6. COMMUNICATIONS INTEGRATION
   What: Incidents/changes automatically post to Slack/Teams
   Benefits:
   ├─ Teams immediately aware of incidents
   ├─ Shared context in chat
   ├─ Easier to @mention people
   ├─ Chat history = incident record
   Integrations: PagerDuty→Slack, ServiceNow→Teams

7. RUNBOOK AUTOMATION
   What: Procedure documentation + clickable steps
   Benefits:
   ├─ Less human error
   ├─ Faster incident response
   ├─ Training tool (new people learn procedures)
   ├─ Logged action trail (audit trail)
   Tools: Rundeck, Ansible, custom scripts

RECOMMENDED TOOL STACK FOR F5/FIREWALL ENVIRONMENT:

Change Management:
├─ ServiceNow CAB workflow
├─ Jira for tracking
└─ Git for config version control

Monitoring:
├─ Grafana for dashboards
├─ Prometheus/Telegraf for metrics
└─ Elasticsearch for log aggregation

Incident Management:
├─ PagerDuty for on-call + escalation
├─ Slack integration for notifications
└─ ServiceNow for incident tracking

Automation:
├─ Terraform for LB/Firewall config as code
├─ Ansible for application deployment
└─ Custom scripts for health check testing

Documentation:
├─ Confluence for runbooks
├─ Git README files for config documentation
└─ Miro/Lucidchart for architecture diagrams
```

### 10.5 Quarterly/Annual Team Sync Best Practices

```
QUARTERLY CROSS-TEAM SYNC MEETING
Duration: 90 minutes
Attendees: All team leads + managers
Frequency: Every 3 months (usually first week of quarter)

AGENDA:

1. QUARTERLY REVIEW (20 min)
   ├─ Metrics from last quarter:
   │  ├─ Availability (target: 99.95%)
   │  ├─ Incident count (trend: should decrease)
   │  ├─ MTTR (mean time to resolution - should decrease)
   │  ├─ Change success rate (target: 100%, meaning no rollbacks)
   │  └─ SLA compliance (all teams should exceed SLA)
   │
   ├─ Compare to goals:
   │  ├─ Are we hitting targets?
   │  ├─ What's driving any misses?
   │  └─ Trend analysis (better or worse than last quarter?)
   │
   └─ Celebrate wins (acknowledge good work)

2. INCIDENT RETROSPECTIVES (30 min)
   ├─ Review significant incidents (P1/P2 from last quarter)
   ├─ For each incident:
   │  ├─ What was the root cause?
   │  ├─ How could we have prevented it?
   │  ├─ Are action items complete?
   │  └─ Did we learn anything?
   │
   ├─ Identify patterns:
   │  ├─ Are we seeing recurring issues?
   │  ├─ Are certain teams involved in every incident?
   │  └─ What systemic changes could help?
   │
   └─ Assign preventive actions

3. PROCESS IMPROVEMENTS (20 min)
   ├─ What's working well (keep doing it)?
   │  ├─ Coordination process?
   │  ├─ Testing procedures?
   │  ├─ Documentation?
   │  └─ Tools/automation?
   │
   ├─ What's not working (stop doing it)?
   │  ├─ Coordination bottlenecks?
   │  ├─ Approval delays?
   │  ├─ Communication gaps?
   │  └─ Understaffed areas?
   │
   └─ Vote on process changes for next quarter

4. STAFFING & TRAINING (10 min)
   ├─ Are teams adequately staffed?
   ├─ Are there skill gaps?
   ├─ Training needs:
   │  ├─ New team members?
   │  ├─ New tools/technologies?
   │  └─ Cross-training (LB team learning firewall)?
   │
   └─ Plan training for next quarter

5. PLANNING (10 min)
   ├─ Next quarter planned changes:
   │  ├─ Infrastructure upgrades?
   │  ├─ Application deployments?
   │  └─ Security updates?
   │
   ├─ Forecast resource needs:
   │  ├─ Will we need extra on-call coverage?
   │  ├─ Budget for new tools?
   │  └─ Hiring needs?
   │
   └─ Agree on quarterly goals

ANNUAL TEAM REVIEW (Full day)
Timing: January (start of year) or October (mid-year)
Attendees: All team leads + managers + executive sponsor

TOPICS:

1. Annual metrics review (60 min)
   ├─ Availability (rolling 12-month)
   ├─ Incident trends
   ├─ Lessons learned count
   ├─ Change success rate
   └─ Compare to industry benchmarks

2. Infrastructure roadmap (60 min)
   ├─ What needs upgrading?
   ├─ What's end-of-life?
   ├─ Budget priorities
   └─ Timeline planning

3. Team structure review (45 min)
   ├─ Are team sizes right?
   ├─ Are roles clear?
   ├─ Hiring/attrition analysis
   └─ Compensation review

4. Collaboration effectiveness (30 min)
   ├─ Score: How well do teams work together? (1-10)
   ├─ What could be better?
   ├─ Specific actions to improve
   └─ Executive support needed?

5. Strategy & goals for next year (45 min)
   ├─ Availability targets
   ├─ Incident reduction goals
   ├─ Automation/tool investments
   ├─ Training investments
   └─ Budget allocation

POST-MEETING ACTIONS:
├─ Minutes documented and shared
├─ Action items assigned with due dates
├─ Goals communicated to teams
├─ Celebrate progress and team efforts
└─ Schedule next sync (3 months later)

TEMPLATE: TEAM SYNC SCORECARD

QUARTERLY METRICS:
├─ Availability: 99.98% ✓ (Target: 99.95%)
├─ Incidents: 2 (Down from 4 last quarter) ✓
├─ MTTR: 25 min avg (Down from 35 min) ✓
├─ Change success: 100% (No rollbacks) ✓
├─ SLA compliance: 100% (All teams met SLA) ✓

PROCESS EFFECTIVENESS:
├─ Change coordination: Good (some delays in approvals)
├─ Incident communication: Good (war room very effective)
├─ Documentation: Fair (needs improvement)
├─ Testing procedures: Good (staging caught most issues)

TEAM HEALTH:
├─ Staffing: Adequate (slight shortage in firewall)
├─ Training: Some new people onboarded
├─ Morale: High (team happy, good collaboration)
├─ Turnover: 0 (good retention)

GOALS FOR NEXT QUARTER:
├─ Availability: 99.99% (stretch goal)
├─ Incidents: < 2 (reduce further)
├─ Documentation: 100% of changes documented
├─ Automation: Implement runbook system
└─ Training: Cross-train 2 people on each team
```

---

## CONCLUSION

This guide provides a framework for effective cross-team coordination between Load Balancer & Firewall teams and Application & Server teams. Key success factors:

1. **Clear Communication** - Regular sync meetings, shared dashboards, documented procedures
2. **Defined Ownership** - Each team knows what they own, teams know their dependencies
3. **Thorough Testing** - Lab + staging + production test procedures before changes
4. **Change Discipline** - CAB process, approval workflow, careful rollout procedures
5. **Incident Response** - War room activation, clear escalation, rapid communication
6. **Documentation** - Version control, runbooks, configuration documentation
7. **Continuous Improvement** - Quarterly reviews, lessons learned, process refinement

**Most Important Rule:** Teams succeed together when they communicate early and often. Prevent problems through coordination rather than reacting to crises.

---

---

## Related Documentation

The following guides complement this cross-team coordination framework:

- **[Project Performance Targets](../project-flowchart-workspace/project-flowchart/docs/guide/project-performance-targets.md)** — Performance metrics and SLA targets that teams coordinate around
- **[Infrastructure Tier Configuration Guide](../TIER_CONFIGURATION_GUIDE.md)** — Specific configurations LB/firewall and app/server teams implement
- **[Load Testing Scenarios](../project-flowchart-workspace/project-flowchart/docs/guide/testing-milestones-framework.md)** — Testing procedures teams execute together
- **[Disaster Recovery Testing](../project-flowchart-workspace/project-flowchart/docs/guide/project-performance-targets.md#disaster-recovery-testing)** — DR exercises requiring multi-team coordination
- **[Procurement & Deployment Delays](../Procurement-Deployment-Delays.md)** — How to communicate delays across teams
- **[Wireless Infrastructure Planning](../Wireless-WAP-Deployment-Guide.md)** — WiFi/network planning requiring LB and app team input

---

**Document Version:** 1.0  
**Last Updated:** 2026-12-18  
**Next Review:** 2027-06-18  
**Maintained By:** Infrastructure Operations Team

For questions or updates to this guide, contact: [Infrastructure Manager]
