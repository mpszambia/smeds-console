package com.ads.agropay.console.tags.security;

import com.ads.agropay.console.tags.BaseTagSupport;

import jakarta.servlet.http.HttpSession;

/**
 * This class is a custom action for invalidating a session,
 * causing all session scope variables to be removed and the
 * session to be terminated (marked as invalid).
 */
public class InvalidateSessionTag extends BaseTagSupport {
    /**
     * Invalidates the session.
     */
    public int doEndTag() {
        HttpSession session = pageContext.getSession();
        session.invalidate();
        return EVAL_PAGE;
    }
}
