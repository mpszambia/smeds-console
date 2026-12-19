package com.ads.agropay.console.tags.form;

import org.apache.taglibs.standard.lang.support.ExpressionEvaluatorManager;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.tagext.TagSupport;

public class ParamTag extends TagSupport {
    protected String paramName;
    protected String paramValueEL;

    public ParamTag() {
        setName("");
        setValue("");
    }

    public int doEndTag() throws JspException {
        ValidateTag validateTag = (ValidateTag) getParent();
        Validator validator = validateTag.getValidatorInstance();
        validator.setParam(getName(), getValue());
        return EVAL_PAGE;
    }

    public String getName() {
        return paramName;
    }

    public String getValue() throws JspException {
        return (String) ExpressionEvaluatorManager.evaluate("paramValue", paramValueEL, String.class, this, pageContext);
    }

    public void release() {
        super.release();
        setName("");
        setValue("");
    }

    public void setName(String paramName) {
        this.paramName = paramName;
    }

    public void setValue(String value) {
        paramValueEL = value;
    }
}