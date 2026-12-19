package com.ads.agropay.console.tags.util;

import org.apache.taglibs.standard.lang.support.ExpressionEvaluatorManager;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.tagext.TagSupport;

/**
 * Created by IntelliJ IDEA.
 * User: Marcus  Achiume
 * Date: Mar 2, 2004
 * Time: 1:22:49 PM
 * To change this template use File | Settings | File Templates.
 */
public class SubStringTag extends TagSupport {

    private String m_originalValue;
    private String m_length;

    public SubStringTag() {
        m_originalValue = null;
        m_length = null;
    }

    public String getLength() {
        return m_length;
    }

    public void setLength(String length) {
        this.m_length = length;
    }

    public String getValue() {
        return m_originalValue;
    }

    public void setValue(String originalValue) {
        this.m_originalValue = originalValue;
    }

    public final int doStartTag() throws JspException {

        String value = null;
        String len = null;

        value = (String) ExpressionEvaluatorManager.evaluate("value", m_originalValue, String.class, this, pageContext);
        len = (String) ExpressionEvaluatorManager.evaluate("length", m_length, String.class, this, pageContext);
        if ((value == null) || (value.length() == 0) || (len == null) || (len.length() == 0)) {
            value = "&nbsp;";
        } else {
            int length = new Integer(len).intValue();
            if (value.length() > length) {
                value = value.substring(0, length);
                value = value + "...";
            }
        }

        try {
            super.pageContext.getOut().write(value);
        } catch (Exception exception) {
            throw new JspException("Could not write value: " + exception.getMessage());
        }
        return SKIP_BODY;

    }

    public void release() {
        this.m_originalValue = null;
        this.m_length = null;
        super.release();
    }

}
