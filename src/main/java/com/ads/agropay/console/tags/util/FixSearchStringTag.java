package com.ads.agropay.console.tags.util;

import org.apache.taglibs.standard.lang.support.ExpressionEvaluatorManager;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.tagext.TagSupport;

public class FixSearchStringTag extends TagSupport {
    private String valueEL;

    public int doStartTag() throws JspException {
        String value = "";
        if (valueEL == null || valueEL.length() == 0) {
            value = "%";
        } else {
            value = (String) ExpressionEvaluatorManager.evaluate("valueEL", valueEL, String.class, this, pageContext);


            // First of all we need to convert the value to upper case since oracle does case sensitive searches...we'll
            // upper the db value in the sql statement
            value = value.toUpperCase();

            value = value.replaceAll("\\*", "%");

            if (value.indexOf('%') == -1) {
                // The string doesn't contain any wild card characters, so let's go ahead and add them for the user...
                value = "%" + value + "%";
            }
        }

        pageContext.setAttribute(id, value);

        return SKIP_BODY;
    }

    public void release() {
        valueEL = null;
        super.release();
    }

    public void setValue(final String value) {
        valueEL = value;
    }
}
