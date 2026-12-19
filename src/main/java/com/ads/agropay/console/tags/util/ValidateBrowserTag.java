package com.ads.agropay.console.tags.util;

import com.ads.agropay.console.tags.BaseTagSupport;
import com.mps.util.web.beans.util.Browser;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.jsp.JspException;

public class ValidateBrowserTag extends BaseTagSupport {
    public int doEndTag() throws JspException {
        HttpServletRequest servletRequest = (HttpServletRequest) pageContext.getRequest();

        // First of all we need to get a handle on the browser object
        Browser browser = Browser.getInstance(servletRequest);

        // Now we check the browser and set a session context variable accordingly...
/*      if (browser.isNS48() || browser.isNS47())
      {
         pageContext.setAttribute("browserType", new String("NS4"), pageContext.SESSION_SCOPE);
      }
      else if (browser.isNS7())
      {
         pageContext.setAttribute("browserType", new String("NS7"), pageContext.SESSION_SCOPE);
      }
      else if (browser.isMinIE5())
      {
         pageContext.setAttribute("browserType", new String("IE"), pageContext.SESSION_SCOPE);
      }
      else if (browser.isCEIE())
      {
         pageContext.setAttribute("browserType", new String("CEIE"), pageContext.SESSION_SCOPE);
      }
      else
      {
         pageContext.setAttribute("browserType", new String("Unsupported"), pageContext.SESSION_SCOPE);
      }*/
        if (browser.isIE6()) {
            pageContext.setAttribute("browserType", new String("IE"), pageContext.SESSION_SCOPE);
        } else {
            pageContext.setAttribute("browserType", new String("Unsupported"), pageContext.SESSION_SCOPE);
        }
        return EVAL_PAGE;
    }
}
