# Architecture Analysis: ConsoleApplicationCore & Microservices

## Current Architecture (Legacy J2EE)

### Overview
The current system uses a **Service-Oriented Architecture (SOA)** with a centralized microservice running on WildFly:

```
┌─────────────────────────────────────────────────────────────┐
│                    JSP Console Application                   │
│                  (agropay-console.war)                       │
│  ┌────────────────────────────────────────────────────────┐ │
│  │         ConsoleApplicationCore (Singleton)             │ │
│  │                                                         │ │
│  │  • RestEasy JAX-RS Client Proxies                     │ │
│  │  • 40+ Resource Interfaces                            │ │
│  │  • JNDI Lookup for URL                                │ │
│  └────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                            │
                            │ HTTP/REST (RestEasy Client)
                            ▼
┌─────────────────────────────────────────────────────────────┐
│          AgroPay Persistence Microservice                   │
│               http://127.0.0.1/agropay-persistence          │
│                    (WildFly Server)                         │
│  ┌────────────────────────────────────────────────────────┐ │
│  │  JAX-RS REST Endpoints (40+ Resources)                │ │
│  │  • OrganizationResource                               │ │
│  │  • UserResource                                       │ │
│  │  • BeneficiaryResource                                │ │
│  │  • SchemeResource                                     │ │
│  │  • ... (37 more resources)                            │ │
│  └────────────────────────────────────────────────────────┘ │
│                          │                                   │
│                          ▼                                   │
│              ┌───────────────────────┐                      │
│              │   PostgreSQL Database │                      │
│              └───────────────────────┘                      │
└─────────────────────────────────────────────────────────────┘
```

### Key Components

**1. ConsoleApplicationCore:**
- **Pattern:** Singleton Service Locator
- **Technology:** RestEasy JAX-RS Client
- **URL Resolution:** JNDI Lookup (`java:global/ads-urls/agro-pay-persistence-url`)
- **Base URL:** `http://127.0.0.1/agropay-persistence`
- **Resources:** 40+ client proxies created via `AgropayPersistenceClientFactory`

**2. Resource Interfaces (Examples):**
```java
- OrganizationResource
- UserResource
- BeneficiaryResource
- SchemeResource
- InputsResource
- CommoditiesResource
- PaymentVoucherResource
- ContractResource
- LocationResource
- ... (30+ more)
```

**3. Usage Pattern (JSP):**
```java
// In JSP files
OrganizationResource orgResource = ConsoleApplicationCore.getInstance()
    .getOrganizationResource();

RestResponse<Organization> response = orgResource.getOrganizationById(id);
if (response.isSuccess()) {
    Organization org = response.getPayload();
    // Use organization data
}
```

---

## Problems with Current Architecture

### For React Frontend:

1. **No Direct Access:** React cannot use Java singleton pattern
2. **RestEasy Dependency:** Client proxies are Java-specific
3. **JNDI Lookup:** Not available in browser/Node.js environment
4. **Tight Coupling:** Frontend would need to know microservice URL
5. **CORS Issues:** Direct browser → WildFly microservice calls
6. **No API Gateway:** No centralized entry point for frontend

### General Issues:

1. **Single Point of Failure:** All requests go through one microservice
2. **Monolithic Persistence:** One large service handles everything
3. **No Load Balancing:** Direct URL hardcoded
4. **Limited Scalability:** Can't scale individual resources
5. **Security Concerns:** Direct microservice exposure

---

## Recommended Solution: BFF (Backend for Frontend) Pattern

### Architecture Diagram

```
┌──────────────────────────────────────────────────────────────────┐
│                    React Frontend (smeds-ui)                      │
│                    http://localhost:3000                          │
│  • Organizations Module                                          │
│  • Authentication Module                                         │
│  • Admin Modules                                                 │
└──────────────────────────────────────────────────────────────────┘
                            │
                            │ HTTP/REST (axios)
                            ▼
┌──────────────────────────────────────────────────────────────────┐
│          Spring Boot BFF (Backend for Frontend)                   │
│               http://localhost:8080/api/*                         │
│           (New: Spring Boot Console Application)                 │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │         Spring REST Controllers                            │  │
│  │  • @RestController("/api/organizations")                  │  │
│  │  • @RestController("/api/users")                          │  │
│  │  • @RestController("/api/schemes")                        │  │
│  │  • ... (React-optimized endpoints)                        │  │
│  └────────────────────────────────────────────────────────────┘  │
│                          │                                        │
│                          ▼                                        │
│  ┌────────────────────────────────────────────────────────────┐  │
│  │          Service Layer (Adapter Pattern)                   │  │
│  │  • RestTemplate/WebClient → Persistence Service           │  │
│  │  • Caching (Redis/Caffeine)                               │  │
│  │  • Response Transformation                                │  │
│  │  • Error Handling                                         │  │
│  └────────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────┘
                            │
                            │ HTTP/REST (RestTemplate)
                            ▼
┌──────────────────────────────────────────────────────────────────┐
│          AgroPay Persistence Microservice (Legacy)                │
│               http://127.0.0.1/agropay-persistence               │
│                    (Keep Running - No Changes)                   │
│  • JAX-RS REST Endpoints                                        │
│  • Database Access Layer                                        │
│  • Business Logic                                               │
└──────────────────────────────────────────────────────────────────┘
                            │
                            ▼
                    ┌──────────────────┐
                    │   PostgreSQL     │
                    └──────────────────┘
```

