package com.ads.agropay.console.tags.util;


import com.ads.agropay.console.tags.BaseTagSupport;

import jakarta.servlet.jsp.JspException;

public class SkipPageTag extends BaseTagSupport {

    public SkipPageTag() {
    }

    public int doEndTag() throws JspException {
        return SKIP_PAGE;
    }
}