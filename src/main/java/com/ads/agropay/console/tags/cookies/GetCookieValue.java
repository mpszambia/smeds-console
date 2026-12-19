package com.ads.agropay.console.tags.cookies;

import org.apache.taglibs.standard.lang.support.ExpressionEvaluatorManager;

import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.tagext.TagSupport;
import java.io.IOException;

public class GetCookieValue extends TagSupport {
    private String nameEL;

    public GetCookieValue() {
        nameEL = null;
    }

    public int doStartTag() throws JspException {
        HttpServletRequest httpservletrequest = (HttpServletRequest) pageContext.getRequest();
        Cookie acookie[] = httpservletrequest.getCookies();

        if (nameEL == null)
            throw new JspException("A value for the cookie name must be provided");

        String name = (String) ExpressionEvaluatorManager.evaluate("name", nameEL, String.class, this, pageContext);
        String value = "";
        if (acookie != null) {
            for (int i = 0; i < acookie.length; i++) {
                if (!acookie[i].getName().equals(name)) {
                    continue;
                }
                value = acookie[i].getValue();
                break;
            }

        }

        if ((value != null) && (value.length() >= 1)) {
            if (id != null) {
                pageContext.setAttribute(id, value, 1);
            } else {
                try {
                    pageContext.getOut().write(value);
                } catch (IOException ioexception) {
                }
            }
        }
        return SKIP_BODY;
    }

    public void release() {
        nameEL = null;
        super.release();
    }

    public void setName(final String name) {
        nameEL = name;
    }
}