package com.ads.agropay.console.tags.form;

import org.apache.taglibs.standard.lang.support.ExpressionEvaluatorManager;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.JspWriter;
import jakarta.servlet.jsp.tagext.BodyContent;
import jakarta.servlet.jsp.tagext.BodyTagSupport;
import java.io.IOException;
import java.util.Iterator;

public class FormTag extends BodyTagSupport {
    public static final int CLIENT_VALIDATION = 1;
    public static final int SERVER_VALIDATION = 2;
    public static final int DUAL_VALIDATION = 3;
    protected Form theForm;
    protected String method;
    protected String actionEL;
    protected String enctypeEL;
    protected String target;

    public FormTag() {
        theForm = new Form();
        method = null;
        actionEL = null;
        enctypeEL = null;
        target = null;
    }

    public void addValidator(Validator validator) {
        theForm.addValidator(validator);
    }

    public int doAfterBody()
            throws JspException {
        BodyContent body = getBodyContent();
        try {
            body.writeOut(getPreviousOut());
        } catch (IOException e) {
            throw new JspException(e.getMessage());
        }
        body.clearBody();
        return 0;
    }

    public int doEndTag()
            throws JspException {
        try {
            JspWriter out = super.pageContext.getOut();
            out.println("</form>\n");

            Page page = (Page) super.pageContext.getAttribute("thePage");
            if (page == null) {
                page = new Page();
                super.pageContext.setAttribute("thePage", page);
            }
            page.emitJavaScript(theForm, out);
        } catch (IOException e) {
            throw new JspException(e.getMessage());
        }
        return 6;
    }

    public int doStartTag()
            throws JspException {
        try {
            // Make sure we remove any existing validators before we start this form. It should be taken of by
            // release creating a new instance of theForm, but release isn't necessarily called after every call to
            // doEndTag...
            theForm.reset();
            JspWriter out = super.pageContext.getOut();
            out.print("<form name=\"" + getName());
            if (getAction() != null)
                out.print("\" action=\"" + getAction());
            if (getMethod() != null)
                out.print("\" method=\"" + getMethod());
            if (getEnctype() != null)
                out.print("\" enctype=\"" + getEnctype());
            if (getTarget() != null)
                out.print("\" target=\"" + getTarget());
         /*out.print("\" onsubmit=\"return validate" + this.getName());*/
            //out.print("(this);");
            out.println("\">");
        } catch (IOException e) {
            throw new JspException(e.getMessage());
        }
        return 2;
    }

    public String getAction() throws JspException {
        String action = (String) ExpressionEvaluatorManager.evaluate("action", actionEL, String.class, this, pageContext);
        return action;
    }

    public String getEnctype() throws JspException {
        if ((enctypeEL == null) || (enctypeEL.length() == 0))
            return null;
        return (String) ExpressionEvaluatorManager.evaluate("enctype", enctypeEL, String.class, this, pageContext);
    }

    public String getMethod() {
        return method;
    }

    public String getName() throws JspException {
        String name = (String) ExpressionEvaluatorManager.evaluate("name", theForm.getName(), String.class, this, pageContext);

        return name;
    }

    public String getTarget() {
        return target;
    }

    public Iterator getValidators() {
        return theForm.getValidators();
    }

    public void release() {
        super.release();
        theForm = new Form();
        method = null;
        actionEL = null;
        enctypeEL = null;
        target = null;
    }

    public void setAction(String action) {
        this.actionEL = action;
    }

    public void setEnctype(String enctype) {
        this.enctypeEL = enctype;
    }

    public void setMethod(String method) {
        this.method = method;
    }

    public void setName(String name) throws JspException {
        name = (String) ExpressionEvaluatorManager.evaluate("name", name, String.class, this, pageContext);

        theForm.setName(name);
    }

    public void setTarget(String target) {
        this.target = target;
    }
}