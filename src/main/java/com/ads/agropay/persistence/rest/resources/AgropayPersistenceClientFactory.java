package com.ads.agropay.persistence.rest.resources;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import jakarta.ws.rs.FormParam;
import jakarta.ws.rs.HeaderParam;
import jakarta.ws.rs.PathParam;
import jakarta.ws.rs.QueryParam;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.InputStream;
import java.lang.annotation.Annotation;
import java.lang.reflect.InvocationHandler;
import java.lang.reflect.Method;
import java.lang.reflect.Proxy;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Persistence client for the SMEDS console on WildFly 39.
 *
 * Replaces the RESTEasy/XML client from ads-agropay-client.jar. The console keeps calling the same
 * resource interfaces (ContractResource, SchemeResource, ...); each call is routed to the matching
 * smeds-platform-api endpoint over JSON, using persistence-api-map.json (old path -> new path).
 *
 * A call with no endpoint in smeds-platform-api yet fails with PersistenceEndpointUnavailableException
 * and is logged once with the tag [API-GAP], so the screens that need porting work show up in server.log.
 */
public class AgropayPersistenceClientFactory {

    private static final Logger log = LoggerFactory.getLogger(AgropayPersistenceClientFactory.class);
    private static final AgropayPersistenceClientFactory ourInstance = new AgropayPersistenceClientFactory();
    private static final Pattern TEMPLATE_VAR = Pattern.compile("\\{([^}:]+)(?::[^}]*)?}");

    private final ObjectMapper mapper;
    private final HttpClient http;
    private final JsonNode apiMap;
    private final Set<String> reportedGaps = ConcurrentHashMap.newKeySet();

    public static AgropayPersistenceClientFactory getInstance() {
        return ourInstance;
    }

