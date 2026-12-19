package com.ads.agropay.console.api;

import com.ads.agropay.persistence.security.views.User;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.springframework.web.servlet.HandlerInterceptor;


/**
 * Runs before every /api call.
 * <ul>
 *   <li>No signed-in console session: 401 (the React pages send the user to the sign-in page).</li>
 *   <li>A call that changes data must carry the header X-Requested-With: smeds-console. Browsers do not let
 *       other sites send that header to this server, so a page elsewhere cannot make changes in a user's name.</li>
 *   <li>API answers are never cached.</li>
 * </ul>
 */
public class ApiSecurityInterceptor implements HandlerInterceptor {

    static final String REQUESTED_WITH = "smeds-console";

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession(false);
        Object user = session == null ? null : session.getAttribute(User.SessionAttributeName);
        if (!(user instanceof User)) {
            ApiErrors.write(response, 401, "Not signed in");
            return false;
        }

        String method = request.getMethod();
        boolean changesData = !("GET".equals(method) || "HEAD".equals(method) || "OPTIONS".equals(method));
        if (changesData && !REQUESTED_WITH.equals(request.getHeader("X-Requested-With"))) {
            ApiErrors.write(response, 403, "Request refused: missing console header");
            return false;
        }
        return true;
    }

    /** The signed-in user; only call from controllers (the interceptor has already checked there is one). */
    static User currentUser(HttpServletRequest request) {
        return (User) request.getSession(false).getAttribute(User.SessionAttributeName);
    }

}
