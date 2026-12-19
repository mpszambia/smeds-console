package com.ads.agropay.persistence.rest.resources;

/** Thrown when a console call has no endpoint in smeds-platform-api yet (see [API-GAP] in server.log). */
public class PersistenceEndpointUnavailableException extends RuntimeException {
    public PersistenceEndpointUnavailableException(String call, String oldEndpoint) {
        super("smeds-platform-api has no endpoint yet for " + call + " (was " + oldEndpoint + ")");
    }
}
