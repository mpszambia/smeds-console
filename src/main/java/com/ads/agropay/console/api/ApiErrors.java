package com.ads.agropay.console.api;

import com.ads.agropay.persistence.rest.resources.PersistenceCallException;
import com.ads.agropay.persistence.rest.resources.PersistenceEndpointUnavailableException;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.HttpRequestMethodNotSupportedException;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import org.springframework.web.servlet.NoHandlerFoundException;
import org.springframework.web.servlet.resource.NoResourceFoundException;

import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.Map;

/** One JSON shape for every API error: {"status": 404, "message": "..."}. */
@RestControllerAdvice
public class ApiErrors {

    private static final Logger log = LoggerFactory.getLogger(ApiErrors.class);

    /** Thrown by controllers for an expected failure, such as a record that does not exist. */
    public static class ApiException extends RuntimeException {
        final int status;
        public ApiException(int status, String message) { super(message); this.status = status; }
    }

    @ExceptionHandler(ApiException.class)
    public ResponseEntity<Map<String, Object>> expected(ApiException e) {
        return ResponseEntity.status(e.status).body(body(e.status, e.getMessage()));
    }

    @ExceptionHandler(PersistenceEndpointUnavailableException.class)
    public ResponseEntity<Map<String, Object>> notYetAvailable(PersistenceEndpointUnavailableException e) {
        log.warn("[CONSOLE-API] platform endpoint missing: {}", e.getMessage());
        return ResponseEntity.status(HttpStatus.NOT_IMPLEMENTED).body(body(501, "This function is not available yet"));
    }

    @ExceptionHandler(PersistenceCallException.class)
    public ResponseEntity<Map<String, Object>> platformFailed(PersistenceCallException e) {
        log.error("[CONSOLE-API] platform call failed: {}", e.getMessage());
        return ResponseEntity.status(HttpStatus.BAD_GATEWAY).body(body(502, "The platform could not complete the request"));
    }

    /** An address the API doesn't have, e.g. a typo or a page built before its endpoint was deployed. */
    @ExceptionHandler({NoHandlerFoundException.class, NoResourceFoundException.class})
    public ResponseEntity<Map<String, Object>> noSuchEndpoint(Exception e) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(body(404, "No such API address"));
    }

    /** A path or query value of the wrong type, e.g. /api/farmers/abc. */
    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public ResponseEntity<Map<String, Object>> badValue(MethodArgumentTypeMismatchException e) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(body(400, "Invalid value for " + e.getName()));
    }

    @ExceptionHandler(HttpRequestMethodNotSupportedException.class)
    public ResponseEntity<Map<String, Object>> wrongMethod(HttpRequestMethodNotSupportedException e) {
        return ResponseEntity.status(HttpStatus.METHOD_NOT_ALLOWED).body(body(405, "Method " + e.getMethod() + " is not allowed here"));
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<Map<String, Object>> unexpected(Exception e) {
        log.error("[CONSOLE-API] unexpected error", e);
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(body(500, "Something went wrong; it has been logged"));
    }

    static Map<String, Object> body(int status, String message) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("status", status);
        m.put("message", message);
        return m;
    }

    static void write(HttpServletResponse response, int status, String message) throws IOException {
        response.setStatus(status);
        response.setContentType("application/json;charset=UTF-8");
        ApiConfig.MAPPER.writeValue(response.getOutputStream(), body(status, message));
    }
}