    private AgropayPersistenceClientFactory() {
        mapper = new ObjectMapper()
                .registerModule(new JavaTimeModule())
                .disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS)
                .disable(SerializationFeature.FAIL_ON_EMPTY_BEANS)
                .enable(SerializationFeature.WRITE_ENUMS_USING_TO_STRING)
                .enable(DeserializationFeature.READ_ENUMS_USING_TO_STRING)
                .enable(DeserializationFeature.ACCEPT_SINGLE_VALUE_AS_ARRAY)
                .disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES)
                .setSerializationInclusion(JsonInclude.Include.NON_NULL);
        http = HttpClient.newBuilder()
                .connectTimeout(Duration.ofSeconds(10))
                .followRedirects(HttpClient.Redirect.NORMAL)
                .build();
        try (InputStream in = AgropayPersistenceClientFactory.class.getResourceAsStream("/persistence-api-map.json")) {
            apiMap = mapper.readTree(in);
        } catch (Exception e) {
            throw new IllegalStateException("persistence-api-map.json could not be read", e);
        }
    }

    @SuppressWarnings("unchecked")
    public <T> T create(Class<T> resourceClass, String url) {
        String baseUrl = url.endsWith("/") ? url.substring(0, url.length() - 1) : url;
        InvocationHandler handler = (proxy, method, args) -> invoke(proxy, resourceClass, baseUrl, method, args);
        return (T) Proxy.newProxyInstance(resourceClass.getClassLoader(), new Class<?>[]{resourceClass}, handler);
    }

    private Object invoke(Object proxy, Class<?> resourceClass, String baseUrl, Method method, Object[] args) throws Exception {
        if (method.getDeclaringClass() == Object.class) {
            switch (method.getName()) {
                case "toString": return resourceClass.getSimpleName() + "@" + baseUrl;
                case "hashCode": return System.identityHashCode(this) ^ resourceClass.hashCode();
                case "equals": return args != null && args.length == 1 && proxy == args[0];
                default: return method.invoke(this, args);
            }
        }
        Object[] a = args == null ? new Object[0] : args;
        String callName = resourceClass.getSimpleName() + "." + method.getName();

        // Collect parameters as the old JAX-RS interface declared them
        Map<String, Object> pathValues = new LinkedHashMap<>();
        Map<String, Object> queryValues = new LinkedHashMap<>();
        Map<String, Object> formValues = new LinkedHashMap<>();
        Map<String, Object> headerValues = new LinkedHashMap<>();
        Object body = null;
        Annotation[][] annotations = method.getParameterAnnotations();
        for (int i = 0; i < a.length; i++) {
            boolean bound = false;
            for (Annotation ann : annotations[i]) {
                if (ann instanceof PathParam p) { pathValues.put(p.value(), a[i]); bound = true; }
                else if (ann instanceof QueryParam q) { queryValues.put(q.value(), a[i]); bound = true; }
                else if (ann instanceof FormParam f) { formValues.put(f.value(), a[i]); bound = true; }
                else if (ann instanceof HeaderParam h) { headerValues.put(h.value(), a[i]); bound = true; }
            }
            if (!bound && body == null) body = a[i];
        }

        JsonNode entry = selectEntry(resourceClass.getSimpleName(), method.getName(), pathValues.size(), pathValues.keySet());
        if (entry == null || !entry.hasNonNull("path")) {
            String was = entry == null ? "not in map" : entry.path("oldVerb").asText() + " " + entry.path("oldPath").asText();
            if (reportedGaps.add(callName)) {
                log.warn("[API-GAP] smeds-platform-api has no endpoint yet for {} (was {})", callName, was);
            }
            throw new PersistenceEndpointUnavailableException(callName, was);
        }

        String newPath = entry.get("path").asText();
        String path = fillPath(newPath, entry.path("oldPath").asText(), pathValues);
        // Endpoints that now take query parameters where the old path had segments
        if (entry.has("query")) {
            List<Object> ordered = new ArrayList<>();
            for (String v : templateVars(entry.path("oldPath").asText())) ordered.add(pathValues.get(v));
            int position = templateVars(newPath).size();
            for (JsonNode q : entry.get("query")) {
                String name = q.asText();
                Object value = pathValues.containsKey(name) ? pathValues.get(name)
                        : (position < ordered.size() ? ordered.get(position) : null);
                position++;
                if (value != null && !queryValues.containsKey(name)) queryValues.put(name, value);
            }
        }
        StringBuilder uri = new StringBuilder(baseUrl).append(path);
        if (!queryValues.isEmpty()) {
            char sep = '?';
            for (Map.Entry<String, Object> q : queryValues.entrySet()) {
                if (q.getValue() == null) continue;
                uri.append(sep).append(enc(q.getKey())).append('=').append(enc(String.valueOf(q.getValue())));
                sep = '&';
            }
        }

        String verb = entry.path("verb").asText("GET");
        HttpRequest.Builder request = HttpRequest.newBuilder(URI.create(uri.toString()))
                .timeout(Duration.ofSeconds(60))
                .header("Accept", "application/json");
        headerValues.forEach((k, v) -> { if (v != null) request.header(k, String.valueOf(v)); });

        HttpRequest.BodyPublisher publisher = HttpRequest.BodyPublishers.noBody();
        if (!formValues.isEmpty()) {
            StringBuilder form = new StringBuilder();
            formValues.forEach((k, v) -> {
                if (v == null) return;
                if (form.length() > 0) form.append('&');
                form.append(enc(k)).append('=').append(enc(String.valueOf(v)));
            });
            request.header("Content-Type", "application/x-www-form-urlencoded");
            publisher = HttpRequest.BodyPublishers.ofString(form.toString());
        } else if (body != null) {
            request.header("Content-Type", "application/json");
            publisher = HttpRequest.BodyPublishers.ofByteArray(mapper.writeValueAsBytes(body));
        }
        request.method("ANY".equals(verb) ? entry.path("oldVerb").asText("GET") : verb, publisher);

        HttpResponse<byte[]> response = http.send(request.build(), HttpResponse.BodyHandlers.ofByteArray());
        if (response.statusCode() >= 400) {
            String excerpt = new String(response.body(), StandardCharsets.UTF_8);
            if (excerpt.length() > 500) excerpt = excerpt.substring(0, 500);
            log.error("[API-ERROR] {} -> {} {} returned HTTP {}: {}", callName, verb, uri, response.statusCode(), excerpt);
            throw new PersistenceCallException(callName, verb + " " + uri, response.statusCode(), excerpt);
        }

        Class<?> returnType = method.getReturnType();
        if (returnType == void.class || returnType == Void.class) return null;
        byte[] data = response.body();
        if (returnType == jakarta.ws.rs.core.Response.class) {
            jakarta.ws.rs.core.Response.ResponseBuilder rb = jakarta.ws.rs.core.Response.status(response.statusCode()).entity(data);
            response.headers().map().forEach((k, values) -> {
                if (k != null && !k.startsWith(":") && !"content-length".equalsIgnoreCase(k)) values.forEach(v -> rb.header(k, v));
            });
            return rb.build();
        }
        if (returnType == String.class) return new String(data, StandardCharsets.UTF_8);
        if (data.length == 0) return null;
        return mapper.readValue(data, mapper.getTypeFactory().constructType(method.getGenericReturnType()));
    }

    /** Picks the map entry for an interface method; overloads are told apart by their path parameters. */
    private JsonNode selectEntry(String resource, String method, int pathParamCount, java.util.Set<String> names) {
        JsonNode entries = apiMap.path(resource).path(method);
        if (!entries.isArray() || entries.isEmpty()) return null;
        // Overloads can share a parameter count, so match on the parameter names first
        if (names != null) {
            for (JsonNode e : entries) {
                if (new java.util.HashSet<>(templateVars(e.path("oldPath").asText())).equals(names)) return e;
            }
        }
        for (JsonNode e : entries) {
            if (templateVars(e.path("oldPath").asText()).size() == pathParamCount) return e;
        }
        return entries.get(0);
    }

    /** Fills the new path template: by parameter name where it matches, otherwise in the old order. */
    private String fillPath(String newPath, String oldPath, Map<String, Object> pathValues) {
        List<String> oldVars = templateVars(oldPath);
        List<Object> ordered = new ArrayList<>();
        for (String v : oldVars) ordered.add(pathValues.get(v));
        Matcher m = TEMPLATE_VAR.matcher(newPath);
        StringBuilder out = new StringBuilder();
        int position = 0;
        while (m.find()) {
            String name = m.group(1);
            Object value = pathValues.containsKey(name) ? pathValues.get(name)
                    : (position < ordered.size() ? ordered.get(position) : null);
            position++;
            m.appendReplacement(out, Matcher.quoteReplacement(encSegment(String.valueOf(value))));
        }
        m.appendTail(out);
        return out.toString();
    }

    private static List<String> templateVars(String path) {
        List<String> vars = new ArrayList<>();
        Matcher m = TEMPLATE_VAR.matcher(path);
        while (m.find()) vars.add(m.group(1));
        return vars;
    }

    private static String enc(String s) {
        return URLEncoder.encode(s, StandardCharsets.UTF_8);
    }

    private static String encSegment(String s) {
        return URLEncoder.encode(s, StandardCharsets.UTF_8).replace("+", "%20");
    }
}
