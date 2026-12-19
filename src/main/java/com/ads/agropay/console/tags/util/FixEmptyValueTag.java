package com.ads.agropay.console.tags.util;

import org.apache.taglibs.standard.lang.support.ExpressionEvaluatorManager;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.tagext.TagSupport;

public class FixEmptyValueTag extends TagSupport {
    private String testValue;
    private String defaultValue;

    public FixEmptyValueTag() {
        testValue = null;
        defaultValue = null;
    }

    public final int doStartTag() throws JspException {
        String fixedValue = null;

        fixedValue = (String) ExpressionEvaluatorManager.evaluate("value", testValue, String.class, this, pageContext);
        if ((fixedValue == null) || (fixedValue.length() == 0)) {
            fixedValue = defaultValue;
        }

        if (id == null) {
            try {
                super.pageContext.getOut().write(fixedValue);
            } catch (Exception exception) {
                throw new JspException("Could not write value: " + exception.getMessage());
            }
        } else {
            pageContext.setAttribute(id, fixedValue);
        }
        return SKIP_BODY;
    }

    public void release() {
        testValue = null;
        defaultValue = null;
        super.release();
    }

    public void setTestValue(final String testValue) {
        this.testValue = testValue;
    }

    public void setDefaultValue(final String defaultValue) {
        this.defaultValue = defaultValue;
    }
}