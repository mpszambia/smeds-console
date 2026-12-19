package com.ads.agropay.console.tags.form;

import org.apache.taglibs.standard.lang.support.ExpressionEvaluatorManager;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.tagext.BodyTagSupport;

public class ValidateTag extends BodyTagSupport {
    protected Validator validator;
    protected String fieldNameEL;

    public ValidateTag() {
        validator = null;
        fieldNameEL = "";
    }

    public int doAfterBody() throws JspException {
        return 0;
    }

    public int doEndTag() throws JspException {
        return 6;
    }

    public int doStartTag() throws JspException {
        getValidatorInstance().setFieldName(getName());
        FormTag form = null;
        try {
            form = (FormTag) findAncestorWithClass(this, Class.forName("com.mps.web.tags.form.FormTag"));
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }
        if (form != null) {
            form.addValidator(getValidatorInstance());
        }
        return 2;
    }

    public String getName() throws JspException {
        return (String) ExpressionEvaluatorManager.evaluate("fieldName", fieldNameEL, String.class, this, pageContext);
    }

    public String getValidator() {
        if (validator == null)
            return "";
        else
            return validator.getClass().getName();
    }

    public Validator getValidatorInstance() {
        return validator;
    }

    public void release() {
        super.release();
        validator = null;
        fieldNameEL = "";
    }

    public void setName(String name) {
        fieldNameEL = name;
    }

    public void setValidator(String className) throws JspException {
        validator = null;
        int dot = className.lastIndexOf('.');
        if (dot == -1) {
            String packageName = getClass().getName();
            packageName = packageName.substring(0, packageName.lastIndexOf('.'));
            className = packageName + '.' + className;
        }
        try {
            Class theClass = Class.forName(className);
            setValidatorInstance((Validator) theClass.newInstance());
        } catch (ClassNotFoundException e) {
            throw new JspException("Validator class not found! " + e.getMessage());
        } catch (InstantiationException e) {
            throw new JspException("Could not instantiate validator " + e.getMessage());
        } catch (IllegalAccessException e) {
            throw new JspException("Illegal access to validator " + e.getMessage());
        }
    }

    public void setValidatorInstance(Validator newValidator) {
        validator = newValidator;
    }
}