---

## Implementation Strategy

### Option 1: BFF with REST Proxy (Recommended - Incremental Migration)

**Advantages:**
- ✅ No changes to existing microservice
- ✅ Gradual migration
- ✅ React gets optimized endpoints
- ✅ Add caching, security, transformation layers
- ✅ Keep JSP and React working simultaneously

**Implementation:**

```java
// Spring Boot Service Layer
@Service
public class OrganizationService {

    @Value("${agropay.persistence.url}")
    private String persistenceUrl;

    private final RestTemplate restTemplate;

    public List<Organization> getAllOrganizations(String searchValue) {
        String url = persistenceUrl + "/organizations";
        if (searchValue != null) {
            url += "?searchValue=" + searchValue;
        }

        // Call legacy microservice
        ResponseEntity<RestResponse<DataTransferList<Organization>>> response =
            restTemplate.exchange(
                url,
                HttpMethod.GET,
                null,
                new ParameterizedTypeReference<>() {}
            );

        if (response.getBody().isSuccess()) {
            return response.getBody().getPayload().getValues();
        }
        throw new RuntimeException("Failed to fetch organizations");
    }
}

// Spring Boot Controller (Already created!)
@RestController
@RequestMapping("/api/organizations")
public class OrganizationsController {

    @Autowired
    private OrganizationService organizationService;

    @GetMapping
    public ResponseEntity<?> getAllOrganizations(
            @RequestParam(required = false) String searchValue) {

        List<Organization> orgs = organizationService.getAllOrganizations(searchValue);

        Map<String, Object> result = new HashMap<>();
        result.put("success", true);
        result.put("values", orgs);
        result.put("count", orgs.size());

        return ResponseEntity.ok(result);
    }
}
```

**Configuration:**

```properties
# application.properties
agropay.persistence.url=http://127.0.0.1/agropay-persistence
```

---

### Option 2: Direct Database Access (Long-term - Full Migration)

**Advantages:**
- ✅ Eliminate network overhead
- ✅ Better performance
- ✅ Single deployment
- ✅ Modern Spring Data JPA

**Disadvantages:**
- ❌ Requires refactoring business logic
- ❌ Need to migrate all 40+ resources
- ❌ Breaking change for JSP (unless dual mode)

**Implementation:**

```java
// JPA Repository
@Repository
public interface OrganizationRepository extends JpaRepository<Organization, Long> {

    @Query("SELECT o FROM Organization o WHERE " +
           "o.organizationName LIKE %:search% OR " +
           "o.organizationCode LIKE %:search%")
    List<Organization> searchOrganizations(@Param("search") String searchValue);
}

// Service
@Service
public class OrganizationService {

    @Autowired
    private OrganizationRepository organizationRepository;

    public List<Organization> getAllOrganizations(String searchValue) {
        if (searchValue != null && !searchValue.isEmpty()) {
            return organizationRepository.searchOrganizations(searchValue);
        }
        return organizationRepository.findAll();
    }
}
```

---

### Option 3: Hybrid Approach (Best of Both Worlds)

Use **Option 1** initially, then gradually migrate to **Option 2** resource by resource.

**Transition Strategy:**

