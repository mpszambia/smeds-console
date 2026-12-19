package com.ads.agropay.console.tags.util;

import org.apache.taglibs.standard.lang.support.ExpressionEvaluatorManager;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.tagext.TagSupport;

/**
 * Created by IntelliJ IDEA.
 * User: Marcus Achiume
 * Date: Sep 26, 2004
 * Time: 6:22:44 PM
 * To change this template use File | Settings | File Templates.
 */
public class NRCTag extends TagSupport {

    String originalValue = "";
    String maskCount = "";

    public String getOriginalValue() {
        return originalValue;
    }

    public void setOriginalValue(String originalValue) {
        this.originalValue = originalValue;
    }

    public String getMaskCount() {
        return maskCount;
    }

    public void setMaskCount(String maskCount) {
        this.maskCount = maskCount;
    }

    public final int doStartTag() throws JspException {
        String value = null;
        String mcount = null;
        int count = 0;

        value = (String) ExpressionEvaluatorManager.evaluate("originalValue", originalValue, String.class, this, pageContext);
        mcount = (String) ExpressionEvaluatorManager.evaluate("maskCount", maskCount, String.class, this, pageContext);
        if ((value == null) || (value.length() == 0) || (mcount == null) || (mcount.length() == 0)) {
            value = "&nbsp;";
        } else {
            count = Integer.valueOf(mcount).intValue();
            if (value.length() > count && count > -1) {
                value = value.substring(count);
                String repVal = "";
                for (int i = 0; i < count; i++) {

                    repVal = repVal.concat("*");
                }
                value = repVal + value;
            }
        }

        try {
            super.pageContext.getOut().write(value);
        } catch (Exception exception) {
            throw new JspException("Could not write value: " + exception.getMessage());
        }
        return SKIP_BODY;

    }

}
