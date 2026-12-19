package com.ads.agropay.console.tags.util;

import org.apache.taglibs.standard.lang.support.ExpressionEvaluatorManager;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.tagext.TagSupport;

public class FullGenderTag extends TagSupport {
    private String value;

    public FullGenderTag() {
        value = null;
    }

    public final int doStartTag() throws JspException {
        String gender = (String) ExpressionEvaluatorManager.evaluate("value", value, String.class, this, pageContext);
        String full = "";

        if (gender.compareToIgnoreCase("f") == 0) {
            full = "Female";
        } else if (gender.compareToIgnoreCase("m") == 0) {
            full = "Male";
        }
        try {
            super.pageContext.getOut().write(full);
        } catch (Exception exception) {
            throw new JspException("Could not write gender: " + exception.getMessage());
        }
        return SKIP_BODY;
    }

    public void release() {
        value = null;
        super.release();
    }

    public void setValue(final String value) {
        this.value = value;
    }
}