```java
@Service
public class OrganizationService {

    @Autowired(required = false)
    private OrganizationRepository repository; // New JPA

    @Autowired
    private RestTemplate restTemplate; // Legacy proxy

    @Value("${agropay.use-direct-db:false}")
    private boolean useDirectDb;

    @Value("${agropay.persistence.url}")
    private String persistenceUrl;

    public List<Organization> getAllOrganizations(String searchValue) {
        if (useDirectDb && repository != null) {
            // NEW: Direct database access
            return fetchFromDatabase(searchValue);
        } else {
            // LEGACY: Call microservice
            return fetchFromMicroservice(searchValue);
        }
    }

    private List<Organization> fetchFromDatabase(String searchValue) {
        if (searchValue != null && !searchValue.isEmpty()) {
            return repository.searchOrganizations(searchValue);
        }
        return repository.findAll();
    }

    private List<Organization> fetchFromMicroservice(String searchValue) {
        String url = persistenceUrl + "/organizations";
        // ... RestTemplate call
    }
}
```

**Configuration:**

```properties
# Start with legacy
agropay.use-direct-db=false
agropay.persistence.url=http://127.0.0.1/agropay-persistence

# Later, switch to direct DB
# agropay.use-direct-db=true
```

---

## Implementation Roadmap

### Phase 1: BFF Setup (Week 1-2)
- [x] Create Spring Boot application
- [x] Set up REST controllers
- [ ] Configure RestTemplate bean
- [ ] Create service layer adapters
- [ ] Test with Organizations endpoint

### Phase 2: Proxy All Resources (Week 3-4)
- [ ] Create service adapters for all 40+ resources
- [ ] Add error handling and logging
- [ ] Implement caching (Caffeine/Redis)
- [ ] Add request/response transformation

### Phase 3: Optimize for React (Week 5-6)
- [ ] Combine multiple microservice calls
- [ ] Add pagination support
- [ ] Implement GraphQL (optional)
- [ ] Add WebSocket support for real-time updates

### Phase 4: Database Migration (Month 2-3)
- [ ] Set up JPA entities
- [ ] Create Spring Data repositories
- [ ] Migrate business logic
- [ ] A/B testing (legacy vs direct DB)
- [ ] Performance benchmarking

### Phase 5: Decommission (Month 4)
- [ ] Fully migrate to direct DB
- [ ] Remove microservice dependency
- [ ] Update JSP to use Spring Boot APIs
- [ ] Shutdown legacy WildFly microservice

---

## Configuration Files Needed

### 1. RestTemplate Configuration

```java
@Configuration
public class RestClientConfig {

    @Value("${agropay.persistence.url}")
    private String persistenceUrl;

    @Bean
    public RestTemplate restTemplate() {
        RestTemplateBuilder builder = new RestTemplateBuilder();
        return builder
            .rootUri(persistenceUrl)
            .setConnectTimeout(Duration.ofSeconds(5))
            .setReadTimeout(Duration.ofSeconds(10))
            .build();
    }
}
```

### 2. application.properties

```properties
# Microservice Configuration
agropay.persistence.url=http://127.0.0.1/agropay-persistence
agropay.persistence.timeout.connect=5000
agropay.persistence.timeout.read=10000

# Migration Strategy
agropay.use-direct-db=false
agropay.enable-caching=true
```

---

## Comparison Matrix

| Feature | Current (ConsoleApplicationCore) | Option 1 (BFF Proxy) | Option 2 (Direct DB) |
|---------|----------------------------------|----------------------|----------------------|
| **React Compatibility** | ❌ No | ✅ Yes | ✅ Yes |
| **Performance** | 🟡 Medium | 🟡 Medium | ✅ Fast |
| **Migration Effort** | - | ✅ Low | ❌ High |
| **Scalability** | ❌ Limited | 🟡 Medium | ✅ High |
| **Caching** | ❌ No | ✅ Easy | ✅ Easy |
| **Maintenance** | ❌ Two systems | 🟡 Two systems | ✅ One system |
| **Risk** | - | ✅ Low | ❌ Medium |

---

## Recommended Approach

**Start with Option 1 (BFF Proxy), gradually migrate to Option 2 (Direct DB)**

### Immediate Actions:

1. ✅ Keep `ConsoleApplicationCore` for JSP compatibility
2. ✅ Create Spring Boot BFF layer (already started)
3. ✅ Implement service adapters using RestTemplate
4. ✅ React uses BFF APIs (`/api/*`)
5. ✅ JSP continues using `ConsoleApplicationCore`

### Future Migration:

1. Create JPA repositories alongside service adapters
2. Use feature flags to toggle between proxy and direct DB
3. Migrate resource by resource based on priority
4. Monitor performance and stability
5. Eventually decommission microservice

This approach minimizes risk while providing immediate value to the React frontend!

---

**Document Version:** 1.0
**Created:** April 8, 2026
**Status:** Recommended Architecture
