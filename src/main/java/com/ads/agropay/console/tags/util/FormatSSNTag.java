package com.ads.agropay.console.tags.util;

import org.apache.taglibs.standard.lang.support.ExpressionEvaluatorManager;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.tagext.TagSupport;

public class FormatSSNTag extends TagSupport {
    private String value;

    public FormatSSNTag() {
        value = null;
    }

    public final int doStartTag() throws JspException {
        String ssn = (String) ExpressionEvaluatorManager.evaluate("value", value, String.class, this, pageContext);
        String format = "";

        int len = ssn.length();
        for (int i = 0; i < len; i++) {
            char ch = ssn.charAt(i);
            if (ch >= '0' && ch <= '9') {
                format += ch;
                if (format.length() == 3 || format.length() == 6) {
                    format += " ";
                }
            }
        }
        try {
            super.pageContext.getOut().write(format);
        } catch (Exception exception) {
            throw new JspException("Could not write ssn: " + exception.getMessage());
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