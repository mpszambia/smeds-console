package com.ads.agropay.console.web;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Serves the React pages under /app/.
 * <p>
 * Built files (anything with a file extension, such as /app/assets/index-1a2b.js) are served as they are,
 * with a long cache time because their names change with every build. Every other address under /app/
 * (for example /app/admin/sme-retailers/412) is a page of the React application, so it gets
 * /app/index.html, never cached, and the React router shows the right page.
 */
public class SpaFallbackFilter implements Filter {

    private static final String INDEX = "/app/index.html";

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain) throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;
        String path = request.getRequestURI().substring(request.getContextPath().length());

        String last = path.substring(path.lastIndexOf('/') + 1);
        boolean isFile = last.contains(".");

        if (isFile && !path.equals(INDEX)) {
            if (path.startsWith("/app/assets/")) {
                response.setHeader("Cache-Control", "public, max-age=31536000, immutable");
            }
            chain.doFilter(req, res);
            return;
        }
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        request.getRequestDispatcher(INDEX).forward(req, res);
    }
}
