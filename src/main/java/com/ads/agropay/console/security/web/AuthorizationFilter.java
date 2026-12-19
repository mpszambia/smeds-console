package com.ads.agropay.console.security.web;


import com.ads.agropay.persistence.security.views.User;
import org.apache.log4j.Logger;
import org.springframework.stereotype.Service;

import jakarta.servlet.*;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;

/**
 * Created by IntelliJ IDEA.
 * User: marcus
 * Date: Feb 24, 2009
 * Time: 3:31:17 PM
 * Purpose:
 * To change this template use File | Settings | File Templates.
 */

@Service
public class AuthorizationFilter implements Filter {

    private String errorPage;
    private FilterConfig config = null;
    private String logoutPage;
    private static final Logger log = Logger.getLogger(AuthorizationFilter.class.getName());


    public void destroy() {
    }

    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain) throws ServletException, IOException {
       log.debug("AuthorizationFilter.doFilter");

        HttpSession session = ((HttpServletRequest) request).getSession();
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
        if (currentUser == null) {//session expired, return to login page
            forwardToLoginPage(request, response);
        } else {
            boolean authorized = currentUser.isValidUser();
            if (authorized) {
                chain.doFilter(request, response);
            } else {
                //not authorised  user, once again go to login page
                forwardToLoginPage(request, response);
            }
        }

    }

    private void forwardToLoginPage(ServletRequest request, ServletResponse response)
            throws IOException, ServletException {
        log.debug("AuthorizationFilter.forwardToLoginPage");
        String forwardURI = getForwardURI((HttpServletRequest) request);
        // Forward to the login page and stop further processing
        ServletContext context = config.getServletContext();
        RequestDispatcher rd = context.getRequestDispatcher(forwardURI);
        if (rd == null) {
            ((HttpServletResponse) response).sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Login page doesn't exist");
        } else {
            rd.forward(request, response);
        }
    }

    /**
     * Returns the context-relative path to the login page, with the
     * parameters used by the login page.
     */
    private String getForwardURI(HttpServletRequest request) {
        StringBuffer uri = new StringBuffer(logoutPage);
        try {
            uri.append("?error=Your+session+has+either+timed+out+or+you+have+entered+this+page+through+a+bookmark.+Please+log+in+first.&origURL=").append(URLEncoder.encode(getContextRelativeURI(request), "UTF-8"));
        } catch (UnsupportedEncodingException e) {
            e.printStackTrace();  //To change body of catch statement use Options | File Templates.
        }
        return uri.toString();
    }

    /**
     * Returns a context-relative path for the request, including
     * the query string, if any.
     */
    private String getContextRelativeURI(HttpServletRequest request) {
        int ctxPathLength = request.getContextPath().length();
        String requestURI = request.getRequestURI();
        StringBuffer uri = new StringBuffer(requestURI.substring(ctxPathLength));
        String query = request.getQueryString();
        if (query != null) {
            uri.append("?").append(query);
        }
        return uri.toString();
    }

    public void init(FilterConfig config) throws ServletException {
        if (config != null) {
            this.config = config;
            this.errorPage = config.getInitParameter("error_page");
            this.logoutPage = config.getInitParameter("logoutPage");
            if (logoutPage == null) {
                throw new ServletException("login Page init parameter missing");
            }
        }
    }

    /**
     * Accepts error string, forwards to error page with error.
     *
     * @param request
     * @param response
     * @param errorString
     * @throws java.io.IOException
     * @throws jakarta.servlet.ServletException
     */

    private void returnError(ServletRequest request, ServletResponse response, String errorString)
            throws ServletException, IOException {
        request.setAttribute("error", errorString);
        if (errorPage != null && response != null)
            request.getRequestDispatcher(errorPage).forward(request, response);
    }
}
