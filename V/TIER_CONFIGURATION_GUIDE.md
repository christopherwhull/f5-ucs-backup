# Infrastructure Tier Configuration Guide
## Citrix VDI + F5 Load Balancer Implementation

**Project:** RRCX-VDI-F5-US  
**Last Updated:** 2026-12-18  
**Classification:** CONFIDENTIAL - Rolls-Royce proprietary

---

## Overview

This guide provides detailed configuration examples for deploying Citrix VDI and F5 load balancer infrastructure across three operational tiers:
- **Development/Test (DEV):** Low-cost, minimal redundancy for validation
- **Staging (STG):** Partial redundancy, matches production patterns
- **Production (PROD):** Full redundancy, enterprise-grade resilience

Each section includes configuration parameters, formulas, code snippets, and tier-specific tuning recommendations.

---

## Related Documentation

This configuration guide implements the performance targets and architectural patterns defined in:

- **[Project Performance Targets](./project-flowchart-workspace/project-flowchart/docs/guide/project-performance-targets.md)** — Performance targets and SLA definitions that drive these configurations
- **[Cross-Team Coordination Guide](./docs/CROSS-TEAM-COORDINATION-GUIDE.md)** — How LB/firewall and app/server teams coordinate around these configurations
- **[Load Testing Procedures](./project-flowchart-workspace/project-flowchart/docs/guide/testing-milestones-framework.md)** — Testing these configurations under load
- **[Disaster Recovery Testing](./project-flowchart-workspace/project-flowchart/docs/guide/project-performance-targets.md#disaster-recovery-testing)** — Validating failover configurations

---

## 1. F5 Load Balancer Configuration Examples

### 1.1 Health Check Configuration

Health checks monitor backend server availability and trigger failover logic. Configuration varies by environment criticality.

#### DEV Tier - Lenient Health Checks
```
Health Check: Citrix-Servers-HTTP
Type: HTTP
Destination: /Citrix/Resources/Default/logon.aspx
Port: 80
Interval: 30 seconds
Timeout: 10 seconds
Retry Attempts: 3
Unhealthy Threshold: 3 consecutive failed checks
Healthy Threshold: 2 consecutive successful checks

Threshold Calculation:
- Time to mark unhealthy: 3 failures × 30s interval = 90 seconds
- Time to mark healthy: 2 successes × 30s interval = 60 seconds
- Acceptable response variance: ±5 seconds
```

#### STG Tier - Moderate Health Checks
```
Health Check: Citrix-Servers-HTTPS
Type: HTTPS
Destination: /Citrix/Resources/Default/logon.aspx
Port: 443
Interval: 15 seconds
Timeout: 5 seconds
Retry Attempts: 2
Unhealthy Threshold: 2 consecutive failed checks
Healthy Threshold: 3 consecutive successful checks

Threshold Calculation:
- Time to mark unhealthy: 2 failures × 15s interval = 30 seconds
- Time to mark healthy: 3 successes × 15s interval = 45 seconds
- Acceptable response variance: ±2 seconds
- Expected detection time: ~30-45 seconds

HTTPS Certificate Verification:
- Validate certificate chain: Yes
- Verify hostname: Yes
- Allowed certificate expiry drift: 7 days (warning threshold)
```

#### PROD Tier - Aggressive Health Checks
```
Health Check: Citrix-Servers-HTTPS-HA
Type: HTTPS with TCP + HTTP layer
Destination: /Citrix/Resources/Default/logon.aspx
Port: 443
Primary Interval: 10 seconds
Secondary TCP Interval: 5 seconds (TCP-only fallback)
Timeout: 3 seconds
Retry Attempts: 1
Unhealthy Threshold: 1 consecutive failed check (TCP fail = immediate unhealthy)
Healthy Threshold: 4 consecutive successful checks

Threshold Calculation:
- Time to mark unhealthy: 1 failure × 10s interval = 10 seconds (TCP path: 5s)
- Time to mark healthy: 4 successes × 10s interval = 40 seconds
- Acceptable response variance: ±1 second
- Expected detection time: 10-15 seconds (sub-30s SLA)

Production Health Check Profile:
- Dual-layer detection: HTTP layer + TCP layer
- TCP fallback active after 2 consecutive HTTP timeouts
- Alert threshold: Mark degraded after 1 failed check, unhealthy after 2
- Send syslog alerts on state changes
- Integrate with monitoring dashboard (threshold: <85% healthy pool members)

HTTPS Certificate Verification:
- Validate certificate chain: Yes
- Verify hostname: Yes
- Allowed certificate expiry drift: 2 days (critical alert at 7 days)
- CRL check: Enabled with 24-hour cache
```

---

### 1.2 Session Affinity / Sticky Sessions

Citrix sessions require affinity to route client requests to the same backend server.

#### DEV Tier - Simple Affinity
```
Persistence Profile: Citrix-Persistence
Type: Cookie-based
Cookie Name: BIGipServerCitrix
Cookie Timeout: 3600 seconds (1 hour)
Cookie Path: /
Persistence Mode: Source IP + Cookie (hybrid)
Timeout: 1800 seconds (30 minutes idle)

Configuration:
ltm persistence cookie {
    Citrix-Persistence {
        cookie name BIGipServerCitrix
        cookie max-age 3600
        defaults-from http
        expiration notset
        httponly disabled
        secure disabled
    }
}

Routing Logic:
- If existing cookie exists AND backend member healthy → use cookie target
- If cookie absent OR target unhealthy → use source IP hash
- If source IP hash target unhealthy → use least-connection
```

#### STG Tier - Enhanced Affinity with Fallback
```
Persistence Profile: Citrix-Persistence-STG
Type: HTTPS Cookie + Source IP Hash
Primary Method: HTTPS Cookie (encrypted)
Secondary Method: Source IP Hash
Tertiary Method: Least-connection

Cookie Configuration:
- Cookie Name: BIGipServerCitrixSTG
- Cookie Domain: .vdi.example.com
- Cookie Path: /Citrix/
- Cookie Timeout: 7200 seconds (2 hours)
- Secure Flag: Yes (HTTPS only)
- HttpOnly Flag: Yes (prevent JavaScript access)
- SameSite Attribute: Lax

Idle Timeout: 3600 seconds (1 hour)
Connection Limit per Session: 50 concurrent connections
Affinity Priority Queue:
1. Existing encrypted cookie + member healthy
2. Source IP hash + member healthy
3. Least-connection + available members

Configuration Template (tmsh):
ltm persistence ssl {
    Citrix-Persistence-STG {
        defaults-from ssl
        timeout 7200
        match-across-services enabled
        match-across-virtuals enabled
    }
}

ltm persistence source-addr {
    Citrix-SourceIP-STG {
        defaults-from source_addr
        timeout 3600
        match-across-services enabled
        netmask 255.255.255.0
    }
}

Failover Scenario:
- Member A failure detected
- Active sessions on Member A: attempt reassignment to nearest member (priority: same subnet)
- New requests: redirect to available member
- Grace period: 60 seconds to reconnect to original member if recovered
```

#### PROD Tier - Multi-Layer Persistence with Monitoring
```
Persistence Profile: Citrix-Persistence-HA
Primary Method: HTTPS Session Cookie (encrypted, secure)
Secondary Method: Source IP Hash (Class C subnet granularity)
Tertiary Method: Least-connection (with connection limit checks)
Fallback Method: Persistence timeout with graceful cleanup

Master Persistence Configuration:
Cookie:
  - Name: BIGipServerCitrixHA
  - Encryption: AES-256 (using F5 key)
  - Domain: .vdi.example.com
  - Path: /Citrix/Resources/
  - Timeout: 14400 seconds (4 hours, matches Citrix session timeout)
  - Secure: Yes
  - HttpOnly: Yes
  - SameSite: Strict
  - Regenerate on each request: Yes (security)

Source IP Hash:
  - Netmask: 255.255.255.0 (Class C subnets)
  - Mask Alternative: 255.255.0.0 (for distributed remote offices)
  - Timeout: 7200 seconds (2 hours)
  - Match across virtuals: Yes

Connection Limits per Member:
  - Max connections: 1000 per member
  - Max TCP connections: 2000 per member
  - Soft limit trigger: 850 connections → start connection draining
  - Hard limit trigger: 1000 connections → reject new sessions with 503

Advanced Features:
- Session Replication: Enable for HA pair (Session state sync to standby F5)
- Connection Mirroring: Mirror all TCP connections to standby F5 (sub-second failover)
- Persistence Entry TTL: 86400 seconds (24 hours) with cleanup on expiry

Configuration (tmsh):
ltm persistence ssl {
    Citrix-Persistence-HA {
        defaults-from ssl
        timeout 14400
        match-across-services enabled
        match-across-virtuals enabled
    }
}

ltm virtual Citrix-VDI-443 {
    destination 10.50.1.10:443
    ip-protocol tcp
    mask 255.255.255.255
    persist {
        Citrix-Persistence-HA {
            default yes
        }
    }
    pool Citrix-Servers-PROD
    rules {
        Citrix-Affinity-Rule
    }
    sourceAddressTranslation {
        type automap
    }
    traffic-matching-criteria Citrix-VDI-Traffic
}

Monitoring & Alerts:
- Track persistence failures: Alert if >5% of requests bypass persistence
- Connection reuse rate: Target >90% (verify via logs)
- Session drift detection: Alert if same client IP seen on >3 members in 60s
- Failover time SLA: <5 seconds from member failure to affinity redirect

Maintenance Drain Procedure:
1. Mark member as "draining" (connection-limit 1)
2. Wait for existing connections to complete (monitor: active connections trend to zero)
3. Wait minimum 300 seconds (allow long-polling to complete)
4. Take member offline
5. Log drain duration and final connection count
```

---

### 1.3 Rate Limiting Rules Per Tier

Rate limiting prevents resource exhaustion and DDoS impact. Configuration varies by environment SLA.

#### DEV Tier - Permissive Rate Limiting
```
Rate Limit Profile: Citrix-RateLimit-DEV

Global Limits:
- Requests per second (global): 1000 req/s
- Concurrent connections (global): 500
- Requests per client (10-minute window): 50,000 requests
- New connections per client per minute: 100 connections

Per Virtual Server Limits:
- Max concurrent connections: 500
- Max queued connections: 100
- Queue timeout: 30 seconds

Bypass Conditions:
- Internal subnets (10.0.0.0/8): No rate limiting
- Citrix admin console IPs: No rate limiting
- Monitoring agents: No rate limiting

Configuration (tmsh):
ltm rate-limit {
    Citrix-RateLimit-DEV {
        name Citrix-RateLimit-DEV
        req-rate-limit 1000
        req-rate-limit-duration 1
        req-rate-limit-until-ms 60000
        req-rate-limit-logger disabled
    }
}
```

#### STG Tier - Moderate Rate Limiting with Per-User Tracking
```
Rate Limit Profile: Citrix-RateLimit-STG

Layer 1 - Global Limits:
- Requests per second (global): 2000 req/s
- Concurrent connections (global): 1000
- Burst capacity: 500 additional req/s for 10-second windows

Layer 2 - Per Client IP:
- Requests per minute: 2000 requests
- Requests per 10-minute window: 100,000 requests
- Concurrent connections: 200
- New connections per second: 10

Layer 3 - Per User (from Citrix session):
- Requests per minute: 500 requests
- Concurrent connections: 50
- File upload rate: 100 MB/min

Violation Actions:
- Soft threshold (80%): Log and monitor, no blocking
- Hard threshold (100%): Return HTTP 429 (Too Many Requests)
- Delay response: Add 100ms latency on violation
- Block duration: 60 seconds

Configuration (tmsh):
ltm rate-limit {
    Citrix-RateLimit-STG {
        name Citrix-RateLimit-STG
        req-rate-limit 2000
        req-rate-limit-duration 1
        req-rate-limit-logger enabled
        
        # Per-client tracking
        req-rate-limit-logger-interval 10
        req-rate-limit-until-ms 60000
    }
}

iRule: Citrix-RateLimit-Enforcement-STG
when CLIENT_ACCEPTED {
    set client_ip [IP::client_addr]
    set rate_limit_key "client_$client_ip"
    
    if {[table lookup -notouch $rate_limit_key] > 200} {
        HTTP::respond 429 content "Rate Limit Exceeded" \
            Retry-After 60
    }
    table incr -notouch $rate_limit_key 1 86400
}
```

#### PROD Tier - Sophisticated Rate Limiting with Smart Traffic Shaping
```
Rate Limit Profile: Citrix-RateLimit-HA

Layer 1 - Global DDoS Protection:
- Requests per second (global): 5000 req/s
- Concurrent connections (global): 5000
- Max burst: 1000 req/s above baseline (30s sustained max)
- DDoS detection: >10x baseline in 60s

Layer 2 - Per Client IP (with Geolocation):
- Requests per minute (default): 5000 req/s
- Requests per minute (suspicious geolocation): 500 req/s
- Concurrent connections (default): 500
- Concurrent connections (suspicious geolocation): 50
- New TCP connections per second: 50

Layer 3 - Per User / Session:
- Requests per minute: 1000 requests
- Concurrent connections: 100
- File upload rate: 500 MB/min
- API call rate: 200 calls/min
- Concurrent file operations: 10

Layer 4 - Per Resource (per URI path):
- /Citrix/Resources/: 10,000 req/min (high-traffic endpoint)
- /Citrix/Apps/Download/: 1000 req/min (bandwidth-limited)
- /Citrix/Sessions/: 500 req/min (state change endpoint)

Violation Actions & Escalation:
- Level 1 (Warning - 70% threshold): Log to syslog, increment counter
- Level 2 (Soft block - 90% threshold): Add 500ms response latency
- Level 3 (Hard block - 100% threshold): HTTP 429 with Retry-After header
- Level 4 (Blacklist - 150% threshold, sustained 5min): 
  - Add to temporary IP blacklist (5-minute duration)
  - Notify SIEM
  - Return HTTP 403 (Forbidden)

Legitimate High-Volume Exceptions:
- Citrix admin accounts: 10x standard limits
- Backup/sync clients: 50x standard limits (pre-approved)
- Monitoring agents: Unlimited
- Internal DC networks (10.0.0.0/8): 2x standard limits

Configuration (tmsh):
ltm rate-limit {
    Citrix-RateLimit-HA {
        name Citrix-RateLimit-HA
        req-rate-limit 5000
        req-rate-limit-duration 1
        req-rate-limit-logger enabled
        req-rate-limit-logger-interval 5
        req-rate-limit-until-ms 300000
    }
}

ltm profile dos {
    Citrix-DDoS-Profile {
        defaults-from dos
        global-client-side-dos-enabled yes
        global-dos-threshold 1000
        global-dos-unit-duration 10
        profile-override-only enabled
    }
}

Advanced iRule: Citrix-RateLimit-Enforcement-HA
when CLIENT_ACCEPTED {
    set client_ip [IP::client_addr]
    set geo_code [GEOIP::country_code]
    set suspicious 0
    
    # Flag suspicious geolocation
    if {$geo_code ni {US CA MX}} { set suspicious 1 }
    
    set rate_limit_key "rl_${client_ip}"
    set rate_limit_val [table lookup -notouch $rate_limit_key]
    
    if {$suspicious} {
        set limit 500
    } else {
        set limit 5000
    }
    
    if {$rate_limit_val > $limit} {
        set violation_level [expr {int(($rate_limit_val / $limit) * 100)}]
        
        if {$violation_level > 150} {
            # Hard blacklist
            table set -mustexist $rate_limit_key blocked 300
            HTTP::respond 403 content "Access Denied"
            return
        } elseif {$violation_level > 100} {
            # HTTP 429
            HTTP::respond 429 Retry-After 60
            return
        } elseif {$violation_level > 90} {
            # Add latency
            after 500
        }
        
        log "Rate limit violation: $client_ip ($violation_level%)"
    }
    
    table incr -notouch $rate_limit_key 1 60
}

Monitoring & Alerting:
- Alert threshold: >20% of clients hitting rate limits in 5-minute window
- SLA metric: <0.5% of legitimate requests dropped due to rate limiting
- Track top 10 rate-limit violators hourly
- Correlate with security incidents
- Automatic escalation: >30 unique IPs hitting limits in 1 minute = investigate
```

---

### 1.4 Connection Timeout Recommendations

#### DEV Tier
```
TCP Timeout (Idle): 300 seconds (5 minutes)
TCP Timeout (Established): 3600 seconds (1 hour)
UDP Timeout: 60 seconds
HTTP Keepalive Timeout: 120 seconds
HTTP Request Timeout: 60 seconds
Session Timeout: 1800 seconds (30 minutes)
```

#### STG Tier
```
TCP Timeout (Idle): 600 seconds (10 minutes)
TCP Timeout (Established): 7200 seconds (2 hours)
UDP Timeout: 120 seconds
HTTP Keepalive Timeout: 300 seconds (5 minutes)
HTTP Request Timeout: 120 seconds
Session Timeout: 3600 seconds (1 hour)
Connection Drain Timeout: 300 seconds (wait for requests to complete)
Pool Member Dequeue Timeout: 60 seconds
```

#### PROD Tier
```
TCP Timeout (Idle): 900 seconds (15 minutes)
TCP Timeout (Established): 14400 seconds (4 hours, matches Citrix session)
UDP Timeout: 240 seconds
HTTP Keepalive Timeout: 600 seconds (10 minutes)
HTTP Request Timeout: 180 seconds (3 minutes)
Session Timeout: 7200 seconds (2 hours, synchronized with Citrix)

Advanced Timeouts:
- Half-close timeout: 30 seconds (FIN_WAIT state)
- TIME_WAIT timeout: 60 seconds (connection closed, waiting for cleanup)
- Reset timeout: 30 seconds (RST received)
- Slow client timeout: 120 seconds (client sending data slowly)

Configuration (tmsh):
ltm profile tcp Citrix-TCP-HA {
    close_wait_timeout 30
    defaults-from tcp
    idle_timeout 900
    keepalive_interval 600
    time_wait_recycle enabled
    time_wait_timeout 60
}
```

---

## 2. Database Connection Pool Examples

### 2.1 Pool Size Recommendations with Formulas

Connection pool sizing formula:
```
Pool Size = (Peak Concurrent Users × Sessions per User × Connections per Session) + Buffer

Peak Concurrent Users = (Total Licensed Users × Peak Concurrency %) / Time Zone Factor
Sessions per User = 1.0 to 2.5 (typical: 1.5)
Connections per Session = 1-3 (typical: 2)
Buffer = 10-20% of calculated size
```

#### DEV Tier Pool Configuration
```
Environment: Development / Testing
Expected Peak Users: 50
Concurrency Factor: 50% (peak = 25 concurrent users)
Sessions per User: 1.0
Connections per Session: 1
Buffer: 20%

Calculation:
Pool Size = ((50 × 50%) × 1.0 × 1) × 1.2 = 30 connections

Configuration - Citrix Database Connection Pool:
Pool Name: Citrix-DB-Pool-DEV
Minimum Connections: 5
Maximum Connections: 30
Optimal Connections: 15
Queue Timeout: 5 seconds
Connection Timeout: 10 seconds
Idle Connection Timeout: 300 seconds (5 minutes)
Max Wait Time: 10 seconds

Connection Validation:
- Validation Query: SELECT 1 (every 30 seconds)
- Validation on Checkout: Yes
- Validation on Return: Yes
- Max Connection Age: 1 hour
- Discard & Reconnect on Failed Validation: Yes

Code Example (C#):
using System.Data.SqlClient;

SqlConnectionStringBuilder builder = new SqlConnectionStringBuilder
{
    DataSource = "citrix-db-dev.example.com",
    InitialCatalog = "CitrixDB",
    UserID = "citrix_user",
    Password = GetSecurePassword(),
    ConnectTimeout = 10,
    Pooling = true,
    Min Pool Size = 5,
    Max Pool Size = 30,
    Connection Lifetime = 3600,
    Connection Idle Timeout = 300
};

SqlConnection conn = new SqlConnection(builder.ConnectionString);

Code Example (Python):
import pyodbc

connection_pool = {
    'driver': '{ODBC Driver 17 for SQL Server}',
    'server': 'citrix-db-dev.example.com',
    'database': 'CitrixDB',
    'uid': 'citrix_user',
    'pwd': '<password>',
    'pool_size': 30,
    'max_overflow': 10,
    'pool_timeout': 5,
    'pool_recycle': 3600,
    'echo': False  # Set to True for debugging
}
```

#### STG Tier Pool Configuration
```
Environment: Staging / Pre-Production
Expected Peak Users: 500
Concurrency Factor: 40% (peak = 200 concurrent users)
Sessions per User: 1.5 (some multitasking)
Connections per Session: 2 (app + reporting)
Buffer: 15%

Calculation:
Pool Size = (200 × 1.5 × 2) × 1.15 = 690 connections
Recommended pool size: 700 connections

Configuration - Citrix Database Connection Pool:
Pool Name: Citrix-DB-Pool-STG
Minimum Connections: 50
Maximum Connections: 700
Optimal Connections: 400
Queue Timeout: 10 seconds
Connection Timeout: 15 seconds
Idle Connection Timeout: 600 seconds (10 minutes)
Max Wait Time: 30 seconds

Connection Validation:
- Validation Query: SELECT 1 FROM dbo.CachedServerData LIMIT 1
- Validation on Checkout: Every 5th connection
- Validation on Return: Every 10th connection
- Max Connection Age: 30 minutes
- Test on Borrow: Enabled
- Test on Return: Enabled
- Test While Idle: Enabled (run every 60 seconds)
- Num Tests Per Eviction Run: 3

Code Example (Java):
import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

HikariConfig config = new HikariConfig();
config.setJdbcUrl("jdbc:sqlserver://citrix-db-stg.example.com;database=CitrixDB");
config.setUsername("citrix_user");
config.setPassword(System.getenv("DB_PASSWORD"));
config.setMaximumPoolSize(700);
config.setMinimumIdle(50);
config.setConnectionTimeout(15000);
config.setIdleTimeout(600000);
config.setMaxLifetime(1800000); // 30 minutes
config.setConnectionTestQuery("SELECT 1");
config.setLeakDetectionThreshold(60000); // 1 minute

HikariDataSource ds = new HikariDataSource(config);

Connection conn = ds.getConnection();
// Use connection
conn.close();
```

#### PROD Tier Pool Configuration
```
Environment: Production
Expected Peak Users: 5000
Concurrency Factor: 35% (peak = 1750 concurrent users)
Sessions per User: 2.0 (multitasking + background tasks)
Connections per Session: 2.5 (app, reporting, maintenance)
Buffer: 10%

Calculation:
Pool Size = (1750 × 2.0 × 2.5) × 1.10 = 9625 connections
Recommended pool size: 10,000 connections (split across multiple databases)

Configuration - Multi-Database Pool Strategy:
Primary Pool: Citrix-DB-Pool-PROD-Primary
- Maximum Connections: 5000
- Minimum Connections: 500
- Optimal Connections: 2500
- Server: citrix-db-primary.example.com (Primary Read/Write)

Read Replica Pool 1: Citrix-DB-Pool-PROD-RO1
- Maximum Connections: 3000
- Minimum Connections: 300
- Optimal Connections: 1500
- Server: citrix-db-read1.example.com (Read-Only Replica)

Read Replica Pool 2: Citrix-DB-Pool-PROD-RO2
- Maximum Connections: 2000
- Minimum Connections: 200
- Optimal Connections: 1000
- Server: citrix-db-read2.example.com (Read-Only Replica)

Connection Validation (All Pools):
- Validation Query: SELECT 1 FROM dbo.Configuration WITH (NOLOCK)
- Validation on Checkout: Yes (every connection)
- Validation on Return: Every 2nd connection (random sampling)
- Max Connection Age: 1 hour
- Idle Connection Timeout: 900 seconds (15 minutes)
- Test While Idle: Enabled (run every 30 seconds)
- Num Tests Per Eviction Run: 5

Connection Failover Logic:
- Primary pool unavailable → automatically switch to Read Replica Pool 1
- Both primary and RO1 unavailable → switch to RO2
- Read operations → distribute across all 3 pools (round-robin)
- Write operations → route to primary only
- Stale reads: Monitor and alert if primary unavailable >30 seconds

Queue Management:
- Queue Timeout: 15 seconds (soft limit, alert at 10 seconds)
- Max Queue Size: 500 connections
- Queue Fairness: FIFO with request priority weighting
- Backpressure: Reject new requests if queue >80% full (HTTP 503)

Code Example (.NET with EF Core):
using Microsoft.EntityFrameworkCore;

var options = new DbContextOptionsBuilder<CitrixContext>()
    .UseSqlServer(
        "Data Source=citrix-db-primary.example.com;" +
        "Initial Catalog=CitrixDB;" +
        "User ID=citrix_user;" +
        "Password=<password>;" +
        "Persist Security Info=True;" +
        "Min Pool Size=500;" +
        "Max Pool Size=5000;" +
        "Pooling=true;" +
        "Connection Lifetime=3600;" +
        "Connection Idle Timeout=900;" +
        "Enlist=false;" +
        "MultipleActiveResultSets=true;",
        sqlOptions => {
            sqlOptions.CommandTimeout(180); // 3 minutes
            sqlOptions.EnableRetryOnFailure(
                maxRetryCount: 3,
                maxRetialDelay: TimeSpan.FromSeconds(5),
                errorNumbersToAdd: null);
        })
    .LogTo(Console.WriteLine, LogLevel.Information)
    .Options;

using (var context = new CitrixContext(options)) {
    var users = await context.Users.FromSqlRaw("SELECT * FROM dbo.Users")
        .ToListAsync();
}

Monitoring & Metrics:
- Track connection acquisition time (p50, p95, p99)
- Alert if >10% of requests exceed 10-second wait
- Monitor pool exhaustion events (hourly trending)
- Track connection reuse efficiency (target >95% hit rate)
- Pool wait queue length (alert if >100 sustained)
- Failed validation count (alert if >1% of connections)
```

---

### 2.2 Min/Max Connection Settings & Timeout Configuration

#### Connection Acquisition Timeout Strategies

```
DEV Environment:
- Queue Wait Timeout: 5 seconds
- Connection Timeout: 10 seconds
- SQL Command Timeout: 30 seconds
- Total Request Timeout: 60 seconds

STG Environment:
- Queue Wait Timeout: 10 seconds
- Connection Timeout: 15 seconds
- SQL Command Timeout: 120 seconds
- Total Request Timeout: 180 seconds

PROD Environment - Aggressive SLA:
- Queue Wait Timeout: 15 seconds (p99 target)
- Connection Timeout: 20 seconds
- SQL Command Timeout: 180 seconds (3 minutes)
- Total Request Timeout: 300 seconds (5 minutes)
- Deadlock Detection Timeout: 5 seconds (auto-retry if deadlock)
- Long-Running Query Timeout: 600 seconds (10 minutes, alert at 5 minutes)

Timeout Escalation Logic:
1. Connection timeout expired → move to replica pool
2. Command timeout expired → cancel query, retry once
3. Total timeout expired → return error to client, log for analysis
4. Deadlock detected → retry with exponential backoff (1s, 2s, 4s, 8s)
```

---

## 3. TLS/Certificate Management Examples

### 3.1 Certificate Lifecycle with Specific Dates/Timelines

#### DEV Tier Certificate Management
```
Certificate Type: Self-Signed or Internal CA
Validity Period: 365 days
Renewal Window: 60 days before expiration
Renewal Process: Manual

Lifecycle Timeline:
- Day 1: Certificate issued
  Issuer: Internal DEV-CA
  Subject: citrix-vdi-dev.example.com
  Validity: 365 days
  
- Day 305: Renewal reminder sent
  Action: Request new certificate from Internal CA
  
- Day 330: Renewal deadline reminder
  Action: Deploy new certificate to test environment
  
- Day 350: Old certificate expiration (critical alert)
  Action: Force certificate update or service restart
  
- Day 365: Certificate expires
  Service Impact: HTTPS connections fail (browser warnings)
  Recovery: Deploy previously renewed certificate

Renewal Procedure:
1. Generate CSR (Certificate Signing Request)
2. Submit to Internal CA
3. Receive new certificate within 1-2 days
4. Test in DEV environment
5. Update configuration
6. Restart services

Configuration (F5):
System > Event Processing > Event Servers
- Send renewal reminders to: devops@example.com
- Reminder frequency: Every 7 days (starting at Day 60)
```

#### STG Tier Certificate Management
```
Certificate Type: Publicly Signed (1-year or 2-year)
Issuer: DigiCert / GlobalSign (industry standard)
Validity Period: 365 days
Renewal Window: 90 days before expiration
Renewal Process: Automated with approval workflow

Certificate Details:
- Subject: citrix-vdi.example.com
- Alternative Names (SANs):
  - citrix-vdi-prod.example.com (for staging testing)
  - admin.citrix-vdi.example.com
  - api.citrix-vdi.example.com
- Key Size: RSA 2048-bit (minimum)
- Signature Algorithm: SHA-256
- Validity: 365 days

Lifecycle Timeline:
- Day 1: Certificate issued
  Issued: 2026-01-01 00:00 UTC
  Expires: 2027-01-01 00:00 UTC
  
- Day 275: Renewal automation starts
  Action: Automated CSR generation and CA submission
  Status: Pending CA approval
  
- Day 290: CA approval & new certificate delivered
  Action: Automated validation test against staging
  
- Day 305: Pre-deployment notification
  Action: Security team review + approval required
  
- Day 315: Pre-deployment window opens
  Action: Schedule deployment to staging (low-risk)
  
- Day 325: Deploy to staging
  Action: Update virtual server + verify HTTPS functionality
  
- Day 335: Deploy to production (10 days before expiration)
  Action: Scheduled maintenance window, deploy to prod
  
- Day 345: Old certificate decommission schedule
  Action: Mark old certificate for removal after 20-day grace
  
- Day 365: Old certificate expires
  Service Impact: None (new certificate active 30 days prior)

Renewal Procedure:
1. Automated: Generate CSR with extended SAN list
2. Automated: Submit to CA via ACME API
3. Manual: Security team approves new cert details
4. Automated: Deploy to staging environment
5. Manual: Run automated TLS validation tests
6. Manual: Security review + approval for production
7. Automated: Deploy to production (blue-green deployment)
8. Manual: Verify metrics + rollback capability

Configuration (F5 / ACME Automation):
ltm certificate acme Citrix-STG-ACME {
    provider DigiCert
    renewal-window-days 90
    auto-renewal enabled
    notify-before-days 60
    deployment-automation enabled
    deployment-target staging
    post-deployment-validation enabled
}
```

#### PROD Tier Certificate Management
```
Certificate Type: Extended Validation (EV) or Publicly Signed (1-2 year)
Issuer: DigiCert / GlobalSign / Sectigo (certified vendors)
Validity Period: 365 days (annual renewal for agility)
Renewal Window: 120 days before expiration
Renewal Process: Fully automated with approval gates + rollback

Certificate Details:
- Subject: citrix-vdi.example.com
- Alternative Names (SANs):
  - citrix-vdi-amer.example.com
  - citrix-vdi-emea.example.com
  - citrix-vdi-apac.example.com
  - admin.citrix-vdi.example.com
  - api.citrix-vdi.example.com
  - sync.citrix-vdi.example.com
- Key Size: RSA 2048-bit (or ECDP P-256)
- Signature Algorithm: SHA-256 (minimum)
- Validity: 365 days
- Must-Staple: Enabled (OCSP stapling required)
- Certificate Pinning: Primary + backup key pins configured

Lifecycle Timeline (Detailed):
- Day 1: Certificate issued
  Issued: 2026-01-01 00:00 UTC
  Expires: 2027-01-01 00:00 UTC
  Fingerprint: SHA-256 hash stored in HPKP headers
  
- Day 30: Post-issuance validation
  Action: Run automated cert chain validation + OCSP check
  Metric: Verify 0 clients reporting cert errors
  
- Day 90: Pre-renewal phase begins
  Action: Trigger renewal automation
  Trigger: Send renewal notices to certmanager@example.com
  Checklist: Verify SAN list accuracy + DNS readiness
  
- Day 100: CSR generation (auto)
  Action: Generate new CSR with identical SAN list
  Action: Submit to CA via ACME API
  Status: Pending CA domain validation
  
- Day 102: Domain validation (CA)
  Action: CA sends validation challenges (DNS-01, HTTP-01)
  Status: Automated responders handle validation
  
- Day 105: New certificate delivered
  Action: CA delivers signed certificate + chain
  Action: Automated retrieval + staging validation
  
- Day 110: Automated staging test
  Action: Deploy new cert to staging Load Balancer
  Action: Run full TLS test suite (ciphers, protocols, OSCP)
  Action: Verify zero alerts on staging
  
- Day 115: Security review + approval gate
  Action: Manual review by security team
  Approval Required: Yes (chain review + SAN verification)
  Review SLA: 24 hours
  
- Day 120: Pre-prod deployment window opens
  Action: Kubernetes blue-green prep (create new cert secret)
  Action: Prepare rollback manifest (old cert + key)
  
- Day 245: Production deployment planning
  Action: Identify optimal deployment window
  Constraint: Avoid peak usage hours (09:00-17:00 EST)
  Duration: 15-minute deployment window
  Maintenance window: 2026-12-15 20:00 UTC
  
- Day 245 (Deployment Day - 20:00 UTC):
  Action: Pre-deployment checklist
    - Load balancer backup created
    - Rollback manifest verified accessible
    - OCSP responder status checked
    - Monitoring alerts configured
  
  Action: Deploy new certificate (blue-green)
    1. Load new cert + key to standby F5 (blue)
    2. Verify certificate + key load successfully
    3. Run TLS test suite (verify all ciphers work)
    4. Warm up connections (simulate traffic)
    5. Failover from green to blue (5-second window)
    6. Verify metrics + latency (target: <100ms p99)
    7. Monitor for client errors (target: <0.01%)
  
  Action: Post-deployment validation (5 minutes)
    - Verify certificate in browser (all SANs resolve)
    - OCSP stapling working (OCSP response valid)
    - Certificate pinning validation passing
    - No SSL/TLS errors in logs
    - All endpoints responding with new cert
  
  Action: Monitor (30 minutes post-deployment)
    - Alert on any client cert verification failures
    - Monitor TLS handshake times (p99 target: <50ms)
    - Track session resumption rate (target: >80%)
    - Verify no increase in connection timeouts
  
  Result: Successful deployment at 20:15 UTC
  New certificate active for 365 days (until 2027-01-01)
  Old certificate kept for 30-day grace period
  
- Day 265: Old certificate grace period begins
  Action: Continue serving old cert on legacy endpoints
  Purpose: Support older clients still using old cert pins
  
- Day 275: Old certificate decommissioned
  Action: Remove old certificate from active load balancers
  Action: Archive to secure storage (90-day minimum retention)
  
- Day 365: Old certificate expires (no impact)
  Service Status: Fully operational with new cert
  Next renewal: Automated process begins again

OCSP Stapling Configuration:
ltm virtual citrix-vdi-443 {
    name citrix-vdi-443
    destination 10.50.1.10:443
    
    ssl-profile-server f5_secure_server
    ssl-profile-client f5_secure_client {
        # OCSP stapling
        ocsp-stapling {
            enabled yes
            certificate citrix-vdi-prod-cert
            issuer-cert citrix-ca-issuer-cert
            responder-url http://ocsp.digicert.com
            cache-ttl 3600
            timeout 5
        }
    }
}

Certificate Pinning Configuration (HTTP Headers):
when HTTP_RESPONSE {
    HTTP::header insert "Public-Key-Pins" \
        "pin-sha256=\"<Primary-Key-Hash>\"; " \
        "pin-sha256=\"<Backup-Key-Hash>\"; " \
        "max-age=2592000; " \
        "includeSubDomains"
}

Monitoring & Alerting:
- Alert if certificate expiry <30 days
- Alert if OCSP responder returning stale responses
- Alert if >0.1% of clients unable to verify cert chain
- Alert if TLS handshake latency increases >20%
- Automated metrics: Track cert validation times by region
- Dashboard: Show certificate validity timeline + renewal status
- Webhook: Notify security team on successful deployment

Rollback Procedure (if needed):
1. Trigger failover to old cert (pre-prepared manifest)
2. Revert F5 configuration to previous version
3. Wait 5 minutes (allow DNS cache expiration)
4. Verify metrics normalizing
5. Post-incident review (security team)
6. Root cause analysis on what went wrong
7. Implement preventive measures before next renewal

Disaster Recovery - Lost Private Key:
1. Immediate: Revoke current certificate from CA
2. Immediate: Activate backup certificate (pre-generated)
3. Within 24 hours: Request emergency certificate replacement from CA
4. Update all documentation + runbooks
5. Notify clients of cert change
6. Post-mortem: Review key management procedures
```

---

### 3.2 Certificate Renewal Automation

```
Automation Platform: HashiCorp Vault + Consul + Certbot

DEV Environment:
- Renewal frequency: Manual (every 60 days)
- Automation: Disabled
- Trigger: Email reminder

STG Environment:
- Renewal frequency: Automated (every 90 days)
- Automation: Enabled with approval gate
- Workflow:
  1. Certbot generates CSR
  2. ACME CA validates domain
  3. New cert retrieved
  4. Automated validation in staging
  5. Manual approval required (security team)
  6. Deploy to staging F5

PROD Environment:
- Renewal frequency: Fully automated (every 120 days)
- Automation: Enabled with multi-step gates
- Workflow:
  1. 120 days pre-expiry: Trigger renewal automation
  2. Generate new CSR with updated SAN list
  3. Submit to ACME CA for validation
  4. Automatic domain validation (DNS-01 challenge)
  5. Retrieve & validate new certificate
  6. Deploy to staging environment
  7. Run full TLS test suite
  8. Automatic approval (if all tests pass)
  9. Schedule production deployment
  10. Blue-green deployment to production
  11. Verify + monitor (30 minutes)
  12. Archive old certificate

Automation Script (Bash - Certbot + Vault):
#!/bin/bash

set -euo pipefail

DOMAIN="citrix-vdi.example.com"
CERT_PATH="/etc/citrix/certs/citrix-vdi.crt"
KEY_PATH="/etc/citrix/certs/citrix-vdi.key"
VAULT_ADDR="https://vault.example.com"
VAULT_NAMESPACE="citrix-prod"

# Authenticate to Vault
export VAULT_TOKEN=$(vault write -field=token auth/jwt/login \
    role=certbot-automation \
    jwt=$JWT_TOKEN)

# Check if renewal is needed
DAYS_UNTIL_EXPIRY=$(openssl x509 -in $CERT_PATH -noout -checkend 0 | grep -o '[0-9]\+' || echo 0)

if [ "$DAYS_UNTIL_EXPIRY" -lt 120 ]; then
    echo "Certificate renewal needed. Days until expiry: $DAYS_UNTIL_EXPIRY"
    
    # Generate new certificate
    certbot certonly \
        --non-interactive \
        --agree-tos \
        --dns-route53 \
        --cert-name $DOMAIN \
        --renew-with-new-key \
        -d $DOMAIN \
        -d admin.citrix-vdi.example.com \
        -d api.citrix-vdi.example.com
    
    # Store in Vault
    vault kv put $VAULT_NAMESPACE/citrix-tls \
        certificate=@/etc/letsencrypt/live/$DOMAIN/fullchain.pem \
        private_key=@/etc/letsencrypt/live/$DOMAIN/privkey.pem \
        issued_date=$(date -Iseconds) \
        expiry_date=$(openssl x509 -in /etc/letsencrypt/live/$DOMAIN/fullchain.pem -noout -enddate | cut -d= -f2)
    
    # Trigger deployment pipeline
    curl -X POST https://deploy.example.com/api/deploy-cert \
        -H "Authorization: Bearer $DEPLOY_TOKEN" \
        -d "{\"environment\": \"prod\", \"certificate\": \"citrix-tls\"}"
    
    # Notify security team
    mail -s "Certificate Renewal: $DOMAIN" \
         -c security@example.com \
         devops@example.com << EOF
Certificate renewal successful for $DOMAIN
New certificate stored in Vault: $VAULT_NAMESPACE/citrix-tls
Deployment triggered automatically.

Old certificate will be replaced after validation testing.
EOF
else
    echo "Certificate renewal not needed. Days until expiry: $DAYS_UNTIL_EXPIRY"
fi
```

---

### 3.3 CRL/OCSP Configuration

```
CRL (Certificate Revocation List) Configuration - PROD:

CRL Settings:
- CRL Refresh Interval: Every 24 hours
- CRL Download Timeout: 10 seconds
- Failed CRL Check Action: Reject connection (fail-secure)
- CRL cache TTL: 86400 seconds (24 hours)
- Alert on CRL update failure: Yes

Configuration (F5):
ltm profile client-ssl f5_secure_client {
    defaults-from clientssl
    
    # CRL configuration
    crl-file "DigiCert-CRL"
    crl-chain-depth 2
    crl-retrieval-auto enabled
    
    # Update schedule
    crl-update-interval 24
    crl-update-timeout 10
}

OCSP (Online Certificate Status Protocol) Configuration - PROD:

OCSP Settings:
- Responder URL: http://ocsp.digicert.com
- OCSP Nonce: Enabled (security best practice)
- OCSP timeout: 5 seconds
- OCSP response cache TTL: 3600 seconds (1 hour)
- OCSP stapling: Enabled (pre-fetch OCSP response from server)
- Fallback on OCSP failure: Use CRL (if stapling fails)

OCSP Stapling Configuration (F5):
ltm virtual citrix-vdi-443 {
    name citrix-vdi-443
    
    # OCSP stapling
    ocsp-stapling {
        enabled yes
        certificate citrix-vdi-prod-cert
        issuer-certificate digicert-issuer-cert
        responder-url http://ocsp.digicert.com
        cache-ttl 3600
        timeout 5
        response-verification enabled
    }
}

OCSP Response Validation:
- Verify responder ID matches certificate
- Verify signature validity (CA must sign OCSP response)
- Verify response is current (not-before < now < not-after)
- Verify nonce matches (if nonce used)
- Verify response status (Good, Revoked, Unknown)

iRule for OCSP Validation (F5):
when OCSP_CHECK {
    # Custom OCSP response handling
    if {[OCSP::status] == "revoked"} {
        log "Certificate revoked. Client: [IP::client_addr]"
        reject
    } elseif {[OCSP::status] == "unknown"} {
        log "OCSP status unknown. Proceeding with CRL check."
    }
}

Monitoring:
- Track OCSP response times (p99 target: <2 seconds)
- Alert if OCSP responder unavailable >5 minutes
- Monitor CRL update success rate (target: 100%)
- Track revoked certificate detections (investigate if >0)
- Monitor client cert verification failures (track trends)
```

---

## 4. Caching Strategy Examples

### 4.1 Cache TTL Recommendations by Data Type

#### DEV Tier Caching Strategy
```
Data Type: Static Assets (CSS, JS, Images)
TTL: 1 hour (3600 seconds)
Cache-Control: public, max-age=3600
Validation: ETag, Last-Modified
Scenario: Local development; assets change frequently

Data Type: Citrix Session Info
TTL: 15 minutes (900 seconds)
Cache-Control: private, max-age=900
Validation: Session token + timestamp
Scenario: User profile data, session preferences

Data Type: Configuration Data
TTL: 30 minutes (1800 seconds)
Cache-Control: private, max-age=1800
Validation: Configuration version hash
Scenario: App settings, feature flags

Data Type: User Lists / Directories
TTL: 1 hour (3600 seconds)
Cache-Control: private, max-age=3600
Validation: Directory update timestamp
Scenario: Organizational units, groups

Cache Strategy:
- Global cache size: 100 MB
- Cache eviction: LRU (Least Recently Used)
- Compression: Disabled (for speed)
- Monitoring: Track hit rate (target: >50%)
```

#### STG Tier Caching Strategy
```
Multi-Tier Cache Architecture:

Tier 1 - Browser Cache (Client-Side):
  Data Type: Static assets, images, stylesheets
  TTL: 24 hours (86400 seconds)
  Cache-Control: public, max-age=86400, immutable
  Purpose: Reduce network traffic

Tier 2 - CDN Cache (Edge Caching):
  Data Type: Static assets, common APIs
  TTL: 1 hour (3600 seconds)
  Cache-Control: public, max-age=3600, s-maxage=3600
  Purpose: Geographic distribution, reduce origin load

Tier 3 - Application Cache (In-Memory):
  Data Type: Session data, user preferences, frequently accessed config
  TTL: 10-30 minutes
  Cache-Control: private, max-age=600-1800
  Purpose: Reduce database queries

Tier 4 - Database Query Cache:
  Data Type: Common SQL query results
  TTL: 5-15 minutes
  Purpose: Reduce query execution time

Specific Configurations:

Data Type: Static Assets (CSS, JS, Images)
TTL: 86400 seconds (1 day)
Cache-Control: public, max-age=86400, immutable
ETag: Strong (file hash-based)
Invalidation: Content-hash in URL (/assets/app-abc123.js)
Scenario: Fingerprinted assets; never change URL = never invalidate

Data Type: API Responses
TTL: 300 seconds (5 minutes)
Cache-Control: private, max-age=300
Validation: ETag + conditional requests (304 Not Modified)
Scenario: User data, session info (semi-dynamic)

Data Type: Session Tokens
TTL: 1800 seconds (30 minutes)
Cache-Control: private, no-cache (validate on each use)
Validation: Signed timestamp + cryptographic verification
Scenario: JWT tokens; validate signature on each request

Data Type: Directory Services (LDAP/AD)
TTL: 3600 seconds (1 hour)
Cache-Control: private, max-age=3600
Validation: Directory update counter
Scenario: User groups, organizational units (rarely change)

Cache Invalidation Triggers:
- User logout: Clear user-specific cache
- Configuration change: Clear config cache (all tiers)
- Directory update: Clear LDAP/AD cache
- TTL expiration: Automatic eviction
- Manual purge: Admin command to clear cache

Configuration (F5 iRule):
when HTTP_REQUEST {
    if {[HTTP::path] contains "/api/session"} {
        HTTP::header insert "Cache-Control" "private, max-age=600"
    } elseif {[HTTP::path] contains "/static"} {
        HTTP::header insert "Cache-Control" "public, max-age=86400"
    }
}

Cache Monitoring:
- Cache hit rate (target: >70% for static, >40% for dynamic)
- Cache eviction count (track trends)
- Memory usage (target: <80% utilization)
- Stale cache serving incidents (alert if >0%)
```

#### PROD Tier Caching Strategy (Multi-Tier with Distributed Caching)
```
Enterprise Caching Architecture:

Tier 1 - Browser Cache (Client-Side):
  Technology: HTTP cache headers
  TTL: 7-30 days (data-dependent)
  Cache-Control: public, max-age=604800, immutable
  Fingerprinting: Content-hash in URL path
  Scenario: CSS, JS, images (never change)

Tier 2 - CDN Cache (Global Edge):
  Technology: CloudFlare / Akamai / AWS CloudFront
  TTL: 1-24 hours
  Cache-Control: public, s-maxage=3600
  Distribution: Geographic (US/EU/APAC)
  Scenario: Static assets, common API responses
  SLA: <100ms response time (p99)

Tier 3 - Load Balancer Cache (Local):
  Technology: F5 HTTP caching module
  Capacity: 10 GB (SSD-backed)
  TTL: 5-30 minutes
  Cache-Control: private, max-age=300-1800
  Scenario: Session data, authentication tokens
  Hit rate target: >80%

Tier 4 - Application Cache (Distributed In-Memory):
  Technology: Redis / Memcached (distributed cluster)
  Capacity: 100+ GB (across cluster)
  TTL: 10-60 minutes
  Cache-Control: private, no-public
  Replication: Multi-master for HA
  Scenario: User sessions, frequently accessed data
  Hit rate target: >90%

Tier 5 - Database Query Cache:
  Technology: SQL Server Query Store / Custom caching layer
  Capacity: Per-query basis
  TTL: 15-60 minutes
  Scenario: Expensive queries (reports, analytics)
  Invalidation: On data mutation

Detailed TTL Configuration by Data Type:

Data Type: Citrix Session State
TTL: 1800 seconds (30 minutes)
Cache-Control: private, max-age=1800, must-revalidate
Revalidation: Every 300 seconds (check if still valid)
Invalidation triggers: User logout, session timeout, permission change
Example: User session preferences, active application list
Hit rate target: >95%

Data Type: User Authentication Token (JWT)
TTL: 3600 seconds (1 hour)
Cache-Control: private, no-cache (always revalidate)
Revalidation: Cryptographic signature check on each request
Storage: Encrypted in-memory cache
Invalidation triggers: User logout, password change, permission revocation
Example: Signed JWT token + expiration
Hit rate target: >99%

Data Type: Directory Data (LDAP/AD)
TTL: 7200 seconds (2 hours)
Cache-Control: private, max-age=7200
Revalidation: Timestamp-based (check if newer available)
Invalidation triggers: Directory push notification, manual admin purge
Example: User groups, organizational units, manager relationships
Hit rate target: >85%

Data Type: Configuration & Feature Flags
TTL: 300 seconds (5 minutes)
Cache-Control: private, max-age=300
Revalidation: Config version hash comparison
Invalidation triggers: Config change event (immediate purge)
Example: App settings, feature toggles, rate limits
Hit rate target: >90%

Data Type: Static Assets (CSS, JS, Images)
TTL: 31536000 seconds (1 year)
Cache-Control: public, max-age=31536000, immutable
Content-Addressing: Fingerprinted URLs (assets/app-v2.5.1-abc123def.js)
Invalidation: Deploy new version with new URL
Example: Application bundles, logos, vendor libraries
Hit rate target: >99%

Data Type: API Responses (Read-Only)
TTL: 60 seconds (default)
Cache-Control: public, max-age=60, s-maxage=60
Conditional Requests: ETag + 304 Not Modified
Scenario: Varies by endpoint
Example: User list, session info, server status
Hit rate target: >70%

Data Type: Search Results
TTL: 300 seconds (5 minutes)
Cache-Control: private, max-age=300
Invalidation: Query-specific (clear only matching queries)
Example: Directory search, file search, user search
Hit rate target: >60%

Configuration (F5 HTTP Caching):
ltm profile http-cache Citrix-HTTP-Cache {
    defaults-from http-cache
    
    # Cache size
    cache-size 10gb
    cache-replace-only-on-errors enabled
    
    # TTL defaults
    max-age 3600
    
    # Specific paths
    cache-uri-policies {
        static-assets {
            uri-pattern "/assets/*"
            max-age 31536000
            match-headers "Cache-Control: immutable"
        }
        api-responses {
            uri-pattern "/api/*"
            max-age 60
        }
        sessions {
            uri-pattern "/session/*"
            max-age 1800
        }
    }
    
    # Compression
    compression-enabled yes
    compression-uri-policies {
        compress-json {
            media-type "application/json"
            priority 1
        }
        compress-html {
            media-type "text/html"
            priority 2
        }
    }
}

Distributed Cache Configuration (Redis Cluster):
Redis Cluster Setup: 6 nodes (3 primary, 3 replica)
- Node 1 (Primary): 10.50.2.1:6379
- Node 2 (Primary): 10.50.2.2:6379
- Node 3 (Primary): 10.50.2.3:6379
- Node 4 (Replica of 1): 10.50.2.4:6379
- Node 5 (Replica of 2): 10.50.2.5:6379
- Node 6 (Replica of 3): 10.50.2.6:6379

Memory allocation: 16 GB per node
Replication factor: 2 (each key stored on 2 nodes)
Eviction policy: allkeys-lru (evict least recently used)
Persistence: RDB snapshot + AOF (append-only file)

Cache Key Naming Convention:
- Format: {namespace}:{resource}:{id}:{version}
- Examples:
  - session:citrix:user123:1.0
  - config:app:settings:v2
  - directory:ldap:users:timestamp
  - api:response:endpoint:hash

Code Example (Python - Multi-tier Caching):
import redis
import hashlib
import json
from datetime import datetime, timedelta

class MultiTierCache:
    def __init__(self):
        self.redis_cluster = redis.RedisCluster(
            startup_nodes=[
                {"host": "10.50.2.1", "port": 6379},
                {"host": "10.50.2.2", "port": 6379},
            ],
            skip_full_coverage_check=True,
            decode_responses=True
        )
        self.local_cache = {}  # In-process cache (Tier 4)
    
    def get_with_fallback(self, key, fetch_func, ttl=300):
        """
        Multi-tier cache retrieval:
        1. Local memory cache
        2. Redis cluster cache
        3. Fallback to fetch_func
        """
        # Tier 4: Check local in-process cache
        if key in self.local_cache:
            value, expiry = self.local_cache[key]
            if datetime.now() < expiry:
                return value  # Cache hit
            else:
                del self.local_cache[key]
        
        # Tier 3: Check Redis distributed cache
        cached_value = self.redis_cluster.get(key)
        if cached_value:
            # Update local cache
            self.local_cache[key] = (json.loads(cached_value), 
                                     datetime.now() + timedelta(seconds=60))
            return json.loads(cached_value)
        
        # Cache miss: fetch from origin
        value = fetch_func()
        
        # Store in both caches
        self.redis_cluster.setex(
            key,
            ttl,
            json.dumps(value)
        )
        self.local_cache[key] = (value, datetime.now() + timedelta(seconds=60))
        
        return value
    
    def invalidate(self, pattern):
        """Clear cache entries matching pattern"""
        for key in self.redis_cluster.scan_iter(pattern):
            self.redis_cluster.delete(key)
        
        # Also clear local cache
        for key in list(self.local_cache.keys()):
            if key.startswith(pattern.replace('*', '')):
                del self.local_cache[key]

# Usage example
cache = MultiTierCache()

def fetch_user_session(user_id):
    # Expensive database query
    return query_database(f"SELECT * FROM sessions WHERE user_id = {user_id}")

session_data = cache.get_with_fallback(
    f"session:citrix:{user_id}:1.0",
    lambda: fetch_user_session(user_id),
    ttl=1800  # 30 minutes
)

# Invalidate on logout
cache.invalidate(f"session:citrix:{user_id}:*")

Monitoring & Metrics (PROD):
- Cache hit ratio by tier (target: >85% overall)
- Cache eviction rate (alert if >100 evictions/second)
- Average time-to-retrieve by tier (p99 target: <10ms)
- Stale cache serving incidents (alert if >0%)
- Cache misses due to expired entries (trend analysis)
- Memory utilization across cluster (alert if >80%)
- Redis replication lag (target: <100ms)
- Cache invalidation latency (p99 target: <1 second)

Performance Impact Examples:
- Without caching: API response time 500ms (database query time)
- With Tier 3 cache (F5 HTTP): Average 50ms (90% improvement)
- With Tier 4 cache (Redis): Average 5ms (99% improvement)
- Cache hit rate 85%: Effective response time ~25ms
```

---

## Appendix: Configuration Validation Checklist

### Pre-Deployment Validation

**All Tiers:**
- [ ] Configuration reviewed by team lead
- [ ] Security team approved TLS certificates
- [ ] Health check logic tested in lower environment
- [ ] Session affinity verified with test users
- [ ] Rate limiting thresholds match SLA
- [ ] Database connection pool size validated
- [ ] Cache invalidation triggers tested
- [ ] Rollback procedure documented and tested

**Production Only:**
- [ ] Disaster recovery tested (manual failover)
- [ ] Certificate pinning validated
- [ ] OCSP stapling verified working
- [ ] Load balancer HA pair synchronized
- [ ] Database replica synchronization verified
- [ ] Monitoring alerts configured and tested
- [ ] On-call team briefed on configuration changes
- [ ] Change window scheduled outside peak hours

---

## Support & Reference

For questions or issues:
- **Configuration Issues:** contact infrastructure-team@example.com
- **Security Concerns:** security@example.com
- **Performance Tuning:** performance-team@example.com
- **Certificate Management:** certmanager@example.com

---

**Document Version:** 1.0  
**Last Updated:** 2026-12-18  
**Classification:** CONFIDENTIAL - Rolls-Royce Proprietary
