package com.ads.agropay.console.tags.util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.tagext.TagSupport;

public class GenerateBaseUrlTag extends TagSupport {
    public GenerateBaseUrlTag() {
    }

    public final int doStartTag() throws JspException {
        HttpServletRequest request = (HttpServletRequest) pageContext.getRequest();
        StringBuffer codebaseBuffer = new StringBuffer();
        codebaseBuffer.append(!request.isSecure() ? "http://" : "https://");
        codebaseBuffer.append(request.getServerName());
        if (request.getServerPort() != (!request.isSecure() ? 80 : 443)) {
            codebaseBuffer.append(':');
            codebaseBuffer.append(request.getServerPort());
        }
        codebaseBuffer.append("/pam");

        if (id == null) {
            try {
                super.pageContext.getOut().write(codebaseBuffer.toString());
            } catch (Exception exception) {
                throw new JspException("Could not write value: " + exception.getMessage());
            }
        } else {
            pageContext.setAttribute(id, codebaseBuffer.toString());
        }
        return SKIP_BODY;
    }
}