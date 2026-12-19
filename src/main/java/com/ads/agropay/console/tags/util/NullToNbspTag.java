package com.ads.agropay.console.tags.util;

import org.apache.taglibs.standard.lang.support.ExpressionEvaluatorManager;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.tagext.TagSupport;

public class NullToNbspTag extends TagSupport {
    private String value;

    public NullToNbspTag() {
        value = null;
    }

    public final int doStartTag() throws JspException {
        String fixedValue = null;

        fixedValue = (String) ExpressionEvaluatorManager.evaluate("value", value, String.class, this, pageContext);
        if ((fixedValue == null) || (fixedValue.length() == 0)) {
            fixedValue = "&nbsp";
        } else {
        }

        try {
            super.pageContext.getOut().write(fixedValue);
        } catch (Exception exception) {
            throw new JspException("Could not write value: " + exception.getMessage());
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