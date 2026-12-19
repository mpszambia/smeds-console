package com.ads.agropay.persistence.rest.resources;

/** Thrown when smeds-platform-api answers a console call with an HTTP error. */
public class PersistenceCallException extends RuntimeException {
    private final int status;

    public PersistenceCallException(String call, String request, int status, String body) {
        super(call + " -> " + request + " returned HTTP " + status + ": " + body);
        this.status = status;
    }

    public int getStatus() {
        return status;
    }
}
