package com.ads.agropay.console.tags.cookies;

import com.ads.agropay.console.tags.BaseTagSupport;
import com.mps.util.web.beans.util.CookieUtils;
import org.apache.taglibs.standard.lang.support.ExpressionEvaluatorManager;

import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.jsp.JspException;

/**
 * This class is a custom action for adding a cookie header
 * to the response.
 */
public class AddCookieTag extends BaseTagSupport {
    private String nameEL;
    private String valueEL;
    private String maxAgeEL;
    private String appContextEL;


    public void setAppContext(String appContext) {
        this.appContextEL = appContext;
    }

    /**
     * Sets the cookie name attribute.
     *
     * @param name the name of the cookie
     */
    public void setName(String name) {
        nameEL = name;
    }

    /**
     * Sets the cookie value attribute.
     *
     * @param value the value of the cookie
     */
    public void setValue(String value) {
        valueEL = value;
    }

    /**
     * Sets the cookie maxAge attribute.
     *
     * @param maxAge the max age (in seconds) of the cookie
     */
    public void setMaxAge(String maxAge) {
        maxAgeEL = maxAge;
    }

    /**
     * Creates a cookie and adds it to the response
     */
    public int doEndTag() throws JspException {
      /*
            * Evaluate the EL expression, if any
       */
        String name = (String)
                ExpressionEvaluatorManager.evaluate("name", nameEL,
                        String.class, this, pageContext);
        String value = (String)
                ExpressionEvaluatorManager.evaluate("value", valueEL,
                        String.class, this, pageContext);
       /* String appContext = (String)
            ExpressionEvaluatorManager.evaluate("appContext", appContextEL,
                  String.class, this, pageContext);
*/
        String appContext = "/evd";
        int maxAge = -1;
        if (maxAgeEL != null) {
            Integer maxAgeInteger = (Integer)
                    ExpressionEvaluatorManager.evaluate("maxAge", maxAgeEL,
                            Integer.class, this, pageContext);
            maxAge = maxAgeInteger.intValue();
        }
        // FIX: Add a path argument, set to the path for the current
        // page
        CookieUtils.sendCookie(name, value, maxAge, appContext, (HttpServletResponse) pageContext.getResponse());
        return EVAL_PAGE;
    }

    /**
     * Releases all instance variables.
     */
    public void release() {
        nameEL = null;
        valueEL = null;
        maxAgeEL = null;
        super.release();
    }
}
